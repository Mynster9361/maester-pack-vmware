<#
.SYNOPSIS
Reads, from a real vCenter Server or ESXi host, every value the packs check, and saves it as JSON. Read-only.

.DESCRIPTION
Used to confirm property names and value types of PowerCLI and esxcli output against a real environment. It
changes nothing. The output holds host and VM names and configuration, so keep it private.

.EXAMPLE
# Save the credential once (DPAPI-encrypted for your Windows user), then probe:
Get-Credential root | Export-Clixml "$env:USERPROFILE\.maester-esxi-lab.xml"
pwsh -NoProfile -File tools/test/Invoke-LiveProbe.ps1 -Server esx01.lab.local -CredentialPath "$env:USERPROFILE\.maester-esxi-lab.xml" -SkipCertificateCheck
#>
param(
    [Parameter(Mandatory)] [string] $Server,
    [string] $User,
    # A PSCredential saved with Export-Clixml.
    [string] $CredentialPath,
    [switch] $SkipCertificateCheck,
    [string] $OutFile = (Join-Path ([System.IO.Path]::GetTempPath()) 'maester-vmware-probe.json')
)

$ErrorActionPreference = 'Stop'
if ($SkipCertificateCheck) { $null = Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Scope Session -Confirm:$false }
$null = Set-PowerCLIConfiguration -ParticipateInCEIP $false -Scope Session -Confirm:$false -ErrorAction SilentlyContinue
$connect = @{ Server = $Server }
if ($CredentialPath) { $connect.Credential = Import-Clixml -LiteralPath $CredentialPath }
elseif ($User) { $connect.User = $User }
$vi = Connect-VIServer @connect
"Connected to $($vi.Name) ($($vi.ProductLine) $($vi.Version)) as $($vi.User)"

function Get-Safe { param([scriptblock] $Script) try { & $Script } catch { "ERROR: $($_.Exception.Message)" } }
function ConvertTo-Plain { param($o) if ($null -eq $o) { return $null }; @($o) | ForEach-Object { $row = [ordered]@{}; foreach ($p in $_.PSObject.Properties) { $row[$p.Name] = if ($p.Value -is [string] -or $p.Value -is [ValueType]) { $p.Value } else { "$($p.Value)" } }; $row } }

$settingNames = @(
    'Net.BMCNetworkEnable', 'UserVars.SuppressHyperthreadWarning', 'Mem.ShareForceSalting', 'Mem.MemEagerZero',
    'Config.HostAgent.plugins.solo.enableMob', 'UserVars.DcuiTimeOut', 'UserVars.ESXiShellInteractiveTimeOut', 'UserVars.ESXiShellTimeOut',
    'UserVars.SuppressShellWarning', 'Security.PasswordQualityControl', 'Security.AccountLockFailures', 'Security.AccountUnlockTime',
    'Security.PasswordHistory', 'Security.PasswordMaxDays', 'Config.HostAgent.vmacore.soap.sessionTimeout', 'UserVars.HostClientSessionTimeout',
    'DCUI.Access', 'Annotations.WelcomeMessage', 'Config.Etc.issue', 'Syslog.global.logDir', 'ScratchConfig.CurrentScratchLocation',
    'Syslog.global.logHost', 'Syslog.global.logLevel', 'Syslog.global.logFiltersEnable', 'Syslog.global.auditRecord.storageEnable',
    'Syslog.global.auditRecord.storageDirectory', 'Syslog.global.auditRecord.storageCapacity', 'Syslog.global.auditRecord.remoteEnable',
    'Syslog.global.certificate.checkSSLCerts', 'Syslog.global.certificate.strictX509Compliance', 'Net.DVFilterBindIpAddress',
    'Net.BlockGuestBPDU', 'UserVars.ESXiVPsDisabledProtocols'
)
$esxcliCommands = @(
    @{ C = 'hardware.trustedboot.get' }, @{ C = 'system.settings.encryption.get' }, @{ C = 'software.acceptance.get' },
    @{ C = 'system.settings.kernel.list'; A = @{ option = 'execInstalledOnly' } }, @{ C = 'system.settings.kernel.list'; A = @{ option = 'disableHwrng' } },
    @{ C = 'system.account.list' }, @{ C = 'system.ssh.server.config.list' }, @{ C = 'system.tls.server.get' },
    @{ C = 'system.syslog.config.get' }, @{ C = 'network.firewall.get' }, @{ C = 'system.security.fips140.ssh.get' }, @{ C = 'system.snmp.get' }
)

