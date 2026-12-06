function Test-CisEsxi9R3x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.2: Host must deactivate the ESXi shell.

    .DESCRIPTION
    This test reads the ESXi Shell service (TSM) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.2',
        Title        = 'Host must deactivate the ESXi shell',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1059.012', 'T1059.004'),
        Control      = ('cis-vmware-esxi-9:3.2'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostService -Key 'TSM' -Label 'ESXi Shell'
}
