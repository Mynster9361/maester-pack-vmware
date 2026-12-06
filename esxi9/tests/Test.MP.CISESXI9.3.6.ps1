function Test-CisEsxi9R3x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.6: Host should deactivate SNMP.

    .DESCRIPTION
    This test reads esxcli system snmp get on every ESXi host in scope and passes when SNMP is disabled. If SNMP is required, document the exception; recommendation 6.4.1 covers its hardening.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.6',
        Title        = 'Host should deactivate SNMP',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1602.001', 'T1046'),
        Control      = ('cis-vmware-esxi-9:3.6'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'system.snmp.get' -Property 'enable' -Operator eq -ExpectedValue $false -Expected 'SNMP is disabled (`esxcli system snmp get` reports Enable: false), unless it is required.'
}
