<#
.SYNOPSIS
Finds the least vSphere privileges the pack needs, by running it as a test account on a lab host.

.DESCRIPTION
1. Runs every test of the pack as an administrator: the baseline.
2. Creates the role 'Maester CIS Auditor' with the read-only privileges (System.Anonymous, System.View,
   System.Read) and a local user 'maester-audit' without shell access, assigns the role on the root folder,
   and runs every test as that user.
3. For every test whose result differs from the baseline, adds candidate privileges one at a time and keeps the
   first that makes the test match the baseline.
4. Runs every test again with the final role, to confirm, and writes the result to -OutFile.

It changes the host: it creates a role, a local user and a permission. Run it against a lab host only.
-Cleanup removes them again. The user's random password is saved only to a DPAPI-encrypted credential file.

.EXAMPLE
pwsh -NoProfile -File tools/test/Measure-RequiredPrivilege.ps1 -Server esx01.lab.local -AdminCredentialPath "$env:USERPROFILE\.maester-esxi-lab.xml"

.EXAMPLE
pwsh -NoProfile -File tools/test/Measure-RequiredPrivilege.ps1 -Server esx01.lab.local -AdminCredentialPath "$env:USERPROFILE\.maester-esxi-lab.xml" -Cleanup
#>
param(
    [Parameter(Mandatory)] [string] $Server,
    # A PSCredential of an administrator, saved with Export-Clixml.
    [Parameter(Mandatory)] [string] $AdminCredentialPath,
    [ValidateSet('esxi8', 'esxi9')] [string] $Pack = 'esxi8',
    [string] $RoleName = 'Maester CIS Auditor',
    [string] $UserName = 'maester-audit',
    [string] $AuditCredentialPath = "$env:USERPROFILE\.maester-esxi-audit.xml",
    [string] $OutFile = (Join-Path ([System.IO.Path]::GetTempPath()) 'maester-vmware-privileges.json'),
    [switch] $Cleanup
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$base = @('System.Anonymous', 'System.View', 'System.Read')
# Ordered from the narrowest and most likely to the broadest.
$candidates = @(
    'Global.Settings', 'Host.Config.Settings', 'Host.Config.SystemManagement', 'Host.Config.AdvancedConfig', 'Host.Config.Network',
    'Host.Config.NetService', 'Host.Config.Storage', 'Host.Config.Snmp', 'Host.Config.SystemFirewallRuleSet',
    'Host.Config.Image', 'Host.Config.Patch', 'Host.Config.Firmware', 'Host.Config.AuthenticationStore',
    'Host.Config.DateTime', 'Host.Config.HyperThreading', 'Host.Config.Connection', 'Host.Config.Maintenance',
    'Host.Local.ManageUserGroups', 'Host.Cim.CimInteraction', 'Host.Tpm.Read', 'Global.Diagnostics'
)

$null = Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -ParticipateInCEIP $false -Scope Session -Confirm:$false
$admin = Connect-VIServer -Server $Server -Credential (Import-Clixml $AdminCredentialPath)

if ($Cleanup) {
    $root = Get-Folder -NoRecursion -Server $admin
    Get-VIPermission -Entity $root -Principal $UserName -Server $admin -ErrorAction SilentlyContinue | Remove-VIPermission -Confirm:$false
    Get-VMHostAccount -Id $UserName -Server $admin -ErrorAction SilentlyContinue | Remove-VMHostAccount -Confirm:$false
    Get-VIRole -Name $RoleName -Server $admin -ErrorAction SilentlyContinue | Remove-VIRole -Force -Confirm:$false
    Remove-Item -LiteralPath $AuditCredentialPath -ErrorAction SilentlyContinue
    Disconnect-VIServer -Server $admin -Confirm:$false
    "Removed the permission, the user $UserName, the role '$RoleName' and $AuditCredentialPath."
    return
}

function Set-AuditRole {
    param([string[]] $Privilege)
    $wanted = Get-VIPrivilege -Id $Privilege -Server $admin
    $role = Get-VIRole -Name $RoleName -Server $admin -ErrorAction SilentlyContinue
    if (-not $role) { $role = New-VIRole -Name $RoleName -Privilege $wanted -Server $admin }
    else {
        $current = @(Get-VIPrivilege -Role $role)
        $remove = @($current | Where-Object { $_.Id -notin $Privilege })
        $add = @($wanted | Where-Object { $_.Id -notin $current.Id })
        if ($remove) { $role = Set-VIRole -Role $role -RemovePrivilege $remove -Server $admin }
        if ($add) { $role = Set-VIRole -Role $role -AddPrivilege $add -Server $admin }
    }
    $role
}

function Invoke-PackRun {
    # Runs tests in a child process as the given account and returns Id -> result text.
    param([string] $CredentialPath, [string[]] $TestId)
    # The pack is installed into a private pack home and run through Connect-Maester, as a user would run it.
    $script = @'
param($Server, $CredentialPath, $PackPath, $Code, $TestId)
$ErrorActionPreference = 'Stop'
$work = Join-Path ([System.IO.Path]::GetTempPath()) 'maester-privilege-work'
$null = New-Item -ItemType Directory -Force -Path $work
$env:MAESTER_PACK_HOME = Join-Path $work 'packhome'; $env:MAESTER_DISABLE_TELEMETRY = '1'
Set-Location $work
Import-Module Maester -WarningAction SilentlyContinue
$null = Set-PowerCLIConfiguration -ParticipateInCEIP $false -Scope Session -Confirm:$false
$null = Install-MtPack $PackPath -Scope Project -AcceptRisk Low -NonInteractive -Force 6>$null
Import-Module Maester -Force -WarningAction SilentlyContinue
$null = Connect-Maester -Service "$Code.vSphere" -ServiceSetting @{ Server = $Server; CredentialPath = $CredentialPath; SkipCertificateCheck = $true }
$run = @{ Pack = $Code; SkipBuiltIn = $true; SkipGraphConnect = $true; NonInteractive = $true; DisableTelemetry = $true; PassThru = $true; OutputMode = 'Plain'; OutputFolder = (Join-Path $work 'out') }
if ($TestId) { $run.TestId = $TestId -split ',' }
(Invoke-Maester @run 6>$null 3>$null).Tests | ForEach-Object { [pscustomobject]@{ Id = $_.Id; Result = [string]$_.Result; Text = [string]$_.ResultDetail.TestResult } } | ConvertTo-Json -Depth 3 -Compress
'@
    $file = Join-Path ([System.IO.Path]::GetTempPath()) 'maester-privilege-run.ps1'
    Set-Content -LiteralPath $file -Value $script -Encoding utf8
    $code = if ($Pack -eq 'esxi8') { 'CISESXI8' } else { 'CISESXI9' }
    $json = pwsh -NoProfile -File $file -Server $Server -CredentialPath $CredentialPath -PackPath (Join-Path $repo $Pack) -Code $code -TestId ($TestId -join ',')
    $map = @{}
    foreach ($r in @($json | ConvertFrom-Json)) { $map[$r.Id] = $r }
    $map
}

function Get-Difference {
    param([hashtable] $Baseline, [hashtable] $Run)
    @($Run.Keys | Where-Object { $Run[$_].Result -ne $Baseline[$_].Result -or $Run[$_].Text -ne $Baseline[$_].Text } | Sort-Object)
}

"1/4 Baseline run as administrator"
$baseline = Invoke-PackRun -CredentialPath $AdminCredentialPath

"2/4 Read-only role and user"
$role = Set-AuditRole -Privilege $base
if (-not (Get-VMHostAccount -Id $UserName -Server $admin -ErrorAction SilentlyContinue)) {
    $sets = 'ABCDEFGHJKLMNPQRSTUVWXYZ', 'abcdefghijkmnopqrstuvwxyz', '23456789', '!#%+-=?@_'
    $chars = foreach ($i in 0..23) { $set = $sets[$i % 4]; $set[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($set.Length)] }
    $secret = -join ($chars | Sort-Object { [System.Security.Cryptography.RandomNumberGenerator]::GetInt32(100000) })
    $null = New-VMHostAccount -Id $UserName -Password $secret -Description 'Maester CIS ESXi pack (read-only audit)' -Server $admin
    [pscredential]::new($UserName, (ConvertTo-SecureString $secret -AsPlainText -Force)) | Export-Clixml $AuditCredentialPath
    Remove-Variable secret
}
$root = Get-Folder -NoRecursion -Server $admin
$permission = Get-VIPermission -Entity $root -Principal $UserName -Server $admin -ErrorAction SilentlyContinue
if ($permission) { $null = Set-VIPermission -Permission $permission -Role $role -Propagate $true }
else { $null = New-VIPermission -Entity $root -Principal $UserName -Role $role -Propagate $true -Server $admin }

$readOnly = Invoke-PackRun -CredentialPath $AuditCredentialPath
$differing = Get-Difference -Baseline $baseline -Run $readOnly
"    $($differing.Count) of $($baseline.Count) tests differ with the read-only role: $($differing -join ', ')"

"3/4 Candidate privileges"
$needs = [ordered]@{}
$open = [System.Collections.Generic.List[string]]::new([string[]]$differing)
foreach ($candidate in $candidates) {
    if ($open.Count -eq 0) { break }
    # Each candidate is tried on top of the privileges already found, so a test that needs two finds both.
    $found = @($needs.Values | Select-Object -Unique)
    $null = Set-AuditRole -Privilege (@($base) + $found + $candidate | Select-Object -Unique)
    $run = Invoke-PackRun -CredentialPath $AuditCredentialPath -TestId $open
    $fixed = @($open | Where-Object { $run[$_] -and $run[$_].Result -eq $baseline[$_].Result -and $run[$_].Text -eq $baseline[$_].Text })
    "    $candidate fixes: $(if ($fixed) { $fixed -join ', ' } else { '-' })"
    foreach ($id in $fixed) { $needs[$id] = $candidate; $null = $open.Remove($id) }
}

"4/4 Final role"
$extra = @($needs.Values | Select-Object -Unique)
$null = Set-AuditRole -Privilege ($base + $extra)
$final = Invoke-PackRun -CredentialPath $AuditCredentialPath
$remaining = Get-Difference -Baseline $baseline -Run $final

$report = [ordered]@{
    Server = $Server; Pack = $Pack; Product = "$($admin.ProductLine) $($admin.Version) build $($admin.Build)"
    ReadOnlyPrivileges = $base; ExtraPrivileges = $extra
    TestsThatNeedMore = $needs; TestsNoCandidateFixed = @($open); StillDifferentWithFinalRole = $remaining
    ReadOnlyDifferences = @($differing | ForEach-Object { [ordered]@{ Id = $_; Baseline = $baseline[$_].Result; ReadOnly = $readOnly[$_].Result; ReadOnlyText = ($readOnly[$_].Text -split "`n" | Select-Object -First 8) -join "`n" } })
}
$report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $OutFile -Encoding utf8
Disconnect-VIServer -Server $admin -Confirm:$false
""
"Least privileges: $(($base + $extra) -join ', ')"
"Tests needing more than read-only: $(if ($needs.Count) { ($needs.Keys | ForEach-Object { "$_ ($($needs[$_]))" }) -join ', ' } else { 'none' })"
"Not fixed by any candidate: $(if ($open.Count) { $open -join ', ' } else { 'none' })"
"Still different with the final role: $(if ($remaining.Count) { $remaining -join ', ' } else { 'none' })"
"Report: $OutFile"
