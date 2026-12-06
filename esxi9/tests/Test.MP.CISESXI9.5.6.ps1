function Test-CisEsxi9R5x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.6: Host should reject forged transmits on standard virtual switches and port groups.

    .DESCRIPTION
    This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts forged transmits. Distributed switches are not checked.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.6',
        Title        = 'Host should reject forged transmits on standard virtual switches and port groups',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1557.002', 'T1040'),
        Control      = ('cis-vmware-esxi-9:5.6'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VSwitchSecurity -Policy 'ForgedTransmits' -Label 'Forged transmits'
}
