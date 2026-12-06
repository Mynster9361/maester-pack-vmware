function Test-CisEsxi8R5x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.10: Host must restrict the use of Virtual Guest Tagging (VGT) on standard virtual switches.

    .DESCRIPTION
    This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses VLAN 4095 (Virtual Guest Tagging). Exclude a host that needs VGT with the CISESXI8.HostFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.10',
        Title        = 'Host must restrict the use of Virtual Guest Tagging (VGT) on standard virtual switches',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1599'),
        Control      = ('cis-vmware-esxi-8:5.10'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8PortGroupVlan -DisallowedVlanId 4095 -Label 'Virtual Guest Tagging (VLAN 4095)'
}
