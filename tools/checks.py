"""How each CIS VMware ESXi recommendation is tested.

The ESXi 8.0 v1.4.0 and ESXi 9.0 v1.0.0 benchmarks number their 134 recommendations the same way and audit
them the same way, so one catalogue serves both packs. `__P__` becomes the pack's function prefix
(CisEsxi8 / CisEsxi9) and `__CODE__` its code (CISESXI8 / CISESXI9).

Each entry:
  feature   Maester Feature (kebab-case)
  area      Maester Area (kebab-case)
  rt        ResourceType: Host, VirtualMachine, Datastore
  params    list of (PowerShell parameter declaration, comment)
  body      PowerShell body of the test function
  how       Markdown sentence(s) for the ">Note:" in the .md: how the test evaluates the recommendation
  manual    True when the test always asks for a manual review (the .md then shows the audit procedure)
"""

FEATURE = {
    '1': 'hardware', '2': 'base', '3': 'management', '4': 'logging', '5': 'network',
    '6.1': 'cim', '6.2': 'storage', '6.3': 'iscsi', '6.4': 'snmp', '6.5': 'ssh',
    '7': 'virtual-machines', '8': 'vmware-tools',
}

GUEST_REASON = ("The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which "
                "vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or "
                "`VMwareToolboxCmd.exe`), or through your guest configuration management.")


def adv(name, op, value, expected, how=None):
    """A host advanced setting compared with a fixed value."""
    val = ps_value(value)
    return dict(
        body=f"Test-__P__HostAdvancedSetting -Name '{name}' -Operator {op} -ExpectedValue {val} -Expected '{expected}'",
        how=how or f"This test reads the advanced setting `{name}` on every ESXi host in scope and passes when it {expected}.",
    )


def ps_value(value):
    if isinstance(value, bool):
        return '$true' if value else '$false'
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, (list, tuple)):
        return '@(' + ', '.join(ps_value(v) for v in value) + ')'
    if value is None:
        return '$null'
    if isinstance(value, str) and value.startswith('$'):
        return value
    return "'" + str(value).replace("'", "''") + "'"


def svc(key, label):
    return dict(
        body=f"Test-__P__HostService -Key '{key}' -Label '{label}'",
        how=f"This test reads the {label} service (`{key}`) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.",
    )


def ssh(key, op, value, expected):
    return dict(
        body=f"Test-__P__SshConfig -Key '{key}' -Operator {op} -ExpectedValue {ps_value(value)} -Expected '{expected}'",
        how=f"This test reads `{key}` from `esxcli system ssh server config list` on every ESXi host in scope and passes when {expected}. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.",
    )


def vmset(name, op, value, expected, missing_ok=False, how=None):
    m = ' -MissingIsCompliant' if missing_ok else ''
    default = ' A VM that does not set it passes, because the default is compliant.' if missing_ok else ' A VM that does not set it fails.'
    return dict(
        rt='VirtualMachine',
        body=f"Test-__P__VmSetting -Name '{name}' -Operator {op} -ExpectedValue {ps_value(value)}{m} -Expected '{expected}'",
        how=how or f"This test reads the advanced setting `{name}` of every virtual machine in scope and passes when it {expected}.{default}",
    )


def vmdev(types, label, review=False, how=None):
    t = ', '.join(f"'{x}'" for x in types)
    r = ' -ReviewOnly' if review else ''
    return dict(
        rt='VirtualMachine',
        body=f"Test-__P__VmDevice -DeviceType @({t}) -Label '{label}'{r}",
        how=how or (f"This test lists the virtual hardware of every virtual machine in scope and "
                    f"{'asks for a review of' if review else 'fails'} each VM that has a {label}. "
                    f"Remove the device, or exclude a VM that needs it with the `__CODE__.VmFilter` setting."),
    )


def manual(reason, rows=None, rt='Host'):
    """A recommendation that needs a manual review. rows: PowerShell that builds review rows."""
    reason = reason.replace("'", "''")
    if rows:
        body = rows + f"\nAdd-__P__ManualReview -Reason '{reason}' -Rows @($rows)"
    else:
        body = f"Add-__P__ManualReview -Reason '{reason}'"
    if rt == 'VirtualMachine':
        body = body.replace('-Rows @($rows)', "-Rows @($rows) -ObjectType 'virtual machine'")
    return dict(body=body, manual=True, rt=rt,
                how="This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. " + reason.replace("''", "'"))


HOST_VERSION_ROWS = """$rows = foreach ($h in (Get-__P__VMHost)) {
    New-__P__Row -Name $h.Name -Value "ESXi $($h.Version) build $($h.Build)" -Status Review
}"""

