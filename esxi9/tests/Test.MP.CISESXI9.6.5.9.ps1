function Test-CisEsxi9R6x5x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.9: Host SSH daemon, if enabled, must disable stream local forwarding.

    .DESCRIPTION
    This test reads allowstreamlocalforwarding from esxcli system ssh server config list on every ESXi host in scope and passes when AllowStreamLocalForwarding is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.9',
        Title        = 'Host SSH daemon, if enabled, must disable stream local forwarding',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1572'),
        Control      = ('cis-vmware-esxi-9:6.5.9'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9SshConfig -Key 'allowstreamlocalforwarding' -Operator eq -ExpectedValue 'no' -Expected 'AllowStreamLocalForwarding is no'
}
