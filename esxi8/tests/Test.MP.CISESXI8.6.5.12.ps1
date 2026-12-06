function Test-CisEsxi8R6x5x12 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.5.12: Host SSH daemon, if enabled, must not permit user environment settings.

    .DESCRIPTION
    This test reads permituserenvironment from esxcli system ssh server config list on every ESXi host in scope and passes when PermitUserEnvironment is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.5.12',
        Title        = 'Host SSH daemon, if enabled, must not permit user environment settings',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1546.004'),
        Control      = ('cis-vmware-esxi-8:6.5.12'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8SshConfig -Key 'permituserenvironment' -Operator eq -ExpectedValue 'no' -Expected 'PermitUserEnvironment is no'
}