CHECKS = {
    # ---------------------------------------------------------------- 1 Hardware
    '1.1': manual("Firmware versions of the BIOS/UEFI, BMC, NICs, HBAs and other devices are not reported by the vSphere API. The hardware model and BIOS version of each host are listed below.",
                  rows="""$rows = foreach ($h in (Get-__P__VMHost)) {
    $bios = $h.ExtensionData.Hardware.BiosInfo
    New-__P__Row -Name $h.Name -Value "$($h.Manufacturer) $($h.Model); BIOS $($bios.BiosVersion) ($(if ($bios.ReleaseDate) { $bios.ReleaseDate.ToString('yyyy-MM-dd') }))" -Status Review
}"""),
    '1.2': manual("The UEFI Secure Boot state of the server firmware is read on the host with `/usr/lib/vmware/secureboot/bin/secureBoot.py -s`, which the vSphere API does not expose. The secure boot enforcement of ESXi itself is checked by recommendation 2.3."),
    '1.3': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $tb = Invoke-__P__EsxCli -VMHost $h -Command 'hardware.trustedboot.get'
    [ordered]@{ CPU = $h.ProcessorType; DrtmEnabled = $tb.DrtmEnabled; TpmPresent = $tb.TpmPresent }
} -Evaluate {
    param($v)
    if ($v.CPU -notmatch 'Intel') { return @{ Status = 'Pass'; Note = 'Not an Intel host.' } }
    if ("$($v.DrtmEnabled)" -eq 'true') { return 'Pass' }
    @{ Status = 'Review'; Note = 'Intel TXT (DRTM) is not enabled. If the server supports TXT, enable it in the firmware.' }
} -Expected 'Intel TXT (DRTM) is enabled on Intel hosts that support it.' -ValueHeader 'Trusted boot'""",
        how="This test reads `esxcli hardware trustedboot get` on every ESXi host in scope. An Intel host with DRTM enabled passes, a host with another CPU vendor passes, and an Intel host without DRTM asks for a review, because the test cannot tell whether the server supports TXT.",
        area='platform-security'),
    '1.4': dict(
        body="""Test-__P__HostEsxCli -Command 'hardware.trustedboot.get' -Property 'TpmPresent' -Operator eq -ExpectedValue $true -Expected 'A TPM is present and used by ESXi (`esxcli hardware trustedboot get` reports Tpm Present: true).'""",
        how="This test reads `esxcli hardware trustedboot get` on every ESXi host in scope and passes when a TPM is present. Check in the firmware that the TPM runs in 2.0 mode.",
        area='platform-security'),
    '1.5': manual("The configuration of the integrated management controller (iDRAC, iLO, XClarity, CIMC, ...) is not visible to vCenter Server. Review it in the controller or with the vendor's management tools."),
    '1.6': manual("Time synchronization of the integrated management controller is configured in the controller, which vCenter Server cannot read. Host time synchronization is checked by recommendations 2.6 and 2.7."),
    '1.7': manual("Remote logging of the integrated management controller is configured in the controller, which vCenter Server cannot read."),
    '1.8': manual("Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read."),
    '1.9': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) $h.ProcessorType } -Evaluate {
    param($v)
    if ($v -notmatch 'AMD') { return @{ Status = 'Pass'; Note = 'Not an AMD host.' } }
    @{ Status = 'Review'; Note = 'Check in the server firmware that SEV-ES is enabled.' }
} -Expected 'AMD SEV-ES is enabled in the firmware of AMD EPYC hosts.' -ValueHeader 'CPU'""",
        how="SEV-ES is a firmware setting that the vSphere API does not report. This test passes hosts that do not have AMD processors and asks for a review of AMD hosts.",
        area='platform-security', manual=True),
    '1.10': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) $h.ProcessorType } -Evaluate {
    param($v)
    if ($v -notmatch 'Intel') { return @{ Status = 'Pass'; Note = 'Not an Intel host.' } }
    @{ Status = 'Review'; Note = 'Check in the server firmware that SGX is enabled, if the processor supports it.' }
} -Expected 'Intel SGX is enabled in the firmware of Intel hosts that support it.' -ValueHeader 'CPU'""",
        how="SGX is a firmware setting that the vSphere API does not report. This test passes hosts that do not have Intel processors and asks for a review of Intel hosts.",
        area='platform-security', manual=True),
    '1.11': manual("External ports (USB, SD card, serial, ...) are enabled or disabled in the server firmware, which vCenter Server cannot read."),
    '1.12': adv('Net.BMCNetworkEnable', 'eq', 0, 'is 0'),

    # ---------------------------------------------------------------- 2 Base
    '2.1': manual("Compare the version and build of each host, listed below, with the Broadcom product lifecycle matrix.", rows=HOST_VERSION_ROWS),
    '2.2': dict(
        params=[("[MaesterParameter(Setting = '__CODE__.MinimumBuild')]\n        [int] $MinimumBuild = 0",
                 "The lowest ESXi build number that has all approved patches. 0: list the builds for a manual review.")],
        body="""if ($MinimumBuild -le 0) {
""" + "\n".join('    ' + l for l in HOST_VERSION_ROWS.split('\n')) + """
    return Add-__P__ManualReview -Reason 'Set the `__CODE__.MinimumBuild` setting to the build of your current patch baseline to check it automatically. The version and build of each host are listed below.' -Rows @($rows)
}
Test-__P__HostCheck -GetValue { param($h) [int]$h.Build } -Operator ge -ExpectedValue $MinimumBuild -Expected "The ESXi build is $MinimumBuild or later." -ValueHeader 'Build'""",
        how="With the `__CODE__.MinimumBuild` setting, this test passes hosts whose build is that build or later. Without it, the test lists the version and build of each host for a manual review.",
        area='patching', manual=True),
    '2.3': dict(
        body="""Test-__P__HostEsxCli -Command 'system.settings.encryption.get' -Property 'RequireSecureBoot' -Operator eq -ExpectedValue $true -Expected 'Secure Boot enforcement is required (`esxcli system settings encryption get` reports Require Secure Boot: true).'""",
        how="This test reads `esxcli system settings encryption get` on every ESXi host in scope and passes when Require Secure Boot is true.",
        area='platform-security'),
    '2.4': dict(
        body="""Test-__P__HostEsxCli -Command 'software.acceptance.get' -Operator in -ExpectedValue @('VMwareCertified', 'VMwareAccepted', 'PartnerSupported') -Expected 'The image profile acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.'""",
        how="This test reads `esxcli software acceptance get` on every ESXi host in scope and passes when the acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.",
        area='platform-security'),
    '2.5': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $o = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.settings.kernel.list' -Arguments @{ option = 'execInstalledOnly' }) | Select-Object -First 1
    [ordered]@{ Configured = $o.Configured; Runtime = $o.Runtime }
} -Evaluate {
    param($v)
    if ("$($v.Configured)" -match '^(?i)true$' -and "$($v.Runtime)" -match '^(?i)true$') { 'Pass' } else { 'Fail' }
} -Expected 'The kernel option execInstalledOnly is TRUE, both configured and at runtime.' -ValueHeader 'execInstalledOnly'""",
        how="This test reads `esxcli system settings kernel list -o execInstalledOnly` on every ESXi host in scope and passes when both the configured and the runtime value are TRUE.",
        area='platform-security'),
    '2.6': dict(
        params=[("[MaesterParameter(Setting = '__CODE__.NtpServers')]\n        [string[]] $NtpServers",
                 "The approved NTP servers. Empty: any configured NTP server is accepted.")],
        body="""Test-__P__HostCheck -GetValue { param($h) @(Get-VMHostNtpServer -VMHost $h -ErrorAction Stop) } -Evaluate {
    param($v, $h, $c)
    $servers = @($v | Where-Object { $_ })
    if ($servers.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No NTP server is configured.' } }
    $approved = @($c.NtpServers | Where-Object { $_ })
    if ($approved.Count -eq 0) { return 'Pass' }
    $other = @($servers | Where-Object { $_ -notin $approved })
    if ($other.Count -gt 0) { return @{ Status = 'Fail'; Note = "Not approved: $($other -join ', ')" } }
    'Pass'
} -Context @{ NtpServers = $NtpServers } -Expected $(if (@($NtpServers | Where-Object { $_ }).Count) { "Only approved NTP servers are configured: $($NtpServers -join ', ')." } else { 'At least one NTP server is configured.' }) -ValueHeader 'NTP servers'""",
        how="This test reads the NTP servers of every ESXi host in scope. It passes when at least one is configured and, when the `__CODE__.NtpServers` setting lists the approved servers, when every configured server is one of them.",
        area='time-sync'),
    '2.7': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $s = Get-__P__HostService -VMHost $h -Key 'ntpd'
    if ($s) { "Running: $($s.Running); Policy: $($s.Policy)" } else { $null }
} -Evaluate {
    param($v)
    if ("$v" -eq 'Running: True; Policy: on') { 'Pass' } else { 'Fail' }
} -Expected 'The NTP daemon (`ntpd`) is running and starts and stops with the host (policy `on`).' -ValueHeader 'NTP daemon'""",
        how="This test reads the NTP daemon service (`ntpd`) on every ESXi host in scope and passes when it is running and its startup policy is *Start and stop with host*.",
        area='time-sync'),
    '2.8': dict(
        body="""Test-__P__HostEsxCli -Command 'system.settings.encryption.get' -Property 'Mode' -Operator eq -ExpectedValue 'TPM' -Expected 'The configuration encryption mode is TPM (`esxcli system settings encryption get` reports Mode: TPM).'""",
        how="This test reads `esxcli system settings encryption get` on every ESXi host in scope and passes when the mode is TPM.",
        area='platform-security'),
    '2.9': adv('UserVars.SuppressHyperthreadWarning', 'eq', 0, 'is 0'),
    '2.10': adv('Mem.ShareForceSalting', 'eq', 2, 'is 2'),
    '2.11': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $o = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.settings.kernel.list' -Arguments @{ option = 'disableHwrng' }) | Select-Object -First 1
    if ($o) { [ordered]@{ Configured = $o.Configured; Runtime = $o.Runtime } } else { 'Not set' }
} -Evaluate {
    param($v)
    if ("$v" -eq 'Not set') { return 'Pass' }
    if ("$($v.Configured)" -match '^(?i)true$' -or "$($v.Runtime)" -match '^(?i)true$') { 'Fail' } else { 'Pass' }
} -Expected 'The kernel option disableHwrng is absent or FALSE.' -ValueHeader 'disableHwrng'""",
        how="This test reads `esxcli system settings kernel list -o disableHwrng` on every ESXi host in scope and passes when the option is absent or FALSE.",
        area='cryptography'),
    '2.12': adv('Mem.MemEagerZero', 'eq', 1, 'is 1'),

    # ---------------------------------------------------------------- 3 Management
    '3.1': svc('TSM-SSH', 'SSH'),
    '3.2': svc('TSM', 'ESXi Shell'),
    '3.3': adv('Config.HostAgent.plugins.solo.enableMob', 'eq', False, 'is false'),
    '3.4': svc('slpd', 'SLP'),
    '3.5': dict(
        body="""Test-__P__HostEsxCli -Command 'system.wbem.get' -Property 'Enabled' -Operator eq -ExpectedValue $false -Expected 'CIM (WBEM) is disabled (`esxcli system wbem get` reports Enabled: false).'""",
        how="This test reads `esxcli system wbem get` on every ESXi host in scope and passes when CIM (WBEM) is disabled. The state of the CIM service alone is not enough: WBEM can be enabled while the service shows as stopped.",
        area='attack-surface'),
    '3.6': dict(
        body="""Test-__P__HostEsxCli -Command 'system.snmp.get' -Property 'enable' -Operator eq -ExpectedValue $false -Expected 'SNMP is disabled (`esxcli system snmp get` reports Enable: false), unless it is required.'""",
        how="This test reads `esxcli system snmp get` on every ESXi host in scope and passes when SNMP is disabled. If SNMP is required, document the exception; recommendation 6.4.1 covers its hardening.",
        area='attack-surface'),
    '3.7': dict(
        params=[("[int] $MaximumSeconds = 600", "The longest accepted DCUI idle timeout in seconds.")],
        body="""Test-__P__HostAdvancedSetting -Name 'UserVars.DcuiTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)\"""",
        how="This test reads `UserVars.DcuiTimeOut` on every ESXi host in scope and passes when it is between 1 and 600 seconds. 0 turns the timeout off and fails."),
    '3.8': dict(
        params=[("[int] $MaximumSeconds = 300", "The longest accepted idle shell timeout in seconds.")],
        body="""Test-__P__HostAdvancedSetting -Name 'UserVars.ESXiShellInteractiveTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)\"""",
        how="This test reads `UserVars.ESXiShellInteractiveTimeOut` on every ESXi host in scope and passes when it is between 1 and 300 seconds. 0 turns the timeout off and fails."),
    '3.9': dict(
        params=[("[int] $MaximumSeconds = 3600", "The longest accepted time in seconds that the ESXi Shell and SSH stay enabled.")],
        body="""Test-__P__HostAdvancedSetting -Name 'UserVars.ESXiShellTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)\"""",
        how="This test reads `UserVars.ESXiShellTimeOut` on every ESXi host in scope and passes when it is between 1 and 3600 seconds. 0 turns the timeout off and fails."),
    '3.10': adv('UserVars.SuppressShellWarning', 'eq', 0, 'is 0'),
    '3.11': dict(
        params=[("[int] $MinimumLength = 15", "The shortest accepted password length for passwords that use four character classes (N4).")],
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__HostAdvancedSetting -VMHost $h -Name 'Security.PasswordQualityControl' } -Evaluate {
    param($v, $h, $c)
    if ("$v" -notmatch 'min=([^\\s]+)') { return @{ Status = 'Fail'; Note = 'No min= rule is set.' } }
    $min = $Matches[1].Split(',')
    if ($min.Count -ne 5) { return @{ Status = 'Fail'; Note = 'min= does not have five values (N0..N4).' } }
    $classes = @($min[0..3] | Where-Object { $_ -ne 'disabled' })
    $n4 = 0
    if ($classes.Count -gt 0) { return @{ Status = 'Fail'; Note = 'N0 to N3 must be disabled.' } }
    if (-not [int]::TryParse($min[4], [ref]$n4) -or $n4 -lt $c.MinimumLength) { return @{ Status = 'Fail'; Note = "N4 must be $($c.MinimumLength) or more." } }
    'Pass'
} -Context @{ MinimumLength = $MinimumLength } -Expected "``Security.PasswordQualityControl`` sets min=disabled,disabled,disabled,disabled,N4 with N4 of $MinimumLength or more." -ValueHeader 'Security.PasswordQualityControl'""",
        how="This test reads `Security.PasswordQualityControl` on every ESXi host in scope and passes when N0 to N3 of the `min=` rule are disabled and N4 is 15 or more.",
        area='access-control'),
    '3.12': dict(
        params=[("[int] $MaximumFailures = 5", "The highest accepted number of failed logins before an account is locked.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Security.AccountLockFailures' -Operator range -ExpectedValue @(1, $MaximumFailures) -Expected "is between 1 and $MaximumFailures (0 turns account lockout off)\"""",
        how="This test reads `Security.AccountLockFailures` on every ESXi host in scope and passes when it is between 1 and 5. 0 turns account lockout off and fails.",
        area='access-control'),
    '3.13': dict(
        params=[("[int] $MinimumSeconds = 900", "The shortest accepted account lockout duration in seconds.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Security.AccountUnlockTime' -Operator ge -ExpectedValue $MinimumSeconds -Expected "is $MinimumSeconds seconds or more\"""",
        how="This test reads `Security.AccountUnlockTime` on every ESXi host in scope and passes when it is 900 seconds or more.",
        area='access-control'),
    '3.14': dict(
        params=[("[int] $MinimumHistory = 5", "The lowest accepted number of remembered passwords.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Security.PasswordHistory' -Operator ge -ExpectedValue $MinimumHistory -Expected "is $MinimumHistory or more\"""",
        how="This test reads `Security.PasswordHistory` on every ESXi host in scope and passes when it is 5 or more.",
        area='access-control'),
    '3.15': dict(
        params=[("[int] $MaximumDays = 99999", "The longest password age your policy allows. 99999 (the default) means no periodic rotation is required.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Security.PasswordMaxDays' -Operator range -ExpectedValue @(1, $MaximumDays) -Expected "is between 1 and $MaximumDays days\"""",
        how="This test reads `Security.PasswordMaxDays` on every ESXi host in scope and passes when it is at most the `MaximumDays` parameter (default 99999, as CIS allows when policy does not require rotation). Set `MaximumDays` in `TestSettings` to your password policy.",
        area='access-control'),
    '3.16': dict(
        params=[("[int] $MaximumMinutes = 30", "The longest approved API session idle timeout in minutes.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Config.HostAgent.vmacore.soap.sessionTimeout' -Operator range -ExpectedValue @(1, $MaximumMinutes) -Expected "is between 1 and $MaximumMinutes minutes (0 turns the timeout off)\"""",
        how="This test reads `Config.HostAgent.vmacore.soap.sessionTimeout` on every ESXi host in scope and passes when it is between 1 and the approved value (default 30 minutes, set `MaximumMinutes` in `TestSettings`).",
        area='session-management'),
    '3.17': dict(
        params=[("[int] $MaximumSeconds = 900", "The longest approved Host Client idle timeout in seconds.")],
        body="""Test-__P__HostAdvancedSetting -Name 'UserVars.HostClientSessionTimeout' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)\"""",
        how="This test reads `UserVars.HostClientSessionTimeout` on every ESXi host in scope and passes when it is between 1 and the approved value (default 900 seconds, set `MaximumSeconds` in `TestSettings`).",
        area='session-management'),
    '3.18': dict(
        params=[("[MaesterParameter(Setting = '__CODE__.DcuiAccess')]\n        [string[]] $DcuiAccess",
                 "The users allowed to use the DCUI when lockdown mode is on. Empty: root.")],
        body="""$approved = @($DcuiAccess | Where-Object { $_ })
if ($approved.Count -eq 0) { $approved = @('root') }
Test-__P__HostCheck -GetValue { param($h) Get-__P__HostAdvancedSetting -VMHost $h -Name 'DCUI.Access' } -Evaluate {
    param($v, $h, $c)
    $users = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $extra = @($users | Where-Object { $_ -notin $c.Approved })
    $missing = @($c.Approved | Where-Object { $_ -notin $users })
    if ($extra.Count -or $missing.Count) {
        return @{ Status = 'Fail'; Note = (@($(if ($extra.Count) { "Not approved: $($extra -join ', ')" }), $(if ($missing.Count) { "Missing: $($missing -join ', ')" })) | Where-Object { $_ }) -join '. ' }
    }
    'Pass'
} -Context @{ Approved = $approved } -Expected "``DCUI.Access`` lists exactly the approved users: $($approved -join ', ')." -ValueHeader 'DCUI.Access'""",
        how="This test reads `DCUI.Access` on every ESXi host in scope and passes when it lists exactly the users in the `__CODE__.DcuiAccess` setting (default `root`).",
        area='access-control'),
    '3.19': dict(
        params=[("[MaesterParameter(Setting = '__CODE__.ExceptionUsers')]\n        [string[]] $ExceptionUsers",
                 "The users approved as lockdown mode exception users.")],
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $manager = Get-View -Id $h.ExtensionData.ConfigManager.HostAccessManager -Server (Get-__P__Server) -ErrorAction Stop
    try { @($manager.QueryLockdownExceptions()) }
    catch { throw "Reading the lockdown exception users was refused: the account needs Global.Settings on the host (see Permissions in the pack README)." }
} -Evaluate {
    param($v, $h, $c)
    $users = @($v | Where-Object { $_ })
    $extra = @($users | Where-Object { $_ -notin $c.Approved })
    if ($extra.Count) { return @{ Status = 'Fail'; Note = "Not approved: $($extra -join ', ')" } }
    'Pass'
} -Context @{ Approved = @($ExceptionUsers | Where-Object { $_ }) } -Expected $(if (@($ExceptionUsers | Where-Object { $_ }).Count) { "Exception users are only the approved users: $($ExceptionUsers -join ', ')." } else { 'No exception users are configured. List approved exception users in the `__CODE__.ExceptionUsers` setting.' }) -ValueHeader 'Exception users'""",
        how="This test reads the lockdown mode exception users of every ESXi host in scope and passes when each one is listed in the `__CODE__.ExceptionUsers` setting (empty by default, so any exception user fails until it is approved).",
        area='access-control'),
    '3.20': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) [string]$h.ExtensionData.Config.LockdownMode } -Operator in -ExpectedValue @('lockdownNormal', 'lockdownStrict') -Expected 'Lockdown mode is Normal or Strict.' -ValueHeader 'Lockdown mode'""",
        how="This test reads the lockdown mode of every ESXi host in scope and passes when it is Normal or Strict. Lockdown mode needs vCenter Server.",
        area='access-control'),
    '3.21': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) [string]$h.ExtensionData.Config.LockdownMode } -Operator eq -ExpectedValue 'lockdownStrict' -Expected 'Lockdown mode is Strict.' -ValueHeader 'Lockdown mode'""",
        how="This test reads the lockdown mode of every ESXi host in scope and passes when it is Strict.",
        area='access-control'),
    '3.22': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $accounts = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.account.list')
    $account = $accounts | Where-Object { $_.UserID -eq 'dcui' } | Select-Object -First 1
    if (-not $account) { return 'Not present' }
    $shell = $account.PSObject.Properties | Where-Object { $_.Name -match 'shell' } | Select-Object -First 1
    if ($shell) { "Shell access: $($shell.Value)" } else { 'Shell access: unknown' }
} -Evaluate {
    param($v)
    if ("$v" -eq 'Not present' -or "$v" -match '(?i)shell access: false') { 'Pass' }
    elseif ("$v" -match 'unknown') { 'Review' }
    else { 'Fail' }
} -Expected 'The dcui account has no shell access.' -ValueHeader 'dcui'""",
        how="This test reads `esxcli system account list` on every ESXi host in scope and passes when the `dcui` account has no shell access.",
        area='access-control'),
    '3.23': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $accounts = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.account.list')
    $account = $accounts | Where-Object { $_.UserID -eq 'vpxuser' } | Select-Object -First 1
    if (-not $account) { return 'Not present' }
    $shell = $account.PSObject.Properties | Where-Object { $_.Name -match 'shell' } | Select-Object -First 1
    if ($shell) { "Shell access: $($shell.Value)" } else { 'Shell access: unknown' }
} -Evaluate {
    param($v)
    if ("$v" -eq 'Not present' -or "$v" -match '(?i)shell access: false') { 'Pass' }
    elseif ("$v" -match 'unknown') { 'Review' }
    else { 'Fail' }
} -Expected 'The vpxuser account has no shell access.' -ValueHeader 'vpxuser'""",
        how="This test reads `esxcli system account list` on every ESXi host in scope and passes when the `vpxuser` account has no shell access. A host that vCenter Server does not manage has no `vpxuser` and passes.",
        area='access-control'),
    '3.24': adv('Annotations.WelcomeMessage', 'notempty', None, 'is set to the approved login banner',
                how="This test reads `Annotations.WelcomeMessage` on every ESXi host in scope and passes when a banner is set. Check that the text is your approved banner."),
    '3.25': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    [ordered]@{
        Banner = Get-__P__EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'banner'
        Issue  = Get-__P__HostAdvancedSetting -VMHost $h -Name 'Config.Etc.issue'
    }
} -Evaluate {
    param($v)
    if (-not $v.Banner -or "$($v.Banner)" -eq 'none') { return @{ Status = 'Fail'; Note = 'sshd has no Banner.' } }
    if ("$($v.Banner)" -eq '/etc/issue' -and -not "$($v.Issue)".Trim()) { return @{ Status = 'Fail'; Note = 'Config.Etc.issue (/etc/issue) is empty.' } }
    'Pass'
} -Expected 'The SSH daemon shows a banner (Banner /etc/issue) and `Config.Etc.issue` holds the approved text.' -ValueHeader 'SSH banner'""",
        how="This test reads the SSH daemon `banner` setting (`esxcli system ssh server config list`) and `Config.Etc.issue` on every ESXi host in scope. It passes when a banner is configured and /etc/issue is not empty. Check that the text is your approved banner.",
        area='access-control'),
    '3.26': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    try {
        $tls = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.tls.server.get') | Select-Object -First 1
        $tlsProfile = $tls.PSObject.Properties | Where-Object { $_.Name -match 'profile' } | Select-Object -First 1
        if ($tlsProfile) { return "Profile: $($tlsProfile.Value)" }
    } catch { $null = $_ }
    "Disabled protocols: $(Get-__P__HostAdvancedSetting -VMHost $h -Name 'UserVars.ESXiVPsDisabledProtocols')"
} -Evaluate {
    param($v)
    if ("$v" -match '^Profile: (.*)$') {
        switch -Regex ($Matches[1]) {
            '^NIST_2024' { return 'Pass' }
            '^MANUAL' { return @{ Status = 'Review'; Note = 'Manual TLS profile: check the configured protocols and ciphers.' } }
            default { return @{ Status = 'Fail'; Note = 'Use the NIST_2024 TLS profile.' } }
        }
    }
    $disabled = @("$v" -replace '^Disabled protocols: ', '' -split ',' | ForEach-Object { $_.Trim().ToLowerInvariant() })
    if (@('sslv3', 'tlsv1', 'tlsv1.1' | Where-Object { $_ -notin $disabled }).Count -eq 0) { 'Pass' } else { @{ Status = 'Fail'; Note = 'SSLv3, TLS 1.0 and TLS 1.1 must be disabled.' } }
} -Expected 'The host uses the NIST_2024 TLS profile, or (on builds without TLS profiles) disables SSLv3, TLS 1.0 and TLS 1.1.' -ValueHeader 'TLS'""",
        how="This test reads `esxcli system tls server get` on every ESXi host in scope and passes when the TLS profile is NIST_2024 (TLS 1.3 and 1.2 only). On builds without TLS profiles it checks that `UserVars.ESXiVPsDisabledProtocols` disables SSLv3, TLS 1.0 and TLS 1.1.",
        area='cryptography'),

    # ---------------------------------------------------------------- 4 Logging
    '4.1': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    [ordered]@{
        LogDir  = Get-__P__HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logDir'
        Scratch = Get-__P__HostAdvancedSetting -VMHost $h -Name 'ScratchConfig.CurrentScratchLocation'
    }
} -Evaluate {
    param($v)
    $dir = "$($v.LogDir)".Trim()
    if (-not $dir) { return @{ Status = 'Fail'; Note = 'Syslog.global.logDir is empty.' } }
    if ($dir -match '^\\[[^\\]]+\\]') { return 'Pass' }
    if ($dir -match 'scratch' -and "$($v.Scratch)" -match '^/vmfs/volumes/') { return @{ Status = 'Pass'; Note = 'Logs go to the scratch location, which is on persistent storage.' } }
    @{ Status = 'Fail'; Note = 'The log location is not on persistent storage.' }
} -Expected '`Syslog.global.logDir` points to a datastore, or to a scratch location on persistent storage (/vmfs/volumes/...).' -ValueHeader 'Log location'""",
        how="This test reads `Syslog.global.logDir` and `ScratchConfig.CurrentScratchLocation` on every ESXi host in scope. It passes when logs go to a datastore, or to a scratch location under /vmfs/volumes.",
    ),
    '4.2': dict(
        params=[("[MaesterParameter(Setting = '__CODE__.SyslogHosts')]\n        [string[]] $SyslogHosts",
                 "The approved remote log collectors, as they appear in Syslog.global.logHost (for example udp://syslog.contoso.local:514). Empty: any collector is accepted.")],
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logHost' } -Evaluate {
    param($v, $h, $c)
    $targets = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($targets.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No remote log collector is set.' } }
    if ($c.Approved.Count -eq 0) { return 'Pass' }
    $ok = @($targets | Where-Object { $t = $_; @($c.Approved | Where-Object { $t -like "*$_*" }).Count -gt 0 })
    if ($ok.Count -eq 0) { return @{ Status = 'Fail'; Note = 'None of the collectors is approved.' } }
    'Pass'
} -Context @{ Approved = @($SyslogHosts | Where-Object { $_ }) } -Expected '`Syslog.global.logHost` sends logs to an approved remote collector.' -ValueHeader 'Syslog.global.logHost'""",
        how="This test reads `Syslog.global.logHost` on every ESXi host in scope and passes when a remote collector is set and, when the `__CODE__.SyslogHosts` setting lists approved collectors, at least one of them is used.",
    ),
    '4.3': manual("What is sufficient depends on your log retention and investigation needs. The rotation settings of each host are listed below; also review `esxcli system syslog config logger list`.",
                  rows="""$rows = foreach ($h in (Get-__P__VMHost)) {
    try {
        $c = @(Invoke-__P__EsxCli -VMHost $h -Command 'system.syslog.config.get') | Select-Object -First 1
        $text = ($c.PSObject.Properties | Where-Object { $_.Name -match 'Rotat|Size' } | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join '; '
        New-__P__Row -Name $h.Name -Value $text -Status Review
    } catch {
        New-__P__Row -Name $h.Name -Value $null -Status Review -Note "Could not read the syslog configuration: $($_.Exception.Message)"
    }
}"""),
    '4.4': adv('Syslog.global.logLevel', 'eq', 'info', 'is info'),
    '4.5': adv('Syslog.global.logFiltersEnable', 'eq', False, 'is false'),
    '4.6': adv('Syslog.global.auditRecord.storageEnable', 'eq', True, 'is true'),
    '4.7': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    [ordered]@{
        Directory = Get-__P__HostAdvancedSetting -VMHost $h -Name 'Syslog.global.auditRecord.storageDirectory'
        Scratch   = Get-__P__HostAdvancedSetting -VMHost $h -Name 'ScratchConfig.CurrentScratchLocation'
    }
} -Evaluate {
    param($v)
    $dir = "$($v.Directory)".Trim()
    if (-not $dir) { return @{ Status = 'Fail'; Note = 'No audit record directory is set.' } }
    if ($dir -match '^(/vmfs/volumes/|\\[[^\\]]+\\])') { return 'Pass' }
    if ($dir -match '^(\\[\\]\\s*)?/scratch' -and "$($v.Scratch)" -match '^/vmfs/volumes/') { return @{ Status = 'Pass'; Note = 'The scratch location is on persistent storage.' } }
    @{ Status = 'Fail'; Note = 'The audit record directory is not on persistent storage.' }
} -Expected '`Syslog.global.auditRecord.storageDirectory` is on persistent storage (/vmfs/volumes/... or a scratch location on persistent storage).' -ValueHeader 'Audit record directory'""",
        how="This test reads `Syslog.global.auditRecord.storageDirectory` and `ScratchConfig.CurrentScratchLocation` on every ESXi host in scope and passes when audit records are stored under /vmfs/volumes.",
    ),
    '4.8': dict(
        params=[("[int] $MinimumMiB = 100", "The smallest accepted local audit record storage in MiB. Size it to hold at least seven days of audit records.")],
        body="""Test-__P__HostAdvancedSetting -Name 'Syslog.global.auditRecord.storageCapacity' -Operator ge -ExpectedValue $MinimumMiB -Expected "is $MinimumMiB MiB or more\"""",
        how="This test reads `Syslog.global.auditRecord.storageCapacity` on every ESXi host in scope and passes when it is at least `MinimumMiB` (default 100 MiB, the value of the VMware Security Configuration Guide). Seven days of records can need more on a busy host; set `MinimumMiB` in `TestSettings`.",
    ),
    '4.9': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    [ordered]@{
        RemoteEnable = Get-__P__HostAdvancedSetting -VMHost $h -Name 'Syslog.global.auditRecord.remoteEnable'
        LogHost      = Get-__P__HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logHost'
    }
} -Evaluate {
    param($v)
    if ("$($v.RemoteEnable)" -notmatch '^(?i)true$') { return @{ Status = 'Fail'; Note = 'Syslog.global.auditRecord.remoteEnable is not true.' } }
    if (-not "$($v.LogHost)".Trim()) { return @{ Status = 'Fail'; Note = 'Syslog.global.logHost is empty.' } }
    'Pass'
} -Expected '`Syslog.global.auditRecord.remoteEnable` is true and `Syslog.global.logHost` names a remote collector.' -ValueHeader 'Audit record forwarding'""",
        how="This test reads `Syslog.global.auditRecord.remoteEnable` and `Syslog.global.logHost` on every ESXi host in scope and passes when audit records are forwarded to a remote collector.",
    ),
    '4.10': adv('Syslog.global.certificate.checkSSLCerts', 'eq', True, 'is true'),
    '4.11': adv('Syslog.global.certificate.strictX509Compliance', 'eq', True, 'is true'),

    # ---------------------------------------------------------------- 5 Network
    '5.1': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $firewall = Get-View -Id $h.ExtensionData.ConfigManager.FirewallSystem -Server (Get-__P__Server) -ErrorAction Stop
    @($firewall.FirewallInfo.Ruleset | Where-Object {
            $_.Enabled -and $_.IpListUserConfigurable -ne $false -and $_.AllowedHosts.AllIp -and @($_.Rule | Where-Object { $_.Direction -eq 'inbound' }).Count -gt 0
        } | ForEach-Object { $_.Key })
} -Evaluate {
    param($v)
    if (@($v | Where-Object { $_ }).Count -eq 0) { 'Pass' } else { @{ Status = 'Fail'; Note = 'These enabled inbound services accept connections from all IP addresses.' } }
} -Expected 'Every enabled inbound firewall ruleset that can be restricted allows only specific IP addresses or networks.' -ValueHeader 'Rulesets open to all IP addresses'""",
        how="This test reads the firewall rulesets of every ESXi host in scope and fails a host where an enabled ruleset with inbound rules allows all IP addresses.",
        area='firewall'),
    '5.2': dict(
        body="""Test-__P__HostCheck -GetValue {
    param($h)
    $f = @(Invoke-__P__EsxCli -VMHost $h -Command 'network.firewall.get') | Select-Object -First 1
    [ordered]@{ Enabled = $f.Enabled; DefaultAction = $f.DefaultAction }
} -Evaluate {
    param($v)
    if ("$($v.Enabled)" -match '^(?i)true$' -and "$($v.DefaultAction)" -match '^(?i)drop$') { 'Pass' } else { 'Fail' }
} -Expected 'The firewall is enabled and its default action is DROP.' -ValueHeader 'Firewall'""",
        how="This test reads `esxcli network firewall get` on every ESXi host in scope and passes when the firewall is enabled and drops traffic by default. Review the enabled rulesets with `esxcli network firewall ruleset list`.",
        area='firewall'),
    '5.3': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__HostAdvancedSetting -VMHost $h -Name 'Net.DVFilterBindIpAddress' } -Evaluate {
    param($v)
    if (-not "$v".Trim()) { 'Pass' } else { @{ Status = 'Review'; Note = 'Set: check that this is the address of an approved security appliance.' } }
} -Expected '`Net.DVFilterBindIpAddress` is empty, unless a dvFilter security appliance is used.' -ValueHeader 'Net.DVFilterBindIpAddress'""",
        how="This test reads `Net.DVFilterBindIpAddress` on every ESXi host in scope. It passes when the setting is empty and asks for a review when it is set, because an approved dvFilter appliance needs it.",
    ),
    '5.4': adv('Net.BlockGuestBPDU', 'eq', 1, 'is 1'),
    '5.5': manual("Check that no VMkernel interface or NIC is used for hardware management (for example the vusb0 Redfish host interface), unless it is required. The VMkernel interfaces of each host are listed below.",
                  rows="""$rows = foreach ($h in (Get-__P__VMHost)) {
    $nics = @(Get-VMHostNetworkAdapter -VMHost $h -ErrorAction Stop | ForEach-Object { if ($_.PortGroupName) { "$($_.Name) ($($_.PortGroupName))" } else { $_.Name } })
    New-__P__Row -Name $h.Name -Value ($nics -join ', ') -Status Review
}"""),
    '5.6': dict(
        body="Test-__P__VSwitchSecurity -Policy 'ForgedTransmits' -Label 'Forged transmits'",
        how="This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts forged transmits. Distributed switches are not checked.",
        rt='Host'),
    '5.7': dict(
        body="Test-__P__VSwitchSecurity -Policy 'MacChanges' -Label 'MAC address changes'",
        how="This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts MAC address changes. Distributed switches are not checked.",
        rt='Host'),
    '5.8': dict(
        body="Test-__P__VSwitchSecurity -Policy 'AllowPromiscuous' -Label 'Promiscuous mode'",
        how="This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts promiscuous mode. Distributed switches are not checked.",
        rt='Host'),
    '5.9': dict(
        params=[("[int] $NativeVlanId = 1", "The default or native VLAN ID of your physical switches.")],
        body="Test-__P__PortGroupVlan -DisallowedVlanId $NativeVlanId -Label \"the native VLAN ($NativeVlanId)\"",
        how="This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses the native VLAN (default 1; set `NativeVlanId` in `TestSettings`).",
        rt='Host'),
    '5.10': dict(
        body="Test-__P__PortGroupVlan -DisallowedVlanId 4095 -Label 'Virtual Guest Tagging (VLAN 4095)'",
        how="This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses VLAN 4095 (Virtual Guest Tagging). Exclude a host that needs VGT with the `__CODE__.HostFilter` setting.",
        rt='Host'),
    '5.11': manual("Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.",
                   rows="""$rows = foreach ($h in (Get-__P__VMHost)) {
    $vmk = @(Get-VMHostNetworkAdapter -VMHost $h -VMKernel -ErrorAction Stop | ForEach-Object {
            $traffic = @(
                $(if ($_.ManagementTrafficEnabled) { 'Management' }), $(if ($_.VMotionEnabled) { 'vMotion' }),
                $(if ($_.VsanTrafficEnabled) { 'vSAN' }), $(if ($_.FaultToleranceLoggingEnabled) { 'FT' })
            ) | Where-Object { $_ }
            "$($_.Name) $($_.IP) [$($traffic -join '/')]"
        })
    New-__P__Row -Name $h.Name -Value ($vmk -join '; ') -Status Review
}"""),

    # ---------------------------------------------------------------- 6 Services
    '6.1.1': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__EsxCliValue -VMHost $h -Command 'system.wbem.get' -Property 'Enabled' } -Evaluate {
    param($v)
    if ("$v" -match '^(?i)false$') { @{ Status = 'Pass'; Note = 'CIM is disabled.' } }
    else { @{ Status = 'Review'; Note = 'CIM is enabled: check that only a dedicated, least-privileged account (Host.Config.SystemManagement, Host.CIM.CIMInteraction) uses it.' } }
} -Expected 'CIM is disabled, or only a dedicated least-privileged account can use it.' -ValueHeader 'WBEM enabled'""",
        how="This test reads `esxcli system wbem get` on every ESXi host in scope. It passes a host where CIM (WBEM) is disabled and asks for a review of the accounts that can use it where it is enabled.",
        manual=True),
    '6.2.1': manual("Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product."),
    '6.2.2': dict(
        rt='Datastore',
        body="""$datastores = @(Get-Datastore -RelatedObject (Get-__P__VMHost) -ErrorAction Stop | Sort-Object Name -Unique)
$names = @{}
foreach ($d in $datastores) { $names[$d.Name] = 1 + [int]$names[$d.Name] }
$rows = foreach ($d in $datastores) {
    if ($names[$d.Name] -gt 1) { New-__P__Row -Name $d.Name -Value $d.Type -Status Fail -Note 'Another datastore has the same name.' }
    elseif ($d.Name -match '^datastore\\d+( \\(\\d+\\))?$') { New-__P__Row -Name $d.Name -Value $d.Type -Status Fail -Note 'Default name: give it a unique, descriptive name.' }
    else { New-__P__Row -Name $d.Name -Value $d.Type -Status Pass }
}
Complete-__P__Check -Rows @($rows) -ObjectType 'datastore' -Expected 'Every datastore has a unique, descriptive name (not a default name such as datastore1).' -ValueHeader 'Type'""",
        how="This test lists the datastores of the ESXi hosts in scope and fails duplicate names and default names such as `datastore1` or `datastore1 (1)`.",
    ),
    '6.3.1': dict(
        body="""$rows = foreach ($h in (Get-__P__VMHost)) {
    foreach ($hba in @(Get-VMHostHba -VMHost $h -Type IScsi -ErrorAction Stop)) {
        $auth = $hba.ExtensionData.AuthenticationProperties
        $value = "CHAP: $($auth.ChapAuthenticationType); Mutual CHAP: $($auth.MutualChapAuthenticationType)"
        $ok = $auth.ChapAuthEnabled -and $auth.ChapAuthenticationType -eq 'chapRequired' -and $auth.MutualChapAuthenticationType -eq 'chapRequired'
        New-__P__Row -Name "$($h.Name) / $($hba.Device)" -Value $value -Status $(if ($ok) { 'Pass' } else { 'Fail' })
    }
}
Complete-__P__Check -Rows @($rows) -ObjectType 'iSCSI adapter' -ObjectHeader 'Host / iSCSI adapter' -Expected 'Every iSCSI adapter requires CHAP and mutual (bidirectional) CHAP.' -ValueHeader 'Authentication' -EmptyResult '✅ No iSCSI adapters are configured on the hosts in scope, so this recommendation does not apply.'""",
        how="This test reads the authentication of every iSCSI adapter on the ESXi hosts in scope and passes when each one requires CHAP and mutual CHAP. Hosts without iSCSI adapters pass.",
    ),
    '6.3.2': dict(
        body="""$rows = foreach ($h in (Get-__P__VMHost)) {
    foreach ($hba in @(Get-VMHostHba -VMHost $h -Type IScsi -ErrorAction Stop)) {
        $auth = $hba.ExtensionData.AuthenticationProperties
        if ($auth.ChapAuthEnabled -or $auth.MutualChapAuthenticationType -ne 'chapProhibited') {
            New-__P__Row -Name "$($h.Name) / $($hba.Device)" -Value "CHAP name: $($auth.ChapName); Mutual CHAP name: $($auth.MutualChapName)" -Status Review
        }
    }
}
Complete-__P__Check -Rows @($rows) -ObjectType 'iSCSI adapter' -ObjectHeader 'Host / iSCSI adapter' -Expected 'Each iSCSI adapter uses its own CHAP secrets.' -ValueHeader 'CHAP' -Note 'CHAP secrets cannot be read back from the hosts. Check that every adapter (and the target side) uses a unique secret.' -EmptyResult '✅ No iSCSI adapters use CHAP on the hosts in scope, so this recommendation does not apply.'""",
        how="CHAP secrets cannot be read back from a host. This test lists every iSCSI adapter that uses CHAP for a review, and passes when none does.",
        manual=True),
    '6.4.1': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__EsxCliValue -VMHost $h -Command 'system.snmp.get' -Property 'enable' } -Evaluate {
    param($v)
    if ("$v" -match '^(?i)false$') { @{ Status = 'Pass'; Note = 'SNMP is disabled.' } }
    else { @{ Status = 'Review'; Note = 'SNMP is enabled: check communities, targets, SNMPv3 users and the snmp firewall ruleset with esxcli system snmp get.' } }
} -Expected 'SNMP is disabled, or limited to approved targets with SNMPv3 where possible.' -ValueHeader 'SNMP enabled'""",
        how="This test reads `esxcli system snmp get` on every ESXi host in scope. It passes a host where SNMP is disabled and asks for a review of the SNMP configuration where it is enabled.",
        manual=True),
    '6.5.1': dict(
        params=[("[string[]] $ApprovedCiphers = @('aes256-gcm@openssh.com', 'aes128-gcm@openssh.com', 'aes256-ctr', 'aes192-ctr', 'aes128-ctr')",
                 "The FIPS 140-2/140-3 validated ciphers your organisation approves.")],
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'ciphers' } -Evaluate {
    param($v, $h, $c)
    $ciphers = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($ciphers.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No cipher list is set.' } }
    $other = @($ciphers | Where-Object { $_ -notin $c.Approved })
    if ($other.Count) { return @{ Status = 'Fail'; Note = "Not approved: $($other -join ', ')" } }
    'Pass'
} -Context @{ Approved = $ApprovedCiphers } -Expected "The SSH daemon uses only approved ciphers: $($ApprovedCiphers -join ', ')." -ValueHeader 'ciphers'""",
        how="This test reads `ciphers` from `esxcli system ssh server config list` on every ESXi host in scope and passes when every cipher is in the approved list (AES-GCM and AES-CTR by default; set `ApprovedCiphers` in `TestSettings`).",
    ),
    '6.5.2': dict(
        body="""Test-__P__HostEsxCli -Command 'system.security.fips140.ssh.get' -Property 'Enabled' -Operator eq -ExpectedValue $true -Expected 'SSH uses the FIPS 140 validated cryptographic module (`esxcli system security fips140 ssh get` reports Enabled: true).'""",
        how="This test reads `esxcli system security fips140 ssh get` on every ESXi host in scope and passes when FIPS 140 mode is enabled for SSH. Also review installed VIBs for replacement SSH or crypto binaries.",
    ),
    '6.5.3': ssh('gatewayports', 'eq', 'no', 'GatewayPorts is no'),
    '6.5.4': ssh('hostbasedauthentication', 'eq', 'no', 'HostbasedAuthentication is no'),
    '6.5.5': dict(
        params=[("[int] $MaximumCount = 3", "The highest approved ClientAliveCountMax.")],
        body="""Test-__P__SshConfig -Key 'clientalivecountmax' -Operator range -ExpectedValue @(1, $MaximumCount) -Expected "ClientAliveCountMax is between 1 and $MaximumCount\"""",
        how="This test reads `clientalivecountmax` from `esxcli system ssh server config list` on every ESXi host in scope and passes when it is between 1 and the approved value (default 3, set `MaximumCount` in `TestSettings`).",
    ),
    '6.5.6': dict(
        params=[("[int] $MaximumSeconds = 200", "The highest approved ClientAliveInterval in seconds.")],
        body="""Test-__P__SshConfig -Key 'clientaliveinterval' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "ClientAliveInterval is between 1 and $MaximumSeconds seconds\"""",
        how="This test reads `clientaliveinterval` from `esxcli system ssh server config list` on every ESXi host in scope and passes when it is between 1 and the approved value (default 200 seconds, set `MaximumSeconds` in `TestSettings`).",
    ),
    '6.5.7': dict(
        body="""Test-__P__HostCheck -GetValue { param($h) Get-__P__EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'banner' } -Evaluate {
    param($v)
    if ("$v".Trim() -and "$v" -ne 'none') { 'Pass' } else { 'Fail' }
} -Expected 'The SSH daemon shows a banner before login (Banner /etc/issue).' -ValueHeader 'banner'""",
        how="This test reads `banner` from `esxcli system ssh server config list` on every ESXi host in scope and passes when a banner file is set. Check that the file holds your approved text (recommendation 3.25).",
    ),
    '6.5.8': ssh('ignorerhosts', 'eq', 'yes', 'IgnoreRhosts is yes'),
    '6.5.9': ssh('allowstreamlocalforwarding', 'eq', 'no', 'AllowStreamLocalForwarding is no'),
    '6.5.10': ssh('allowtcpforwarding', 'eq', 'no', 'AllowTcpForwarding is no'),
    '6.5.11': ssh('permittunnel', 'eq', 'no', 'PermitTunnel is no'),
    '6.5.12': ssh('permituserenvironment', 'eq', 'no', 'PermitUserEnvironment is no'),

    # ---------------------------------------------------------------- 7 Virtual machines
    '7.1': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue {
    param($vm)
    "Firmware: $($vm.Config.Firmware); Secure Boot: $([bool]$vm.Config.BootOptions.EfiSecureBootEnabled)"
} -Evaluate {
    param($v)
    if ("$v" -match 'Secure Boot: True') { 'Pass' }
    elseif ("$v" -match 'Firmware: bios') { @{ Status = 'Fail'; Note = 'BIOS firmware: switch to EFI to use Secure Boot.' } }
    else { 'Fail' }
} -Expected 'The VM uses EFI firmware with Secure Boot enabled.' -ValueHeader 'Boot'""",
        how="This test reads the firmware and boot options of every virtual machine in scope and passes when Secure Boot is enabled."),
    '7.2': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) [string]$vm.Config.MigrateEncryption } -Operator eq -ExpectedValue 'required' -Expected 'Encrypted vMotion is Required.' -ValueHeader 'Encrypted vMotion'""",
        how="This test reads the encrypted vMotion setting of every virtual machine in scope and passes when it is Required (the default is Opportunistic)."),
    '7.3': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) [string]$vm.Config.FtEncryptionMode } -Operator eq -ExpectedValue 'ftEncryptionRequired' -Expected 'Encrypted Fault Tolerance is Required.' -ValueHeader 'Encrypted FT'""",
        how="This test reads the Fault Tolerance encryption mode of every virtual machine in scope and passes when it is Required (the default is Opportunistic)."),
    '7.4': vmset('mks.enable3d', 'eq', False, 'is FALSE or not set', missing_ok=True),
    '7.5': vmset('tools.guest.desktop.autolock', 'eq', True, 'is TRUE'),
    '7.6': vmset('RemoteDisplay.maxConnections', 'eq', 1, 'is 1'),
    '7.7': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) Get-__P__VmExtraConfig -Vm $vm -Name 'pciPassthru*.present' } -MissingIsCompliant -Evaluate {
    param($v)
    if (@($v.Values | Where-Object { "$_" -match '^(?i)true$' }).Count -gt 0) { @{ Status = 'Fail'; Note = 'A PCI/PCIe passthrough device is attached.' } } else { 'Pass' }
} -Expected 'No `pciPassthru*.present` setting is TRUE.' -ValueHeader 'pciPassthru*.present'""",
        how="This test reads the `pciPassthru*.present` settings of every virtual machine in scope and fails a VM where any is TRUE. Exclude a VM that needs passthrough with the `__CODE__.VmFilter` setting."),
    '7.8': vmset('isolation.device.edit.disable', 'eq', True, 'is TRUE'),
    '7.9': vmset('isolation.device.connectable.disable', 'eq', True, 'is TRUE'),
    '7.10': vmdev(['VirtualSoundCard', 'VirtualEnsoniq1371', 'VirtualHdAudioCard', 'VirtualSoundBlaster16'], 'sound card'),
    '7.11': vmdev(['VirtualAHCIController'], 'SATA (AHCI) controller', review=True,
                  how="This test lists the virtual hardware of every virtual machine in scope and asks for a review of each VM that has a SATA (AHCI) controller, which may back a required disk or CD/DVD drive."),
    '7.12': vmdev(['VirtualUSBController', 'VirtualUSBXHCIController', 'VirtualUSB'], 'USB controller or device'),
    '7.13': vmdev(['VirtualSerialPort'], 'serial port'),
    '7.14': vmdev(['VirtualParallelPort'], 'parallel port'),
    '7.15': vmdev(['VirtualCdrom'], 'CD/DVD drive'),
    '7.16': vmdev(['VirtualFloppy'], 'floppy drive'),
    '7.17': vmset('isolation.tools.dnd.disable', 'eq', True, 'is TRUE or not set', missing_ok=True),
    '7.18': vmset('isolation.tools.copy.disable', 'eq', True, 'is TRUE or not set', missing_ok=True),
    '7.19': vmset('isolation.tools.paste.disable', 'eq', True, 'is TRUE or not set', missing_ok=True),
    '7.20': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) Get-__P__VmExtraConfig -Vm $vm -Name 'ethernet*.filter*.name' } -MissingIsCompliant -Evaluate {
    param($v)
    @{ Status = 'Review'; Note = 'A dvFilter is configured: check that it belongs to an approved security appliance.' }
} -Expected 'No `ethernet*.filter*.name` setting is set, unless it names an approved dvFilter.' -ValueHeader 'dvFilter'""",
        how="This test reads the `ethernet*.filter*.name` settings of every virtual machine in scope. It passes VMs without a dvFilter and asks for a review of VMs with one.",
        manual=True),
    '7.21': vmset('isolation.tools.diskShrink.disable', 'eq', True, 'is TRUE'),
    '7.22': vmset('isolation.tools.diskWiper.disable', 'eq', True, 'is TRUE'),
    '7.23': dict(
        rt='VirtualMachine',
        body="""$salts = @{}
