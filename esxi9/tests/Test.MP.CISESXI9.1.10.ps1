function Test-CisEsxi9R1x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.10: Host hardware must enable Intel SGX, if available.

    .DESCRIPTION
    SGX is a firmware setting that the vSphere API does not report. This test passes hosts that do not have Intel processors and asks for a review of Intel hosts.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.10',
        Title        = 'Host hardware must enable Intel SGX, if available',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1003', 'T1005'),
        Control      = ('cis-vmware-esxi-9:1.10'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue { param($h) $h.ProcessorType } -Evaluate {
        param($v)
        if ($v -notmatch 'Intel') { return @{ Status = 'Pass'; Note = 'Not an Intel host.' } }
        @{ Status = 'Review'; Note = 'Check in the server firmware that SGX is enabled, if the processor supports it.' }
    } -Expected 'Intel SGX is enabled in the firmware of Intel hosts that support it.' -ValueHeader 'CPU'
}
