function Test-CisEsxi8R5x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.9: Host must restrict access to a default or native VLAN on standard virtual switches.

    .DESCRIPTION
    This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses the native VLAN (default 1; set NativeVlanId in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.9',
        Title        = 'Host must restrict access to a default or native VLAN on standard virtual switches',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1599', 'T1040'),
        Control      = ('cis-vmware-esxi-8:5.9'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The default or native VLAN ID of your physical switches.
        [int] $NativeVlanId = 1
    )

    Test-CisEsxi8PortGroupVlan -DisallowedVlanId $NativeVlanId -Label "the native VLAN ($NativeVlanId)"
}
