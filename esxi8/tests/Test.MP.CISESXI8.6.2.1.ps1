function Test-CisEsxi8R6x2x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.2.1: Host must isolate storage communications.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.2.1',
        Title        = 'Host must isolate storage communications',
        Severity     = 'Info',
        Product      = 'vmware-esxi',
        Feature      = 'storage',
        Area         = 'storage',
        ResourceType = 'Host',
        Mitre        = ('T1040', 'T1557'),
        Control      = ('cis-vmware-esxi-8:6.2.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi8ManualReview -Reason 'Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product.'
}
