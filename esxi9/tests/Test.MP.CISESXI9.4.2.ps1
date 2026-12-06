function Test-CisEsxi9R4x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.2: Host must transmit system logs to a remote log collector.

    .DESCRIPTION
    This test reads Syslog.global.logHost on every ESXi host in scope and passes when a remote collector is set and, when the CISESXI9.SyslogHosts setting lists approved collectors, at least one of them is used.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.2',
        Title        = 'Host must transmit system logs to a remote log collector',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.006', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.2'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The approved remote log collectors, as they appear in Syslog.global.logHost (for example udp://syslog.contoso.local:514). Empty: any collector is accepted.
        [MaesterParameter(Setting = 'CISESXI9.SyslogHosts')]
        [string[]] $SyslogHosts
    )

    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logHost' } -Evaluate {
        param($v, $h, $c)
        $targets = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($targets.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No remote log collector is set.' } }
        if ($c.Approved.Count -eq 0) { return 'Pass' }
        $ok = @($targets | Where-Object { $t = $_; @($c.Approved | Where-Object { $t -like "*$_*" }).Count -gt 0 })
        if ($ok.Count -eq 0) { return @{ Status = 'Fail'; Note = 'None of the collectors is approved.' } }
        'Pass'
    } -Context @{ Approved = @($SyslogHosts | Where-Object { $_ }) } -Expected '`Syslog.global.logHost` sends logs to an approved remote collector.' -ValueHeader 'Syslog.global.logHost'
}
