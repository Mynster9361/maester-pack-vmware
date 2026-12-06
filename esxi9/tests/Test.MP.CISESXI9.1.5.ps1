function Test-CisEsxi9R1x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.5: Host integrated hardware management controller must be secure.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The configuration of the integrated management controller (iDRAC, iLO, XClarity, CIMC, ...) is not visible to vCenter Server. Review it in the controller or with the vendor's management tools.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.5',
        Title        = 'Host integrated hardware management controller must be secure',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1078.001', 'T1133', 'T1495'),
        Control      = ('cis-vmware-esxi-9:1.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'The configuration of the integrated management controller (iDRAC, iLO, XClarity, CIMC, ...) is not visible to vCenter Server. Review it in the controller or with the vendor''s management tools.'
}
