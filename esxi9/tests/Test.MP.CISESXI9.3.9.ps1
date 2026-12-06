function Test-CisEsxi9R3x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.9: Host must automatically deactivate shell services.

    .DESCRIPTION
    This test reads UserVars.ESXiShellTimeOut on every ESXi host in scope and passes when it is between 1 and 3600 seconds. 0 turns the timeout off and fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.9',
        Title        = 'Host must automatically deactivate shell services',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'session-management',
        ResourceType = 'Host',
        Mitre        = ('T1021.004', 'T1059.012'),
        Control      = ('cis-vmware-esxi-9:3.9'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest accepted time in seconds that the ESXi Shell and SSH stay enabled.
        [int] $MaximumSeconds = 3600
    )

    Test-CisEsxi9HostAdvancedSetting -Name 'UserVars.ESXiShellTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)"
}
