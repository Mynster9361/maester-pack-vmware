function Test-CisEsxi9R5x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.7: Host should reject MAC address changes on standard virtual switches and port groups.

    .DESCRIPTION
    This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts MAC address changes. Distributed switches are not checked.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.7',
        Title        = 'Host should reject MAC address changes on standard virtual switches and port groups',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1557.002'),
        Control      = ('cis-vmware-esxi-9:5.7'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VSwitchSecurity -Policy 'MacChanges' -Label 'MAC address changes'
}
