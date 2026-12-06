function Test-CisEsxi9R2x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.6: Host must have reliable time synchronization sources.

    .DESCRIPTION
    This test reads the NTP servers of every ESXi host in scope. It passes when at least one is configured and, when the CISESXI9.NtpServers setting lists the approved servers, when every configured server is one of them.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.6',
        Title        = 'Host must have reliable time synchronization sources',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'time-sync',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-9:2.6'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The approved NTP servers. Empty: any configured NTP server is accepted.
        [MaesterParameter(Setting = 'CISESXI9.NtpServers')]
        [string[]] $NtpServers
    )

    Test-CisEsxi9HostCheck -GetValue { param($h) @(Get-VMHostNtpServer -VMHost $h -ErrorAction Stop) } -Evaluate {
        param($v, $h, $c)
        $servers = @($v | Where-Object { $_ })
        if ($servers.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No NTP server is configured.' } }
        $approved = @($c.NtpServers | Where-Object { $_ })
        if ($approved.Count -eq 0) { return 'Pass' }
        $other = @($servers | Where-Object { $_ -notin $approved })
        if ($other.Count -gt 0) { return @{ Status = 'Fail'; Note = "Not approved: $($other -join ', ')" } }
        'Pass'
    } -Context @{ NtpServers = $NtpServers } -Expected $(if (@($NtpServers | Where-Object { $_ }).Count) { "Only approved NTP servers are configured: $($NtpServers -join ', ')." } else { 'At least one NTP server is configured.' }) -ValueHeader 'NTP servers'
}
