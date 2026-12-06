function Test-CisEsxi9R6x5x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.4: Host SSH daemon, if enabled, must not allow host-based authentication.

    .DESCRIPTION
    This test reads hostbasedauthentication from esxcli system ssh server config list on every ESXi host in scope and passes when HostbasedAuthentication is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.4',
        Title        = 'Host SSH daemon, if enabled, must not allow host-based authentication',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1078', 'T1021.004'),
        Control      = ('cis-vmware-esxi-9:6.5.4'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9SshConfig -Key 'hostbasedauthentication' -Operator eq -ExpectedValue 'no' -Expected 'HostbasedAuthentication is no'
}
