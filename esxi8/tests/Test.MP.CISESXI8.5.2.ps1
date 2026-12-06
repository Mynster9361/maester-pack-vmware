function Test-CisEsxi8R5x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.2: Host must block network traffic by default.

    .DESCRIPTION
    This test reads esxcli network firewall get on every ESXi host in scope and passes when the firewall is enabled and drops traffic by default. Review the enabled rulesets with esxcli network firewall ruleset list.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.2',
        Title        = 'Host must block network traffic by default',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'firewall',
        ResourceType = 'Host',
        Mitre        = ('T1686', 'T1046', 'T1210'),
        Control      = ('cis-vmware-esxi-8:5.2'),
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
        $f = @(Invoke-CisEsxi8EsxCli -VMHost $h -Command 'network.firewall.get') | Select-Object -First 1
        [ordered]@{ Enabled = $f.Enabled; DefaultAction = $f.DefaultAction }
    } -Evaluate {
        param($v)
        if ("$($v.Enabled)" -match '^(?i)true$' -and "$($v.DefaultAction)" -match '^(?i)drop$') { 'Pass' } else { 'Fail' }
    } -Expected 'The firewall is enabled and its default action is DROP.' -ValueHeader 'Firewall'
}
