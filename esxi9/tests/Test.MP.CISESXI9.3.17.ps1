function Test-CisEsxi9R3x17 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.17: Host must automatically terminate idle host client sessions.

    .DESCRIPTION
    This test reads UserVars.HostClientSessionTimeout on every ESXi host in scope and passes when it is between 1 and the approved value (default 900 seconds, set MaximumSeconds in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.17',
        Title        = 'Host must automatically terminate idle host client sessions',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'session-management',
        ResourceType = 'Host',
        Mitre        = ('T1550', 'T1078'),
        Control      = ('cis-vmware-esxi-9:3.17'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest approved Host Client idle timeout in seconds.
        [int] $MaximumSeconds = 900
    )

    Test-CisEsxi9HostAdvancedSetting -Name 'UserVars.HostClientSessionTimeout' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)"
}
