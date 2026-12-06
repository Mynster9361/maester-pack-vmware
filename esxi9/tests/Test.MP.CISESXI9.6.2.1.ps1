function Test-CisEsxi9R6x2x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.2.1: Host must isolate storage communications.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.2.1',
        Title        = 'Host must isolate storage communications',
        Severity     = 'Info',
        Product      = 'vmware-esxi',
        Feature      = 'storage',
        Area         = 'storage',
        ResourceType = 'Host',
        Mitre        = ('T1040', 'T1557'),
        Control      = ('cis-vmware-esxi-9:6.2.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product.'
}
