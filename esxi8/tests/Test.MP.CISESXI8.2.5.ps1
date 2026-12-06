function Test-CisEsxi8R2x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 2.5: Host must only run binaries delivered via signed VIB.

    .DESCRIPTION
    This test reads esxcli system settings kernel list -o execInstalledOnly on every ESXi host in scope and passes when both the configured and the runtime value are TRUE.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.2.5',
        Title        = 'Host must only run binaries delivered via signed VIB',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1554', 'T1059.004', 'T1014'),
        Control      = ('cis-vmware-esxi-8:2.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue {
        param($h)
        $o = @(Invoke-CisEsxi8EsxCli -VMHost $h -Command 'system.settings.kernel.list' -Arguments @{ option = 'execInstalledOnly' }) | Select-Object -First 1
        [ordered]@{ Configured = $o.Configured; Runtime = $o.Runtime }
    } -Evaluate {
        param($v)
        if ("$($v.Configured)" -match '^(?i)true$' -and "$($v.Runtime)" -match '^(?i)true$') { 'Pass' } else { 'Fail' }
    } -Expected 'The kernel option execInstalledOnly is TRUE, both configured and at runtime.' -ValueHeader 'execInstalledOnly'
}
