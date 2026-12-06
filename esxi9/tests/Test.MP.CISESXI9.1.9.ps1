function Test-CisEsxi9R1x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.9: Host hardware must enable AMD SEV-ES, if available.

    .DESCRIPTION
    SEV-ES is a firmware setting that the vSphere API does not report. This test passes hosts that do not have AMD processors and asks for a review of AMD hosts.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.9',
        Title        = 'Host hardware must enable AMD SEV-ES, if available',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1003', 'T1005'),
        Control      = ('cis-vmware-esxi-9:1.9'),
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
        if ($v -notmatch 'AMD') { return @{ Status = 'Pass'; Note = 'Not an AMD host.' } }
        @{ Status = 'Review'; Note = 'Check in the server firmware that SEV-ES is enabled.' }
    } -Expected 'AMD SEV-ES is enabled in the firmware of AMD EPYC hosts.' -ValueHeader 'CPU'
}
