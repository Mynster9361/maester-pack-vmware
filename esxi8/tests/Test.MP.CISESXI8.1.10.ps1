function Test-CisEsxi8R1x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 1.10: Host hardware must enable Intel SGX, if available.

    .DESCRIPTION
    SGX is a firmware setting that the vSphere API does not report. This test passes hosts that do not have Intel processors and asks for a review of Intel hosts.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.1.10',
        Title        = 'Host hardware must enable Intel SGX, if available',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1003', 'T1005'),
        Control      = ('cis-vmware-esxi-8:1.10'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue { param($h) $h.ProcessorType } -Evaluate {
        param($v)
        if ($v -notmatch 'Intel') { return @{ Status = 'Pass'; Note = 'Not an Intel host.' } }
        @{ Status = 'Review'; Note = 'Check in the server firmware that SGX is enabled, if the processor supports it.' }
    } -Expected 'Intel SGX is enabled in the firmware of Intel hosts that support it.' -ValueHeader 'CPU'
}
