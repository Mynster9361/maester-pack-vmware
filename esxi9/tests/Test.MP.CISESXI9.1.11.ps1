function Test-CisEsxi9R1x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.11: Host hardware must secure unused external hardware ports.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. External ports (USB, SD card, serial, ...) are enabled or disabled in the server firmware, which vCenter Server cannot read.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.11',
        Title        = 'Host hardware must secure unused external hardware ports',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1200', 'T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-9:1.11'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'External ports (USB, SD card, serial, ...) are enabled or disabled in the server firmware, which vCenter Server cannot read.'
}
