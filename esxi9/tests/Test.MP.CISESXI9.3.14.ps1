function Test-CisEsxi9R3x14 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.14: Host must configure the password history setting to restrict the reuse of passwords.

    .DESCRIPTION
    This test reads Security.PasswordHistory on every ESXi host in scope and passes when it is 5 or more.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.14',
        Title        = 'Host must configure the password history setting to restrict the reuse of passwords',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1110.004', 'T1078'),
        Control      = ('cis-vmware-esxi-9:3.14'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The lowest accepted number of remembered passwords.
        [int] $MinimumHistory = 5
    )

    Test-CisEsxi9HostAdvancedSetting -Name 'Security.PasswordHistory' -Operator ge -ExpectedValue $MinimumHistory -Expected "is $MinimumHistory or more"
}
