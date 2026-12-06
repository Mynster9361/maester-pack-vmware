function Test-CisEsxi9R6x5x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.10: Host SSH daemon, if enabled, must disable TCP forwarding.

    .DESCRIPTION
    This test reads allowtcpforwarding from esxcli system ssh server config list on every ESXi host in scope and passes when AllowTcpForwarding is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.10',
        Title        = 'Host SSH daemon, if enabled, must disable TCP forwarding',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1572', 'T1090'),
        Control      = ('cis-vmware-esxi-9:6.5.10'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9SshConfig -Key 'allowtcpforwarding' -Operator eq -ExpectedValue 'no' -Expected 'AllowTcpForwarding is no'
}
