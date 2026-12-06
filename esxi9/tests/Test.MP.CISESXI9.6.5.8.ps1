function Test-CisEsxi9R6x5x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.8: Host SSH daemon, if enabled, must ignore .rhosts files.

    .DESCRIPTION
    This test reads ignorerhosts from esxcli system ssh server config list on every ESXi host in scope and passes when IgnoreRhosts is yes. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.8',
        Title        = 'Host SSH daemon, if enabled, must ignore .rhosts files',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1078', 'T1021.004'),
        Control      = ('cis-vmware-esxi-9:6.5.8'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9SshConfig -Key 'ignorerhosts' -Operator eq -ExpectedValue 'yes' -Expected 'IgnoreRhosts is yes'
}
