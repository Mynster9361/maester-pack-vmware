function Test-CisEsxi9R6x4x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.4.1: Host SNMP services, if enabled, must limit access.

    .DESCRIPTION
    This test reads esxcli system snmp get on every ESXi host in scope. It passes a host where SNMP is disabled and asks for a review of the SNMP configuration where it is enabled.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.4.1',
        Title        = 'Host SNMP services, if enabled, must limit access',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'snmp',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1602.001'),
        Control      = ('cis-vmware-esxi-9:6.4.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9EsxCliValue -VMHost $h -Command 'system.snmp.get' -Property 'enable' } -Evaluate {
        param($v)
        if ("$v" -match '^(?i)false$') { @{ Status = 'Pass'; Note = 'SNMP is disabled.' } }
        else { @{ Status = 'Review'; Note = 'SNMP is enabled: check communities, targets, SNMPv3 users and the snmp firewall ruleset with esxcli system snmp get.' } }
    } -Expected 'SNMP is disabled, or limited to approved targets with SNMPv3 where possible.' -ValueHeader 'SNMP enabled'
}
