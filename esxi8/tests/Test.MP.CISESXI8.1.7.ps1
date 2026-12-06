function Test-CisEsxi8R1x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 1.7: Host integrated hardware management controller must enable remote logging of events.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Remote logging of the integrated management controller is configured in the controller, which vCenter Server cannot read.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.1.7',
        Title        = 'Host integrated hardware management controller must enable remote logging of events',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1070'),
        Control      = ('cis-vmware-esxi-8:1.7'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi8ManualReview -Reason 'Remote logging of the integrated management controller is configured in the controller, which vCenter Server cannot read.'
}
