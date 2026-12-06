function Test-CisEsxi9R3x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.4: Host must deactivate SLP.

    .DESCRIPTION
    This test reads the SLP service (slpd) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.4',
        Title        = 'Host must deactivate SLP',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1210', 'T1190'),
        Control      = ('cis-vmware-esxi-9:3.4'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostService -Key 'slpd' -Label 'SLP'
}
