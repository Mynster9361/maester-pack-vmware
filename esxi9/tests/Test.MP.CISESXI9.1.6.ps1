function Test-CisEsxi9R1x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.6: Host integrated hardware management controller must enable time synchronization.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Time synchronization of the integrated management controller is configured in the controller, which vCenter Server cannot read. Host time synchronization is checked by recommendations 2.6 and 2.7.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.6',
        Title        = 'Host integrated hardware management controller must enable time synchronization',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-9:1.6'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'Time synchronization of the integrated management controller is configured in the controller, which vCenter Server cannot read. Host time synchronization is checked by recommendations 2.6 and 2.7.'
}
