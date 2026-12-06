function Test-CisEsxi9R2x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.11: Host must use sufficient entropy for cryptographic operations.

    .DESCRIPTION
    This test reads esxcli system settings kernel list -o disableHwrng on every ESXi host in scope and passes when the option is absent or FALSE.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.11',
        Title        = 'Host must use sufficient entropy for cryptographic operations',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'cryptography',
        ResourceType = 'Host',
        Mitre        = ('T1600'),
        Control      = ('cis-vmware-esxi-9:2.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue {
        param($h)
        $o = @(Invoke-CisEsxi9EsxCli -VMHost $h -Command 'system.settings.kernel.list' -Arguments @{ option = 'disableHwrng' }) | Select-Object -First 1
        if ($o) { [ordered]@{ Configured = $o.Configured; Runtime = $o.Runtime } } else { 'Not set' }
    } -Evaluate {
        param($v)
        if ("$v" -eq 'Not set') { return 'Pass' }
        if ("$($v.Configured)" -match '^(?i)true$' -or "$($v.Runtime)" -match '^(?i)true$') { 'Fail' } else { 'Pass' }
    } -Expected 'The kernel option disableHwrng is absent or FALSE.' -ValueHeader 'disableHwrng'
}
