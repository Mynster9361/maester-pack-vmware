function Test-CisEsxi9R6x5x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.3: Host SSH daemon, if enabled, must not allow use of gateway ports.

    .DESCRIPTION
    This test reads gatewayports from esxcli system ssh server config list on every ESXi host in scope and passes when GatewayPorts is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.3',
        Title        = 'Host SSH daemon, if enabled, must not allow use of gateway ports',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1572', 'T1090'),
        Control      = ('cis-vmware-esxi-9:6.5.3'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9SshConfig -Key 'gatewayports' -Operator eq -ExpectedValue 'no' -Expected 'GatewayPorts is no'
}
