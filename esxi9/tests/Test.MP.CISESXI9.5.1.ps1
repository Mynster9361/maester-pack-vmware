function Test-CisEsxi9R5x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.1: Host firewall must only allow traffic from authorized networks.

    .DESCRIPTION
    This test reads the firewall rulesets of every ESXi host in scope and fails a host where an enabled ruleset with inbound rules allows all IP addresses.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.1',
        Title        = 'Host firewall must only allow traffic from authorized networks',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'firewall',
        ResourceType = 'Host',
        Mitre        = ('T1133', 'T1210', 'T1021'),
        Control      = ('cis-vmware-esxi-9:5.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue {
        param($h)
        $firewall = Get-View -Id $h.ExtensionData.ConfigManager.FirewallSystem -Server (Get-CisEsxi9Server) -ErrorAction Stop
        @($firewall.FirewallInfo.Ruleset | Where-Object {
                $_.Enabled -and $_.IpListUserConfigurable -ne $false -and $_.AllowedHosts.AllIp -and @($_.Rule | Where-Object { $_.Direction -eq 'inbound' }).Count -gt 0
            } | ForEach-Object { $_.Key })
    } -Evaluate {
        param($v)
        if (@($v | Where-Object { $_ }).Count -eq 0) { 'Pass' } else { @{ Status = 'Fail'; Note = 'These enabled inbound services accept connections from all IP addresses.' } }
    } -Expected 'Every enabled inbound firewall ruleset that can be restricted allows only specific IP addresses or networks.' -ValueHeader 'Rulesets open to all IP addresses'
}
