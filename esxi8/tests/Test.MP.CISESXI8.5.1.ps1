function Test-CisEsxi8R5x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.1: Host firewall must only allow traffic from authorized networks.

    .DESCRIPTION
    This test reads the firewall rulesets of every ESXi host in scope and fails a host where an enabled ruleset with inbound rules allows all IP addresses.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.1',
        Title        = 'Host firewall must only allow traffic from authorized networks',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'firewall',
        ResourceType = 'Host',
        Mitre        = ('T1133', 'T1210', 'T1021'),
        Control      = ('cis-vmware-esxi-8:5.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue {
        param($h)
        $firewall = Get-View -Id $h.ExtensionData.ConfigManager.FirewallSystem -Server (Get-CisEsxi8Server) -ErrorAction Stop
        @($firewall.FirewallInfo.Ruleset | Where-Object {
                $_.Enabled -and $_.IpListUserConfigurable -ne $false -and $_.AllowedHosts.AllIp -and @($_.Rule | Where-Object { $_.Direction -eq 'inbound' }).Count -gt 0
            } | ForEach-Object { $_.Key })
    } -Evaluate {
        param($v)
        if (@($v | Where-Object { $_ }).Count -eq 0) { 'Pass' } else { @{ Status = 'Fail'; Note = 'These enabled inbound services accept connections from all IP addresses.' } }
    } -Expected 'Every enabled inbound firewall ruleset that can be restricted allows only specific IP addresses or networks.' -ValueHeader 'Rulesets open to all IP addresses'
}
