function Test-CisEsxi8R3x12 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.12: Host must lock an account after a specified number of failed login attempts.

    .DESCRIPTION
    This test reads Security.AccountLockFailures on every ESXi host in scope and passes when it is between 1 and 5. 0 turns account lockout off and fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.12',
        Title        = 'Host must lock an account after a specified number of failed login attempts',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1110.001', 'T1110.003'),
        Control      = ('cis-vmware-esxi-8:3.12'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The highest accepted number of failed logins before an account is locked.
        [int] $MaximumFailures = 5
    )

    Test-CisEsxi8HostAdvancedSetting -Name 'Security.AccountLockFailures' -Operator range -ExpectedValue @(1, $MaximumFailures) -Expected "is between 1 and $MaximumFailures (0 turns account lockout off)"
}
