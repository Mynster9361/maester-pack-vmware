function Test-CisEsxi8R3x13 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.13: Host must unlock accounts after a specified timeout period.

    .DESCRIPTION
    This test reads Security.AccountUnlockTime on every ESXi host in scope and passes when it is 900 seconds or more.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.13',
        Title        = 'Host must unlock accounts after a specified timeout period',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1110.001'),
        Control      = ('cis-vmware-esxi-8:3.13'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The shortest accepted account lockout duration in seconds.
        [int] $MinimumSeconds = 900
    )

    Test-CisEsxi8HostAdvancedSetting -Name 'Security.AccountUnlockTime' -Operator ge -ExpectedValue $MinimumSeconds -Expected "is $MinimumSeconds seconds or more"
}
