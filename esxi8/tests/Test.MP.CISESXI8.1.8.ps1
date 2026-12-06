function Test-CisEsxi8R1x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 1.8: Host integrated hardware management controller must secure authentication.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.1.8',
        Title        = 'Host integrated hardware management controller must secure authentication',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1078.001', 'T1110'),
        Control      = ('cis-vmware-esxi-8:1.8'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi8ManualReview -Reason 'Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read.'
}