$hosts = foreach ($h in (Get-VMHost)) {
    "Host $($h.Name)"
    $all = @{}
    Get-Safe { Get-AdvancedSetting -Entity $h | ForEach-Object { $all[$_.Name] = $_ } }
    $esx = Get-Safe { Get-EsxCli -VMHost $h -V2 }
    $esxOut = [ordered]@{}
    foreach ($c in $esxcliCommands) {
        $key = $c.C + $(if ($c.A) { " $($c.A.option)" })
        $esxOut[$key] = Get-Safe {
            $node = $esx; foreach ($part in $c.C.Split('.')) { $node = $node.$part }
            $r = if ($c.A) { $node.Invoke($c.A) } else { $node.Invoke() }
            if ($r -is [string]) { $r } else { ConvertTo-Plain $r }
        }
    }
    [ordered]@{
        Name = $h.Name; Version = $h.Version; Build = $h.Build; ConnectionState = "$($h.ConnectionState)"; ProcessorType = $h.ProcessorType
        Manufacturer = $h.Manufacturer; Model = $h.Model; Bios = Get-Safe { ConvertTo-Plain $h.ExtensionData.Hardware.BiosInfo }
        LockdownMode = "$($h.ExtensionData.Config.LockdownMode)"
        AdvancedSettings = $(
            $adv = [ordered]@{}
            foreach ($n in $settingNames) { $adv[$n] = if ($all.ContainsKey($n)) { [ordered]@{ Value = $all[$n].Value; Type = "$(if ($null -ne $all[$n].Value) { $all[$n].Value.GetType().Name })" } } else { 'MISSING' } }
            $adv
        )
        Services = Get-Safe { Get-VMHostService -VMHost $h | Select-Object Key, Label, Policy, Running }
        NtpServers = Get-Safe { @(Get-VMHostNtpServer -VMHost $h) }
        LockdownExceptions = Get-Safe { @((Get-View -Id $h.ExtensionData.ConfigManager.HostAccessManager).QueryLockdownExceptions()) }
        FirewallRulesets = Get-Safe { (Get-View -Id $h.ExtensionData.ConfigManager.FirewallSystem).FirewallInfo.Ruleset | ForEach-Object { [ordered]@{ Key = $_.Key; Enabled = $_.Enabled; AllIp = $_.AllowedHosts.AllIp; Directions = @($_.Rule | ForEach-Object Direction | Sort-Object -Unique) } } }
        VSwitches = Get-Safe { Get-VirtualSwitch -VMHost $h -Standard | ForEach-Object { [ordered]@{ Name = $_.Name; Security = ConvertTo-Plain $_.ExtensionData.Spec.Policy.Security } } }
        PortGroups = Get-Safe { Get-VirtualPortGroup -VMHost $h -Standard | ForEach-Object { [ordered]@{ Name = $_.Name; VLanId = $_.VLanId; Security = ConvertTo-Plain $_.ExtensionData.Spec.Policy.Security } } }
        VMKernel = Get-Safe { Get-VMHostNetworkAdapter -VMHost $h -VMKernel | Select-Object Name, PortGroupName, IP, ManagementTrafficEnabled, VMotionEnabled }
        IScsi = Get-Safe { Get-VMHostHba -VMHost $h -Type IScsi | ForEach-Object { [ordered]@{ Device = $_.Device; Auth = ConvertTo-Plain $_.ExtensionData.AuthenticationProperties } } }
        Datastores = Get-Safe { Get-Datastore -RelatedObject $h | Select-Object Name, Type }
        EsxCli = $esxOut
    }
}

$vms = Get-Safe {
    Get-View -ViewType VirtualMachine -Property Name, Config.Template, Config.ExtraConfig, Config.Hardware.Device, Config.Firmware, Config.BootOptions, Config.MigrateEncryption, Config.FtEncryptionMode, Config.Version, Config.Tools, Guest.ToolsVersionStatus2, Guest.ToolsVersion |
        Select-Object -First 10 | ForEach-Object {
            [ordered]@{
                Name = $_.Name; Template = $_.Config.Template; Firmware = $_.Config.Firmware; SecureBoot = $_.Config.BootOptions.EfiSecureBootEnabled
                MigrateEncryption = $_.Config.MigrateEncryption; FtEncryptionMode = $_.Config.FtEncryptionMode; Version = $_.Config.Version
                ToolsUpgradePolicy = $_.Config.Tools.ToolsUpgradePolicy; ToolsStatus = $_.Guest.ToolsVersionStatus2; ToolsVersion = $_.Guest.ToolsVersion
                DeviceTypes = @($_.Config.Hardware.Device | ForEach-Object { "$($_.PSObject.TypeNames[0]) | $($_.DeviceInfo.Label)" })
                ExtraConfig = $(
                    $ec = [ordered]@{}
                    foreach ($o in @($_.Config.ExtraConfig | Where-Object { $_.Key -match '^(isolation|mks|RemoteDisplay|pciPassthru|tools|log|logging|sched\.mem|ethernet\d+\.filter)' })) { $ec[$o.Key] = $o.Value }
                    $ec
                )
            }
        }
}

[ordered]@{ Server = $vi.Name; Product = "$($vi.ProductLine) $($vi.Version) build $($vi.Build)"; PowerCLI = "$((Get-Module VMware.VimAutomation.Core).Version)"; Hosts = @($hosts | Where-Object { $_ -isnot [string] }); Vms = $vms } |
    ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutFile -Encoding utf8
Disconnect-VIServer -Server $vi -Confirm:$false
"Saved to $OutFile"
