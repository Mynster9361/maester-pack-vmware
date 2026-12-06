function Test-CisEsxi9R3x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.5: Host must deactivate CIM.

    .DESCRIPTION
    This test reads esxcli system wbem get on every ESXi host in scope and passes when CIM (WBEM) is disabled. The state of the CIM service alone is not enough: WBEM can be enabled while the service shows as stopped.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.5',
        Title        = 'Host must deactivate CIM',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1210', 'T1046'),
        Control      = ('cis-vmware-esxi-9:3.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'system.wbem.get' -Property 'Enabled' -Operator eq -ExpectedValue $false -Expected 'CIM (WBEM) is disabled (`esxcli system wbem get` reports Enabled: false).'
}
