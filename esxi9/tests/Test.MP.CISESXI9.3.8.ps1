function Test-CisEsxi9R3x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.8: Host must automatically terminate idle shells.

    .DESCRIPTION
    This test reads UserVars.ESXiShellInteractiveTimeOut on every ESXi host in scope and passes when it is between 1 and 300 seconds. 0 turns the timeout off and fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.8',
        Title        = 'Host must automatically terminate idle shells',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'session-management',
        ResourceType = 'Host',
        Mitre        = ('T1563', 'T1059.012'),
        Control      = ('cis-vmware-esxi-9:3.8'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest accepted idle shell timeout in seconds.
        [int] $MaximumSeconds = 300
    )

    Test-CisEsxi9HostAdvancedSetting -Name 'UserVars.ESXiShellInteractiveTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)"
}
