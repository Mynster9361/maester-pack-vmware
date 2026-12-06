function Test-CisEsxi8R3x24 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.24: Host must display a login banner for the DCUI and Host Client.

    .DESCRIPTION
    This test reads Annotations.WelcomeMessage on every ESXi host in scope and passes when a banner is set. Check that the text is your approved banner.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.24',
        Title        = 'Host must display a login banner for the DCUI and Host Client',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:3.24'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Annotations.WelcomeMessage' -Operator notempty -ExpectedValue $null -Expected 'is set to the approved login banner'
}
