function Test-CisEsxi9R6x1x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.1.1: Host CIM services, if enabled, must limit access.

    .DESCRIPTION
    This test reads esxcli system wbem get on every ESXi host in scope. It passes a host where CIM (WBEM) is disabled and asks for a review of the accounts that can use it where it is enabled.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.1.1',
        Title        = 'Host CIM services, if enabled, must limit access',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'cim',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1078', 'T1210'),
        Control      = ('cis-vmware-esxi-9:6.1.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9EsxCliValue -VMHost $h -Command 'system.wbem.get' -Property 'Enabled' } -Evaluate {
        param($v)
        if ("$v" -match '^(?i)false$') { @{ Status = 'Pass'; Note = 'CIM is disabled.' } }
        else { @{ Status = 'Review'; Note = 'CIM is enabled: check that only a dedicated, least-privileged account (Host.Config.SystemManagement, Host.CIM.CIMInteraction) uses it.' } }
    } -Expected 'CIM is disabled, or only a dedicated least-privileged account can use it.' -ValueHeader 'WBEM enabled'
}
