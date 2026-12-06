function Test-CisEsxi9R3x24 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.24: Host must display a login banner for the DCUI and Host Client.

    .DESCRIPTION
    This test reads Annotations.WelcomeMessage on every ESXi host in scope and passes when a banner is set. Check that the text is your approved banner.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.24',
        Title        = 'Host must display a login banner for the DCUI and Host Client',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-9:3.24'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Annotations.WelcomeMessage' -Operator notempty -ExpectedValue $null -Expected 'is set to the approved login banner'
}
