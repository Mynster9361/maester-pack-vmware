function Test-CisEsxi9R5x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.3: Host must restrict use of the dvFilter network API.

    .DESCRIPTION
    This test reads Net.DVFilterBindIpAddress on every ESXi host in scope. It passes when the setting is empty and asks for a review when it is set, because an approved dvFilter appliance needs it.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.3',
        Title        = 'Host must restrict use of the dvFilter network API',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1040', 'T1557'),
        Control      = ('cis-vmware-esxi-9:5.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Net.DVFilterBindIpAddress' } -Evaluate {
        param($v)
        if (-not "$v".Trim()) { 'Pass' } else { @{ Status = 'Review'; Note = 'Set: check that this is the address of an approved security appliance.' } }
    } -Expected '`Net.DVFilterBindIpAddress` is empty, unless a dvFilter security appliance is used.' -ValueHeader 'Net.DVFilterBindIpAddress'
}
