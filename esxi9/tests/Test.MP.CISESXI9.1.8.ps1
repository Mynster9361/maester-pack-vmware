function Test-CisEsxi9R1x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.8: Host integrated hardware management controller must secure authentication.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.8',
        Title        = 'Host integrated hardware management controller must secure authentication',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1078.001', 'T1110'),
        Control      = ('cis-vmware-esxi-9:1.8'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read.'
}
