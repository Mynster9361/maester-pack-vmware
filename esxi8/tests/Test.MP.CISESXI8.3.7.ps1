function Test-CisEsxi8R3x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.7: Host must automatically terminate idle DCUI sessions.

    .DESCRIPTION
    This test reads UserVars.DcuiTimeOut on every ESXi host in scope and passes when it is between 1 and 600 seconds. 0 turns the timeout off and fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.7',
        Title        = 'Host must automatically terminate idle DCUI sessions',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'session-management',
        ResourceType = 'Host',
        Mitre        = ('T1078'),
        Control      = ('cis-vmware-esxi-8:3.7'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest accepted DCUI idle timeout in seconds.
        [int] $MaximumSeconds = 600
    )

    Test-CisEsxi8HostAdvancedSetting -Name 'UserVars.DcuiTimeOut' -Operator range -ExpectedValue @(1, $MaximumSeconds) -Expected "is between 1 and $MaximumSeconds seconds (0 turns the timeout off)"
}
