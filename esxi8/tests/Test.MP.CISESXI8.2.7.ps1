function Test-CisEsxi8R2x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 2.7: Host must have time synchronization services enabled and running.

    .DESCRIPTION
    This test reads the NTP daemon service (ntpd) on every ESXi host in scope and passes when it is running and its startup policy is *Start and stop with host*.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.2.7',
        Title        = 'Host must have time synchronization services enabled and running',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'time-sync',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:2.7'),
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
        $s = Get-CisEsxi8HostService -VMHost $h -Key 'ntpd'
        if ($s) { "Running: $($s.Running); Policy: $($s.Policy)" } else { $null }
    } -Evaluate {
        param($v)
        if ("$v" -eq 'Running: True; Policy: on') { 'Pass' } else { 'Fail' }
    } -Expected 'The NTP daemon (`ntpd`) is running and starts and stops with the host (policy `on`).' -ValueHeader 'NTP daemon'
}
