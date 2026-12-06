function Test-CisEsxi8R3x15 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.15: Host must be configured with an appropriate maximum password age.

    .DESCRIPTION
    This test reads Security.PasswordMaxDays on every ESXi host in scope and passes when it is at most the MaximumDays parameter (default 99999, as CIS allows when policy does not require rotation). Set MaximumDays in TestSettings to your password policy.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.15',
        Title        = 'Host must be configured with an appropriate maximum password age',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1110.004', 'T1078'),
        Control      = ('cis-vmware-esxi-8:3.15'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest password age your policy allows. 99999 (the default) means no periodic rotation is required.
        [int] $MaximumDays = 99999
    )

    Test-CisEsxi8HostAdvancedSetting -Name 'Security.PasswordMaxDays' -Operator range -ExpectedValue @(1, $MaximumDays) -Expected "is between 1 and $MaximumDays days"
}
