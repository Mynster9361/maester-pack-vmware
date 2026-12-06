function Test-CisEsxi9R1x12 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.12: Host integrated hardware management controller must deactivate internal networking.

    .DESCRIPTION
    This test reads the advanced setting Net.BMCNetworkEnable on every ESXi host in scope and passes when it is 0.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.12',
        Title        = 'Host integrated hardware management controller must deactivate internal networking',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1599', 'T1133'),
        Control      = ('cis-vmware-esxi-9:1.12'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Net.BMCNetworkEnable' -Operator eq -ExpectedValue 0 -Expected 'is 0'
}
