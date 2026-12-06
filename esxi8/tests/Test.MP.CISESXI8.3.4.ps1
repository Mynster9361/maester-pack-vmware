function Test-CisEsxi8R3x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.4: Host must deactivate SLP.

    .DESCRIPTION
    This test reads the SLP service (slpd) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.4',
        Title        = 'Host must deactivate SLP',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1210', 'T1190'),
        Control      = ('cis-vmware-esxi-8:3.4'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostService -Key 'slpd' -Label 'SLP'
}