foreach ($vm in (Get-__P__VmView)) {
    $salt = Get-__P__VmExtraConfig -Vm $vm -Name 'sched.mem.pshare.salt'
    if ($salt) { $salts["$salt"] = 1 + [int]$salts["$salt"] }
}
Test-__P__VmCheck -GetValue { param($vm) Get-__P__VmExtraConfig -Vm $vm -Name 'sched.mem.pshare.salt' } -MissingIsCompliant -Evaluate {
    param($v, $vm, $c)
    if ($c.Salts["$v"] -gt 1) { @{ Status = 'Fail'; Note = 'Other VMs use the same salt, so they share memory pages.' } } else { 'Pass' }
} -Context @{ Salts = $salts } -Expected '`sched.mem.pshare.salt` is not set, or is unique to the VM.' -ValueHeader 'sched.mem.pshare.salt'""",
        how="This test reads `sched.mem.pshare.salt` of every virtual machine in scope and fails VMs that share a salt with another VM. Recommendation 2.10 checks that hosts restrict page sharing."),
    '7.24': vmset('tools.guestlib.enableHostInfo', 'eq', False, 'is FALSE or not set', missing_ok=True),
    '7.25': vmset('logging', 'eq', True, 'is TRUE or not set', missing_ok=True),
    '7.26': dict(
        rt='VirtualMachine',
        params=[("[int] $MaximumLogs = 10", "The highest accepted number of retained VM log files.")],
        body="""Test-__P__VmSetting -Name 'log.keepOld' -Operator range -ExpectedValue @(1, $MaximumLogs) -Expected "is between 1 and $MaximumLogs\"""",
        how="This test reads `log.keepOld` of every virtual machine in scope and passes when it is set to 10 or less. A VM that does not set it fails."),
    '7.27': dict(
        rt='VirtualMachine',
        params=[("[int] $MaximumBytes = 1024000", "The largest accepted VM log file size in bytes.")],
        body="""Test-__P__VmSetting -Name 'log.rotateSize' -Operator range -ExpectedValue @(1, $MaximumBytes) -Expected "is between 1 and $MaximumBytes bytes\"""",
        how="This test reads `log.rotateSize` of every virtual machine in scope and passes when it is set to 1024000 bytes or less. A VM that does not set it fails."),
    '7.28': dict(
        rt='VirtualMachine',
        params=[("[int] $MaximumBytes = 1048576", "The largest approved size in bytes of the information VMware Tools may write to the VMX file.")],
        body="""Test-__P__VmSetting -Name 'tools.setInfo.sizeLimit' -Operator range -ExpectedValue @(1, $MaximumBytes) -MissingIsCompliant -Expected "is between 1 and $MaximumBytes bytes, or not set (default 1048576)\"""",
        how="This test reads `tools.setInfo.sizeLimit` of every virtual machine in scope and passes when it is 1048576 bytes or less, or not set (the default is 1048576)."),
    '7.29': dict(
        rt='VirtualMachine',
        params=[("[int] $MinimumVersion = 19", "The lowest accepted virtual hardware version.")],
        body="""Test-__P__VmCheck -GetValue { param($vm) [string]$vm.Config.Version } -Evaluate {
    param($v, $vm, $c)
    if ("$v" -match '^vmx-(\\d+)$' -and [int]$Matches[1] -ge $c.Minimum) { 'Pass' } else { 'Fail' }
} -Context @{ Minimum = $MinimumVersion } -Expected "The virtual hardware version is vmx-$MinimumVersion or later." -ValueHeader 'Hardware version'""",
        how="This test reads the virtual hardware version of every virtual machine in scope and passes when it is vmx-19 or later."),

    # ---------------------------------------------------------------- 8 VMware Tools
    '8.1': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) "$($vm.Guest.ToolsVersionStatus2) ($($vm.Guest.ToolsVersion))" } -Evaluate {
    param($v)
    switch -Regex ("$v") {
        '^guestToolsTooOld|^guestToolsBlacklisted' { return 'Fail' }
        '^guestToolsUnmanaged' { return @{ Status = 'Review'; Note = 'Managed by the guest (open-vm-tools): check the version in the guest.' } }
        '^guestToolsNotInstalled' { return @{ Status = 'Review'; Note = 'VMware Tools is not installed or not running.' } }
        default { return 'Pass' }
    }
} -Expected 'VMware Tools is a version that vCenter Server reports as supported.' -ValueHeader 'Tools status (version)'""",
        how="This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope. It fails versions reported as too old or blocklisted, and asks for a review of guests that manage their own tools (open-vm-tools) or have none running.",
        area='patching'),
    '8.2': dict(
        rt='VirtualMachine',
        body="""Test-__P__VmCheck -GetValue { param($vm) "$($vm.Guest.ToolsVersionStatus2) ($($vm.Guest.ToolsVersion))" } -Evaluate {
    param($v)
    switch -Regex ("$v") {
        '^guestToolsCurrent|^guestToolsSupportedNew|^guestToolsTooNew' { return 'Pass' }
        '^guestToolsUnmanaged' { return @{ Status = 'Review'; Note = 'Managed by the guest (open-vm-tools): check that the guest package is up to date.' } }
        '^guestToolsNotInstalled' { return @{ Status = 'Review'; Note = 'VMware Tools is not installed or not running.' } }
        default { return 'Fail' }
    }
} -Expected 'VMware Tools is current.' -ValueHeader 'Tools status (version)'""",
        how="This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope and passes when it is current. Guests that manage their own tools (open-vm-tools) or have none running need a review.",
        area='patching'),
    '8.3': dict(
        rt='VirtualMachine',
        params=[("[string] $UpgradePolicy = ''", "The approved VMware Tools upgrade policy: manual or upgradeAtPowerCycle. Empty: list the policies for a review.")],
        body="""Test-__P__VmCheck -GetValue { param($vm) [string]$vm.Config.Tools.ToolsUpgradePolicy } -Evaluate {
    param($v, $vm, $c)
    if (-not $c.Policy) { return 'Review' }
    if ("$v" -eq $c.Policy) { 'Pass' } else { 'Fail' }
} -Context @{ Policy = $UpgradePolicy } -Expected $(if ($UpgradePolicy) { "The VMware Tools upgrade policy is $UpgradePolicy." } else { 'The VMware Tools upgrade policy matches your change management. Set `UpgradePolicy` in `TestSettings` to check it.' }) -ValueHeader 'Upgrade policy'""",
        how="This test reads the VMware Tools upgrade policy of every virtual machine in scope. With the `UpgradePolicy` test parameter it passes VMs that use that policy; without it, it lists the policies for a review.",
        area='patching'),
    '8.4': manual(GUEST_REASON.replace('(tools.conf)', '(tools.conf, `[deployPkg] enable-customization`)'), rt='VirtualMachine'),
    '8.5': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.6': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.7': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.8': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.9': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.10': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.11': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.12': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.13': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.14': manual(GUEST_REASON, rt='VirtualMachine'),
    '8.15': manual(GUEST_REASON, rt='VirtualMachine'),
}

# Areas not set above, by recommendation prefix.
AREA_DEFAULTS = [
    ('1.', 'hardware-management'), ('2.9', 'platform-security'), ('2.10', 'memory'), ('2.12', 'memory'),
    ('3.1', 'remote-access'), ('3.2', 'remote-access'), ('3.3', 'attack-surface'), ('3.4', 'attack-surface'),
    ('3.5', 'attack-surface'), ('3.6', 'attack-surface'), ('3.7', 'session-management'), ('3.8', 'session-management'),
    ('3.9', 'session-management'), ('3.10', 'remote-access'), ('3.24', 'access-control'), ('4.', 'logging'),
    ('5.', 'network-security'), ('6.1', 'attack-surface'), ('6.2', 'storage'), ('6.3', 'authentication'),
    ('6.4', 'attack-surface'), ('6.5', 'remote-access'), ('7.', 'vm-hardening'), ('8.', 'vm-hardening'),
]

# MITRE ATT&CK techniques each recommendation helps prevent or detect (ATT&CK Enterprise v19, the release
# Maester pins). The CIS ESXi benchmarks do not map to ATT&CK: this mapping is the pack's own. 'None' marks a
# recommendation with no matching attack technique (time sync, banners, naming, side-channel hardening).
MITRE = {
    '1.1': ['T1542.001', 'T1495'], '1.2': ['T1542.003', 'T1014'], '1.3': ['T1542.001', 'T1014'],
    '1.4': ['T1542.001', 'T1553.006'], '1.5': ['T1078.001', 'T1133', 'T1495'], '1.6': ['None'],
    '1.7': ['T1070'], '1.8': ['T1078.001', 'T1110'], '1.9': ['T1003', 'T1005'], '1.10': ['T1003', 'T1005'],
    '1.11': ['T1200', 'T1091', 'T1052'], '1.12': ['T1599', 'T1133'],
    '2.1': ['T1190', 'T1210', 'T1068'], '2.2': ['T1190', 'T1210', 'T1068'], '2.3': ['T1553.006', 'T1542', 'T1014'],
    '2.4': ['T1553.006', 'T1554', 'T1014'], '2.5': ['T1554', 'T1059.004', 'T1014'], '2.6': ['None'], '2.7': ['None'],
    '2.8': ['T1552', 'T1005'], '2.9': ['None'], '2.10': ['None'], '2.11': ['T1600'], '2.12': ['T1005', 'T1552'],
    '3.1': ['T1021.004', 'T1059.012'], '3.2': ['T1059.012', 'T1059.004'], '3.3': ['T1190', 'T1082'],
    '3.4': ['T1210', 'T1190'], '3.5': ['T1210', 'T1046'], '3.6': ['T1602.001', 'T1046'], '3.7': ['T1078'],
    '3.8': ['T1563', 'T1059.012'], '3.9': ['T1021.004', 'T1059.012'], '3.10': ['T1059.012', 'T1685'],
    '3.11': ['T1110.001', 'T1110.002', 'T1110.003'], '3.12': ['T1110.001', 'T1110.003'], '3.13': ['T1110.001'],
    '3.14': ['T1110.004', 'T1078'], '3.15': ['T1110.004', 'T1078'], '3.16': ['T1550', 'T1078'], '3.17': ['T1550', 'T1078'],
    '3.18': ['T1078.003', 'T1098'], '3.19': ['T1078.003', 'T1098'], '3.20': ['T1078.003', 'T1021', 'T1059.012'],
    '3.21': ['T1078.003', 'T1021', 'T1059.012'], '3.22': ['T1078.003', 'T1059.012'], '3.23': ['T1078.003', 'T1059.012'],
    '3.24': ['None'], '3.25': ['None'], '3.26': ['T1689', 'T1557', 'T1040'],
    '4.1': ['T1685.006', 'T1070'], '4.2': ['T1685.006', 'T1070'], '4.3': ['T1070'], '4.4': ['T1685', 'T1070'],
    '4.5': ['T1685', 'T1070'], '4.6': ['T1685.004', 'T1070'], '4.7': ['T1685.006', 'T1070'], '4.8': ['T1070'],
    '4.9': ['T1685.006', 'T1070'], '4.10': ['T1557', 'T1070'], '4.11': ['T1557', 'T1070'],
    '5.1': ['T1133', 'T1210', 'T1021'], '5.2': ['T1686', 'T1046', 'T1210'], '5.3': ['T1040', 'T1557'],
    '5.4': ['T1498', 'T1557'], '5.5': ['T1599', 'T1133'], '5.6': ['T1557.002', 'T1040'], '5.7': ['T1557.002'],
    '5.8': ['T1040'], '5.9': ['T1599', 'T1040'], '5.10': ['T1599'], '5.11': ['T1599', 'T1040', 'T1210'],
    '6.1.1': ['T1078', 'T1210'], '6.2.1': ['T1040', 'T1557'], '6.2.2': ['None'], '6.3.1': ['T1557', 'T1040'],
    '6.3.2': ['T1078', 'T1110'], '6.4.1': ['T1602.001'], '6.5.1': ['T1689', 'T1600', 'T1040'], '6.5.2': ['T1600', 'T1689'],
    '6.5.3': ['T1572', 'T1090'], '6.5.4': ['T1078', 'T1021.004'], '6.5.5': ['T1563.001'], '6.5.6': ['T1563.001'],
    '6.5.7': ['None'], '6.5.8': ['T1078', 'T1021.004'], '6.5.9': ['T1572'], '6.5.10': ['T1572', 'T1090'],
    '6.5.11': ['T1572'], '6.5.12': ['T1546.004'],
    '7.1': ['T1542.003', 'T1014'], '7.2': ['T1040', 'T1557'], '7.3': ['T1040', 'T1557'], '7.4': ['T1611'],
    '7.5': ['T1563'], '7.6': ['T1113', 'T1563'], '7.7': ['T1611', 'T1200'], '7.8': ['T1200', 'T1091', 'T1052'],
    '7.9': ['T1200', 'T1091', 'T1052'], '7.10': ['T1123', 'T1611'], '7.11': ['T1611'], '7.12': ['T1200', 'T1091', 'T1052'],
    '7.13': ['T1611'], '7.14': ['T1611'], '7.15': ['T1091', 'T1052'], '7.16': ['T1091', 'T1052'], '7.17': ['T1105', 'T1048'],
    '7.18': ['T1115'], '7.19': ['T1115', 'T1105'], '7.20': ['T1040'], '7.21': ['T1499'], '7.22': ['T1499'],
    '7.23': ['None'], '7.24': ['T1082', 'T1497'], '7.25': ['T1070'], '7.26': ['T1499', 'T1070'], '7.27': ['T1499', 'T1070'],
    '7.28': ['T1499'], '7.29': ['T1611'],
    '8.1': ['T1210', 'T1068', 'T1611'], '8.2': ['T1210', 'T1068', 'T1611'], '8.3': ['T1210', 'T1068'],
    '8.4': ['T1675'], '8.5': ['T1675'], '8.6': ['T1685'], '8.7': ['T1675'], '8.8': ['T1613', 'T1082'],
    '8.9': ['T1518', 'T1082'], '8.10': ['T1675', 'T1105'], '8.11': ['T1007', 'T1046'], '8.12': ['T1675'],
    '8.13': ['T1685', 'T1070'], '8.14': ['T1685', 'T1070'], '8.15': ['T1675', 'T1059'],
}

# Names of the techniques above, for the links in the test descriptions.
ATTACK_NAMES = {
    'T1003': 'OS Credential Dumping',
    'T1005': 'Data from Local System',
    'T1007': 'System Service Discovery',
    'T1014': 'Rootkit',
    'T1021': 'Remote Services',
    'T1021.004': 'SSH',
    'T1040': 'Network Sniffing',
    'T1046': 'Network Service Discovery',
    'T1048': 'Exfiltration Over Alternative Protocol',
    'T1052': 'Exfiltration Over Physical Medium',
    'T1059': 'Command and Scripting Interpreter',
    'T1059.004': 'Unix Shell',
    'T1059.012': 'Hypervisor CLI',
    'T1068': 'Exploitation for Privilege Escalation',
    'T1070': 'Indicator Removal',
    'T1078': 'Valid Accounts',
    'T1078.001': 'Default Accounts',
    'T1078.003': 'Local Accounts',
    'T1082': 'System Information Discovery',
    'T1090': 'Proxy',
    'T1091': 'Replication Through Removable Media',
    'T1098': 'Account Manipulation',
    'T1105': 'Ingress Tool Transfer',
    'T1110': 'Brute Force',
    'T1110.001': 'Password Guessing',
    'T1110.002': 'Password Cracking',
    'T1110.003': 'Password Spraying',
    'T1110.004': 'Credential Stuffing',
    'T1113': 'Screen Capture',
    'T1115': 'Clipboard Data',
    'T1123': 'Audio Capture',
    'T1133': 'External Remote Services',
    'T1190': 'Exploit Public-Facing Application',
    'T1200': 'Hardware Additions',
    'T1210': 'Exploitation of Remote Services',
    'T1495': 'Firmware Corruption',
    'T1497': 'Virtualization/Sandbox Evasion',
    'T1498': 'Network Denial of Service',
    'T1499': 'Endpoint Denial of Service',
    'T1518': 'Software Discovery',
    'T1542': 'Pre-OS Boot',
    'T1542.001': 'System Firmware',
    'T1542.003': 'Bootkit',
    'T1546.004': 'Unix Shell Configuration Modification',
    'T1550': 'Use Alternate Authentication Material',
    'T1552': 'Unsecured Credentials',
    'T1553.006': 'Code Signing Policy Modification',
    'T1554': 'Compromise Host Software Binary',
    'T1557': 'Adversary-in-the-Middle',
    'T1557.002': 'ARP Cache Poisoning',
    'T1563': 'Remote Service Session Hijacking',
    'T1563.001': 'SSH Hijacking',
    'T1572': 'Protocol Tunneling',
    'T1599': 'Network Boundary Bridging',
    'T1600': 'Weaken Encryption',
    'T1602.001': 'SNMP (MIB Dump)',
    'T1611': 'Escape to Host',
    'T1613': 'Container and Resource Discovery',
    'T1675': 'ESXi Administration Command',
    'T1685': 'Disable or Modify Tools',
    'T1685.004': 'Disable or Modify Linux Audit System Log',
    'T1685.006': 'Clear Linux or Mac System Logs',
    'T1686': 'Disable or Modify System Firewall',
    'T1689': 'Downgrade Attack',
}

# Severity of a finding, by risk (the CIS benchmarks do not rate severity; this rating is the pack's own):
#   Critical  directly opens the host to remote compromise or ransomware (unpatched, unsigned code, exposed
#             legacy services, no lockdown)
#   High      weakens authentication, access control, integrity or visibility
#   Medium    hardening that limits impact or attack surface
#   Low       little direct security impact (banners, naming, log sizing, rarely used devices)
#   Info      design reviews with no configuration to check
SEVERITY = {
    '1.1': 'High', '1.2': 'High', '1.3': 'Medium', '1.4': 'Medium', '1.5': 'High', '1.6': 'Low', '1.7': 'Medium',
    '1.8': 'High', '1.9': 'Low', '1.10': 'Low', '1.11': 'Medium', '1.12': 'Medium',
    '2.1': 'Critical', '2.2': 'Critical', '2.3': 'High', '2.4': 'Critical', '2.5': 'Critical', '2.6': 'Medium',
    '2.7': 'Medium', '2.8': 'High', '2.9': 'Low', '2.10': 'Medium', '2.11': 'Medium', '2.12': 'Low',
    '3.1': 'High', '3.2': 'High', '3.3': 'High', '3.4': 'Critical', '3.5': 'Critical', '3.6': 'High', '3.7': 'Medium',
    '3.8': 'Medium', '3.9': 'Medium', '3.10': 'Low', '3.11': 'High', '3.12': 'High', '3.13': 'Medium', '3.14': 'Medium',
    '3.15': 'Low', '3.16': 'Medium', '3.17': 'Medium', '3.18': 'High', '3.19': 'High', '3.20': 'Critical',
    '3.21': 'Medium', '3.22': 'High', '3.23': 'High', '3.24': 'Low', '3.25': 'Low', '3.26': 'High',
    '4.1': 'Medium', '4.2': 'High', '4.3': 'Low', '4.4': 'Medium', '4.5': 'Medium', '4.6': 'Medium', '4.7': 'Medium',
    '4.8': 'Low', '4.9': 'High', '4.10': 'Medium', '4.11': 'Medium',
    '5.1': 'High', '5.2': 'High', '5.3': 'Medium', '5.4': 'Medium', '5.5': 'Medium', '5.6': 'Medium', '5.7': 'Medium',
    '5.8': 'Medium', '5.9': 'Medium', '5.10': 'Medium', '5.11': 'High',
    '6.1.1': 'Critical', '6.2.1': 'Info', '6.2.2': 'Low', '6.3.1': 'Medium', '6.3.2': 'Medium', '6.4.1': 'High',
    '6.5.1': 'Medium', '6.5.2': 'Medium', '6.5.3': 'Medium', '6.5.4': 'High', '6.5.5': 'Medium', '6.5.6': 'Medium',
    '6.5.7': 'Low', '6.5.8': 'High', '6.5.9': 'Medium', '6.5.10': 'Medium', '6.5.11': 'Medium', '6.5.12': 'Medium',
    '7.1': 'Medium', '7.2': 'Medium', '7.3': 'Medium', '7.4': 'Low', '7.5': 'Medium', '7.6': 'Medium', '7.7': 'Medium',
    '7.8': 'Medium', '7.9': 'Medium', '7.10': 'Low', '7.11': 'Low', '7.12': 'Low', '7.13': 'Low', '7.14': 'Low',
    '7.15': 'Low', '7.16': 'Low', '7.17': 'Medium', '7.18': 'Medium', '7.19': 'Medium', '7.20': 'Medium', '7.21': 'Low',
    '7.22': 'Low', '7.23': 'Low', '7.24': 'Medium', '7.25': 'Medium', '7.26': 'Low', '7.27': 'Low', '7.28': 'Low',
    '7.29': 'Low',
    '8.1': 'High', '8.2': 'High', '8.3': 'Low', '8.4': 'Medium', '8.5': 'Low', '8.6': 'Low', '8.7': 'Medium',
    '8.8': 'Low', '8.9': 'Low', '8.10': 'Medium', '8.11': 'Low', '8.12': 'Medium', '8.13': 'Low', '8.14': 'Low',
    '8.15': 'High',
}

# Recommendations that check the same setting, or the same control on another object, must share one
# severity. build_packs.py stops when a group disagrees.
SEVERITY_GROUPS = {
    'CIM disabled / CIM access (same esxcli system wbem value)': ['3.5', '6.1.1'],
    'SNMP disabled / SNMP access (same esxcli system snmp value)': ['3.6', '6.4.1'],
    'Login banners (DCUI, SSH)': ['3.24', '3.25', '6.5.7'],
    'BMC network interface to the host': ['1.12', '5.5'],
    'Remote log forwarding (system logs, audit records)': ['4.2', '4.9'],
    'Persistent local log location (system logs, audit records)': ['4.1', '4.7'],
    'Remote log TLS (certificate check, strict x509)': ['4.10', '4.11'],
    'Idle session timeouts (DCUI, shell, SSH, API, Host Client)': ['3.7', '3.8', '6.5.5', '6.5.6', '3.16', '3.17'],
    'Warning suppression (hyperthreading, shell)': ['2.9', '3.10'],
    'ESXi support and patches': ['2.1', '2.2'],
    'Signed code (acceptance level, signed VIBs)': ['2.4', '2.5'],
    'Time synchronization (sources, service)': ['2.6', '2.7'],
    'Account shell access (dcui, vpxuser)': ['3.22', '3.23'],
    'Lockdown access lists (DCUI.Access, exception users)': ['3.18', '3.19'],
    'Standard vSwitch security policies': ['5.6', '5.7', '5.8'],
    'Port group VLANs (native, VGT)': ['5.9', '5.10'],
    'iSCSI CHAP': ['6.3.1', '6.3.2'],
    'SSH crypto (ciphers, FIPS module)': ['6.5.1', '6.5.2'],
    'SSH trust-based authentication (host-based, rhosts)': ['6.5.4', '6.5.8'],
    'SSH forwarding and tunnels': ['6.5.3', '6.5.9', '6.5.10', '6.5.11'],
    'Host CPU security features (SEV-ES, SGX)': ['1.9', '1.10'],
    'Encrypted vMotion and Fault Tolerance': ['7.2', '7.3'],
    'VM device modification and connection': ['7.8', '7.9'],
    'Unnecessary VM devices': ['7.10', '7.11', '7.12', '7.13', '7.14', '7.15', '7.16'],
    'VM console clipboard and drag and drop': ['7.17', '7.18', '7.19'],
    'VM log retention and size': ['7.26', '7.27'],
    'VMware Tools support and updates': ['8.1', '8.2'],
    'VMware Tools feature add and remove': ['8.5', '8.6'],
    'VMware Tools remote change channels (GlobalConf, Guest Store, MSI transforms)': ['8.7', '8.10', '8.12'],
    'VMware Tools information gathering (ContainerInfo, AppInfo, Service Discovery)': ['8.8', '8.9', '8.11'],
    'VMware Tools logging': ['8.13', '8.14'],
}

# Tests that need more than the read-only role (System.Anonymous, System.View, System.Read), measured on ESXi
# 8.0.3 with tools/test/Measure-RequiredPrivilege.ps1. They carry the tag Extended and a Permission entry; with a
# read-only account they ask for a manual review that names the privilege. Value: the privilege or role they need.
EXTENDED = {
    '2.4': 'Global.Settings', '3.19': 'Global.Settings', '3.25': 'Global.Settings',
    '6.5.1': 'Global.Settings', '6.5.3': 'Global.Settings', '6.5.4': 'Global.Settings',
    '6.5.5': 'Global.Settings', '6.5.6': 'Global.Settings', '6.5.7': 'Global.Settings', '6.5.8': 'Global.Settings',
    '6.5.9': 'Global.Settings', '6.5.10': 'Global.Settings', '6.5.11': 'Global.Settings', '6.5.12': 'Global.Settings',
    '3.22': 'Administrator', '3.23': 'Administrator',
}

# Section titles of the benchmark (the same in ESXi 8.0 v1.4.0 and 9.0 v1.0.0), for the framework file.
SECTIONS = {
    '1': 'Hardware', '2': 'Base', '3': 'Management', '4': 'Logging', '5': 'Network', '6': 'Features',
    '6.1': 'CIM', '6.2': 'Core Storage', '6.3': 'iSCSI', '6.4': 'SNMP', '6.5': 'SSH',
    '7': 'Virtual Machine', '8': 'VMware Tools',
}
