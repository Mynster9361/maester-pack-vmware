function Test-CisEsxi9R6x5x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.5.6: Host SSH daemon, if enabled, must set a timeout interval on idle sessions.

    .DESCRIPTION
    This test reads clientaliveinterval from esxcli system ssh server config list on every ESXi host in scope and passes when it is between 1 and the approved value (default 200 seconds, set MaximumSeconds in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.5.6',
        Title        = 'Host SSH daemon, if enabled, must set a timeout interval on idle sessions',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1563.001'),
        Control      = ('cis-vmware-esxi-9:6.5.6'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The highest approved ClientAliveInterval in seconds.
        [int] $MaximumSeconds = 200
    )

    Test-CisEsxi9SshConfig -Key 'clientaliveinterval' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "ClientAliveInterval is between 1 and $MaximumSeconds seconds"
}
