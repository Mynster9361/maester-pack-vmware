function Test-CisEsxi9R6x5x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.5: Host SSH daemon, if enabled, must set a timeout count on idle sessions.

    .DESCRIPTION
    This test reads clientalivecountmax from esxcli system ssh server config list on every ESXi host in scope and passes when it is between 1 and the approved value (default 3, set MaximumCount in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.5',
        Title        = 'Host SSH daemon, if enabled, must set a timeout count on idle sessions',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1563.001'),
        Control      = ('cis-vmware-esxi-9:6.5.5'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The highest approved ClientAliveCountMax.
        [int] $MaximumCount = 3
    )

    Test-CisEsxi9SshConfig -Key 'clientalivecountmax' -Operator range -ExpectedValue @(1, $MaximumCount) -Expected "ClientAliveCountMax is between 1 and $MaximumCount"
}
