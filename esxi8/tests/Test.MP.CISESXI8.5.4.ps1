function Test-CisEsxi8R5x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.4: Host must filter Bridge Protocol Data Unit (BPDU) packets.

    .DESCRIPTION
    This test reads the advanced setting Net.BlockGuestBPDU on every ESXi host in scope and passes when it is 1.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.4',
        Title        = 'Host must filter Bridge Protocol Data Unit (BPDU) packets',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1498', 'T1557'),
        Control      = ('cis-vmware-esxi-8:5.4'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Net.BlockGuestBPDU' -Operator eq -ExpectedValue 1 -Expected 'is 1'
}
