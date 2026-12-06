<#
.SYNOPSIS
Runs every test of a pack against mocked PowerCLI cmdlets, to catch errors in the test code without a vSphere environment.

.DESCRIPTION
Defines global stand-ins for the PowerCLI cmdlets the pack calls, with one compliant host (esx-good) and one
non-compliant host (esx-bad), and one VM of each kind. Every test should end Passed, Failed, Investigate or Skipped:
an Error result means a bug in the test code.

.EXAMPLE
pwsh -NoProfile -File tools/test/Invoke-MockRun.ps1 -Pack esxi8
#>
param(
    [ValidateSet('esxi8', 'esxi9')] [string] $Pack = 'esxi8',
    [switch] $ShowAll
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Import-Module Maester -WarningAction SilentlyContinue

function New-MockEsxCli {
    param([hashtable] $Commands)
    $rootNode = [pscustomobject]@{}
    foreach ($command in $Commands.Keys) {
        $node = $rootNode
        $parts = $command.Split('.')
        for ($i = 0; $i -lt $parts.Count; $i++) {
            $part = $parts[$i]
            if (-not $node.PSObject.Properties[$part]) { $node | Add-Member -NotePropertyName $part -NotePropertyValue ([pscustomobject]@{}) }
            $node = $node.$part
        }
        $node | Add-Member -NotePropertyName __result -NotePropertyValue $Commands[$command]
        $node | Add-Member -MemberType ScriptMethod -Name Invoke -Value { param($a) $r = $this.__result; if ($r -is [scriptblock]) { & $r $a } else { $r } }
    }
    $rootNode
}

function New-MockHost {
    param([string] $Name, [bool] $Good)
    $id = "HostSystem-$Name"
    $settings = if ($Good) {
        @{
            'Net.BMCNetworkEnable' = 0; 'UserVars.SuppressHyperthreadWarning' = 0; 'Mem.ShareForceSalting' = 2; 'Mem.MemEagerZero' = 1
            'Config.HostAgent.plugins.solo.enableMob' = $false; 'UserVars.DcuiTimeOut' = 600; 'UserVars.ESXiShellInteractiveTimeOut' = 300
            'UserVars.ESXiShellTimeOut' = 3600; 'UserVars.SuppressShellWarning' = 0
            'Security.PasswordQualityControl' = 'retry=3 min=disabled,disabled,disabled,disabled,15'
            'Security.AccountLockFailures' = 5; 'Security.AccountUnlockTime' = 900; 'Security.PasswordHistory' = 5; 'Security.PasswordMaxDays' = 90
            'Config.HostAgent.vmacore.soap.sessionTimeout' = 30; 'UserVars.HostClientSessionTimeout' = 900; 'DCUI.Access' = 'root'
            'Annotations.WelcomeMessage' = 'Authorized use only'; 'Config.Etc.issue' = 'Authorized use only'
            'Syslog.global.logDir' = '[ds-prod-01] /logs'; 'ScratchConfig.CurrentScratchLocation' = '/vmfs/volumes/abc/.locker'
            'Syslog.global.logHost' = 'udp://syslog.contoso.local:514'; 'Syslog.global.logLevel' = 'info'; 'Syslog.global.logFiltersEnable' = $false
            'Syslog.global.auditRecord.storageEnable' = $true; 'Syslog.global.auditRecord.storageDirectory' = '/scratch/auditLog'
            'Syslog.global.auditRecord.storageCapacity' = 100; 'Syslog.global.auditRecord.remoteEnable' = $true
            'Syslog.global.certificate.checkSSLCerts' = $true; 'Syslog.global.certificate.strictX509Compliance' = $true
            'Net.DVFilterBindIpAddress' = ''; 'Net.BlockGuestBPDU' = 1; 'UserVars.ESXiVPsDisabledProtocols' = 'sslv3,tlsv1,tlsv1.1'
        }
    } else {
        @{
            'Net.BMCNetworkEnable' = 1; 'UserVars.SuppressHyperthreadWarning' = 1; 'Mem.ShareForceSalting' = 0; 'Mem.MemEagerZero' = 0
            'Config.HostAgent.plugins.solo.enableMob' = $true; 'UserVars.DcuiTimeOut' = 0; 'UserVars.ESXiShellInteractiveTimeOut' = 0
            'UserVars.ESXiShellTimeOut' = 0; 'UserVars.SuppressShellWarning' = 1
            'Security.PasswordQualityControl' = 'retry=3 min=disabled,disabled,disabled,7,7'
            'Security.AccountLockFailures' = 0; 'Security.AccountUnlockTime' = 120; 'Security.PasswordHistory' = 0; 'Security.PasswordMaxDays' = 99999
            'Config.HostAgent.vmacore.soap.sessionTimeout' = 0; 'UserVars.HostClientSessionTimeout' = 0; 'DCUI.Access' = 'root,admin'
            'Annotations.WelcomeMessage' = ''; 'Config.Etc.issue' = ''
            'Syslog.global.logDir' = '[] /scratch/log'; 'ScratchConfig.CurrentScratchLocation' = '/tmp/scratch'
            'Syslog.global.logHost' = ''; 'Syslog.global.logLevel' = 'error'; 'Syslog.global.logFiltersEnable' = $true
            'Syslog.global.auditRecord.storageEnable' = $false; 'Syslog.global.auditRecord.storageDirectory' = '/scratch/auditLog'
            'Syslog.global.auditRecord.storageCapacity' = 4; 'Syslog.global.auditRecord.remoteEnable' = $false
            'Syslog.global.certificate.checkSSLCerts' = $false; 'Syslog.global.certificate.strictX509Compliance' = $false
            'Net.DVFilterBindIpAddress' = '10.0.0.5'; 'Net.BlockGuestBPDU' = 0; 'UserVars.ESXiVPsDisabledProtocols' = 'sslv3'
        }
    }
    $sshGood = @{ ciphers = 'aes256-gcm@openssh.com,aes128-ctr'; gatewayports = 'no'; hostbasedauthentication = 'no'; clientalivecountmax = '3'; clientaliveinterval = '200'; banner = '/etc/issue'; ignorerhosts = 'yes'; allowstreamlocalforwarding = 'no'; allowtcpforwarding = 'no'; permittunnel = 'no'; permituserenvironment = 'no' }
    $sshBad = @{ ciphers = 'aes256-cbc,3des-cbc'; gatewayports = 'yes'; hostbasedauthentication = 'yes'; clientalivecountmax = '0'; clientaliveinterval = '0'; banner = 'none'; ignorerhosts = 'no'; allowstreamlocalforwarding = 'yes'; allowtcpforwarding = 'yes'; permittunnel = 'yes'; permituserenvironment = 'yes' }
    $ssh = if ($Good) { $sshGood } else { $sshBad }
    $esxcli = New-MockEsxCli @{
        'hardware.trustedboot.get'              = [pscustomobject]@{ DrtmEnabled = $Good; TpmPresent = $Good }
        'system.settings.encryption.get'        = [pscustomobject]@{ Mode = $(if ($Good) { 'TPM' } else { 'NONE' }); RequireSecureBoot = $Good; RequireExecutablesOnlyFromInstalledVIBs = $Good }
        'software.acceptance.get'               = $(if ($Good) { 'PartnerSupported' } else { 'CommunitySupported' })
        'system.settings.kernel.list'           = { param($a) if ($a.option -eq 'execInstalledOnly') { [pscustomobject]@{ Name = 'execInstalledOnly'; Configured = "$Good".ToUpper(); Runtime = "$Good".ToUpper() } } else { [pscustomobject]@{ Name = 'disableHwrng'; Configured = "$(-not $Good)".ToUpper(); Runtime = "$(-not $Good)".ToUpper() } } }.GetNewClosure()
        'system.account.list'                   = @([pscustomobject]@{ UserID = 'root'; Shellaccess = 'true' }, [pscustomobject]@{ UserID = 'dcui'; Shellaccess = "$(-not $Good)".ToLower() }, [pscustomobject]@{ UserID = 'vpxuser'; Shellaccess = "$(-not $Good)".ToLower() })
        'system.ssh.server.config.list'         = @($ssh.Keys | ForEach-Object { [pscustomobject]@{ Key = $_; Value = $ssh[$_] } })
        'system.tls.server.get'                 = [pscustomobject]@{ Profile = $(if ($Good) { 'NIST_2024' } else { 'COMPATIBLE' }) }
        'system.syslog.config.get'              = [pscustomobject]@{ DefaultRotations = 8; DefaultRotationSize = 1024; LocalLogOutput = '/scratch/log' }
        'network.firewall.get'                  = [pscustomobject]@{ Enabled = $true; DefaultAction = $(if ($Good) { 'DROP' } else { 'PASS' }) }
        'system.security.fips140.ssh.get'       = [pscustomobject]@{ Enabled = $Good }
        'system.wbem.get'                       = [pscustomobject]@{ Enabled = "$(-not $Good)".ToLower() }
        'system.snmp.get'                       = [pscustomobject]@{ enable = "$(-not $Good)".ToLower() }
    }
    $rulesets = @(
        [pscustomobject]@{ Key = 'sshServer'; Enabled = $true; AllowedHosts = [pscustomobject]@{ AllIp = (-not $Good) }; Rule = @([pscustomobject]@{ Direction = 'inbound' }) }
        [pscustomobject]@{ Key = 'dns'; Enabled = $true; AllowedHosts = [pscustomobject]@{ AllIp = $true }; Rule = @([pscustomobject]@{ Direction = 'outbound' }) }
    )
    [pscustomobject]@{
        Name = $Name; Id = $id; ConnectionState = 'Connected'; Version = '8.0.3'; Build = $(if ($Good) { '24585383' } else { '20513097' })
        Manufacturer = 'Dell Inc.'; Model = 'PowerEdge R650'; ProcessorType = $(if ($Good) { 'Intel(R) Xeon(R) Gold 6338' } else { 'AMD EPYC 7543' })
        ExtensionData = [pscustomobject]@{
            Hardware      = [pscustomobject]@{ BiosInfo = [pscustomobject]@{ BiosVersion = '1.10.2'; ReleaseDate = [datetime]'2024-03-01' } }
            Config        = [pscustomobject]@{ LockdownMode = $(if ($Good) { 'lockdownNormal' } else { 'lockdownDisabled' }) }
            ConfigManager = [pscustomobject]@{ HostAccessManager = "HAM-$Name"; FirewallSystem = "FW-$Name" }
        }
        __Settings = $settings; __EsxCli = $esxcli; __Rulesets = $rulesets; __Good = $Good
        __Exceptions = $(if ($Good) { @() } else { @('svc-backup') })
    }
}

$global:MockHosts = @((New-MockHost -Name 'esx-good' -Good $true), (New-MockHost -Name 'esx-bad' -Good $false))

function New-MockVm {
    param([string] $Name, [bool] $Good)
    $extra = if ($Good) {
        @{ 'tools.guest.desktop.autolock' = 'TRUE'; 'RemoteDisplay.maxConnections' = '1'; 'isolation.device.edit.disable' = 'TRUE'; 'isolation.device.connectable.disable' = 'TRUE'
            'isolation.tools.diskShrink.disable' = 'TRUE'; 'isolation.tools.diskWiper.disable' = 'TRUE'; 'log.keepOld' = '10'; 'log.rotateSize' = '1024000' }
    } else {
        @{ 'mks.enable3d' = 'TRUE'; 'pciPassthru0.present' = 'TRUE'; 'isolation.tools.copy.disable' = 'FALSE'; 'ethernet0.filter0.name' = 'dvfilter-x'
            'sched.mem.pshare.salt' = 'shared'; 'tools.guestlib.enableHostInfo' = 'TRUE'; 'logging' = 'FALSE'; 'log.keepOld' = '50'; 'tools.setInfo.sizeLimit' = '9999999' }
    }
    $devices = if ($Good) { @() } else {
        @(
            (New-Object -TypeName PSObject -Property @{ DeviceInfo = [pscustomobject]@{ Label = 'Floppy drive 1' } } | Add-Member -TypeName VirtualFloppy -PassThru)
        )
    }
    [pscustomobject]@{
        Name   = $Name
        Config = [pscustomobject]@{
            Template = $false; ExtraConfig = @($extra.Keys | ForEach-Object { [pscustomobject]@{ Key = $_; Value = $extra[$_] } })
            Hardware = [pscustomobject]@{ Device = $devices }; Firmware = $(if ($Good) { 'efi' } else { 'bios' })
            BootOptions = [pscustomobject]@{ EfiSecureBootEnabled = $Good }; MigrateEncryption = $(if ($Good) { 'required' } else { 'opportunistic' })
            FtEncryptionMode = $(if ($Good) { 'ftEncryptionRequired' } else { 'ftEncryptionOpportunistic' }); Version = $(if ($Good) { 'vmx-21' } else { 'vmx-14' })
            Tools = [pscustomobject]@{ ToolsUpgradePolicy = 'manual' }
        }
        Guest  = [pscustomobject]@{ ToolsVersionStatus2 = $(if ($Good) { 'guestToolsCurrent' } else { 'guestToolsTooOld' }); ToolsVersion = '12345' }
    }
}
# A second bad VM shares the salt, so 7.23 finds a shared salt.
$global:MockVms = @((New-MockVm -Name 'vm-good' -Good $true), (New-MockVm -Name 'vm-bad' -Good $false), (New-MockVm -Name 'vm-bad2' -Good $false))

$global:DefaultVIServers = @([pscustomobject]@{ Name = 'vc-mock'; IsConnected = $true; SessionId = [guid]::NewGuid().ToString(); User = 'mock' })

function global:Get-VMHost { param($Server, $ErrorAction) $global:MockHosts }
# The connector checks that PowerCLI is installed; in CI it is not, and the mocked session needs no sign-in.
if (-not (Get-Command -Name Connect-VIServer -ErrorAction SilentlyContinue)) { function global:Connect-VIServer { throw 'Connect-VIServer is not available in the mock run.' } }
function global:Get-AdvancedSetting { param($Entity, $ErrorAction) $Entity.__Settings.Keys | ForEach-Object { [pscustomobject]@{ Name = $_; Value = $Entity.__Settings[$_] } } }
function global:Get-VMHostService {
    param($VMHost, $ErrorAction)
    $g = $VMHost.__Good
    @(
        [pscustomobject]@{ Key = 'TSM-SSH'; Running = (-not $g); Policy = $(if ($g) { 'off' } else { 'on' }) }
        [pscustomobject]@{ Key = 'TSM'; Running = $false; Policy = 'off' }
        [pscustomobject]@{ Key = 'slpd'; Running = (-not $g); Policy = 'off' }
        [pscustomobject]@{ Key = 'sfcbd-watchdog'; Running = (-not $g); Policy = $(if ($g) { 'off' } else { 'on' }) }
        [pscustomobject]@{ Key = 'snmpd'; Running = (-not $g); Policy = 'off' }
        [pscustomobject]@{ Key = 'ntpd'; Running = $g; Policy = $(if ($g) { 'on' } else { 'off' }) }
    )
}
function global:Get-EsxCli { param($VMHost, [switch] $V2, $Server, $ErrorAction) $VMHost.__EsxCli }
function global:Get-VMHostNtpServer { param($VMHost, $ErrorAction) if ($VMHost.__Good) { 'ntp1.contoso.local' } }
function global:Get-View {
    param($Server, $ViewType, $Property, $Id, $ErrorAction)
    if ($ViewType -eq 'VirtualMachine') { return $global:MockVms }
    $h = $global:MockHosts | Where-Object { "HAM-$($_.Name)" -eq $Id -or "FW-$($_.Name)" -eq $Id }
    if ($Id -like 'HAM-*') {
        $o = [pscustomobject]@{ Exceptions = $h.__Exceptions }
        $o | Add-Member -MemberType ScriptMethod -Name QueryLockdownExceptions -Value { $this.Exceptions }
        return $o
    }
    [pscustomobject]@{ FirewallInfo = [pscustomobject]@{ Ruleset = $h.__Rulesets } }
}
function global:Get-Datastore { param($RelatedObject, $ErrorAction) @([pscustomobject]@{ Name = 'ds-prod-01'; Type = 'VMFS' }, [pscustomobject]@{ Name = 'datastore1 (1)'; Type = 'VMFS' }) }
function global:Get-VMHostHba {
    param($VMHost, $Type, $ErrorAction)
    if ($VMHost.__Good) { return @() }
    [pscustomobject]@{ Device = 'vmhba64'; ExtensionData = [pscustomobject]@{ AuthenticationProperties = [pscustomobject]@{ ChapAuthEnabled = $true; ChapAuthenticationType = 'chapPreferred'; MutualChapAuthenticationType = 'chapProhibited'; ChapName = 'iqn.x'; MutualChapName = '' } } }
}
function global:Get-VirtualSwitch {
    param($VMHost, [switch] $Standard, $ErrorAction)
    $g = $VMHost.__Good
    [pscustomobject]@{ Name = 'vSwitch0'; ExtensionData = [pscustomobject]@{ Spec = [pscustomobject]@{ Policy = [pscustomobject]@{ Security = [pscustomobject]@{ ForgedTransmits = (-not $g); MacChanges = (-not $g); AllowPromiscuous = $false } } } } }
}
function global:Get-VirtualPortGroup {
    param($VMHost, [switch] $Standard, $ErrorAction)
    $g = $VMHost.__Good
    @(
        [pscustomobject]@{ Name = 'Management Network'; VirtualSwitchName = 'vSwitch0'; VLanId = $(if ($g) { 10 } else { 1 }); ExtensionData = [pscustomobject]@{ Spec = [pscustomobject]@{ Policy = [pscustomobject]@{ Security = [pscustomobject]@{ ForgedTransmits = $null; MacChanges = $null; AllowPromiscuous = $null } } } } }
        [pscustomobject]@{ Name = 'VM Network'; VirtualSwitchName = 'vSwitch0'; VLanId = $(if ($g) { 20 } else { 4095 }); ExtensionData = [pscustomobject]@{ Spec = [pscustomobject]@{ Policy = [pscustomobject]@{ Security = [pscustomobject]@{ ForgedTransmits = $null; MacChanges = $null; AllowPromiscuous = (-not $g) } } } } }
    )
}
function global:Get-VMHostNetworkAdapter {
    param($VMHost, [switch] $VMKernel, $ErrorAction)
    [pscustomobject]@{ Name = 'vmk0'; PortGroupName = 'Management Network'; IP = '10.0.0.11'; ManagementTrafficEnabled = $true; VMotionEnabled = (-not $VMHost.__Good); VsanTrafficEnabled = $false; FaultToleranceLoggingEnabled = $false }
}

$code = if ($Pack -eq 'esxi8') { 'CISESXI8' } else { 'CISESXI9' }
# Install the pack into a private pack home and connect its connector, which reuses the mocked session.
$work = Join-Path ([System.IO.Path]::GetTempPath()) 'maester-mock-work'
$null = New-Item -ItemType Directory -Force -Path $work
$env:MAESTER_PACK_HOME = Join-Path $work 'packhome'; $env:MAESTER_DISABLE_TELEMETRY = '1'
Push-Location $work
$config = @{ GlobalSettings = @{ "$code.NtpServers" = @('ntp1.contoso.local'); "$code.SyslogHosts" = @('syslog.contoso.local') } }
$config | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $work 'maester-config.json') -Encoding utf8
$null = Install-MtPack (Join-Path $root $Pack) -Scope Project -AcceptRisk Low -NonInteractive -Force 6>$null
Import-Module Maester -Force -WarningAction SilentlyContinue
$connection = Connect-Maester -Service "$code.vSphere" 6>$null
if (-not (Get-MtConnector | Where-Object { $_.Service -eq "$code.vSphere" -and $_.Connected })) { throw "Could not connect $code.vSphere in the mock: $($connection | Out-String)" }
$results = (Invoke-Maester -Pack $code -SkipBuiltIn -SkipGraphConnect -NonInteractive -DisableTelemetry -PassThru -OutputMode Plain -OutputFolder (Join-Path $work 'out') 6>$null 3>$null).Tests
Pop-Location
$summary = $results | Group-Object Result | ForEach-Object { "$($_.Name)=$($_.Count)" }
"Results: $($summary -join ', ')"
$errors = @($results | Where-Object Result -EQ 'Error')
foreach ($e in $errors) {
    "ERROR $($e.Id): $($e.ReasonCode) $($e.ReasonDetail)"
    $e.Diagnostics | ForEach-Object { "    $_" }
    $e.ErrorRecord | ForEach-Object { "    $($_.ScriptStackTrace -split "`n" | Select-Object -First 3)" }
}
if ($ShowAll) {
    foreach ($r in $results) {
        "---- $($r.Id) [$($r.Result)] $($r.ReasonDetail)"
        ($r.ResultDetail.TestResult -split "`n" | Where-Object { $_ -notmatch '^\s*$' } | Select-Object -First 14) -join "`n"
    }
}
# Every test must reach a verdict against the mocks: an Error, or a test that did not run, is a bug in the pack.
$expected = 134
if ($errors.Count -gt 0 -or @($results).Count -ne $expected -or @($results | Where-Object Result -In 'Skipped', 'NotRun').Count -gt 0) {
    throw "The mock run of $Pack is not clean: $(@($results).Count) of $expected tests, $($errors.Count) errors, $(@($results | Where-Object Result -In 'Skipped', 'NotRun').Count) skipped or not run."
}
