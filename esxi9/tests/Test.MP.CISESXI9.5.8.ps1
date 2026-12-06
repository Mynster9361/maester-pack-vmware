function Test-CisEsxi9R5x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.8: Host should reject promiscuous mode requests on standard virtual switches and port groups.

    .DESCRIPTION
    This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts promiscuous mode. Distributed switches are not checked.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.8',
        Title        = 'Host should reject promiscuous mode requests on standard virtual switches and port groups',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1040'),
        Control      = ('cis-vmware-esxi-9:5.8'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VSwitchSecurity -Policy 'AllowPromiscuous' -Label 'Promiscuous mode'
}
