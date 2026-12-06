function Test-CisEsxi8R6x5x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.5.11: Host SSH daemon, if enabled, must not permit tunnels.

    .DESCRIPTION
    This test reads permittunnel from esxcli system ssh server config list on every ESXi host in scope and passes when PermitTunnel is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.5.11',
        Title        = 'Host SSH daemon, if enabled, must not permit tunnels',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1572'),
        Control      = ('cis-vmware-esxi-8:6.5.11'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8SshConfig -Key 'permittunnel' -Operator eq -ExpectedValue 'no' -Expected 'PermitTunnel is no'
}
