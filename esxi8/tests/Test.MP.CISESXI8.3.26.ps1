function Test-CisEsxi8R3x26 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.26: Host must enable the highest version of TLS supported.

    .DESCRIPTION
    This test reads esxcli system tls server get on every ESXi host in scope and passes when the TLS profile is NIST_2024 (TLS 1.3 and 1.2 only). On builds without TLS profiles it checks that UserVars.ESXiVPsDisabledProtocols disables SSLv3, TLS 1.0 and TLS 1.1.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.26',
        Title        = 'Host must enable the highest version of TLS supported',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'cryptography',
        ResourceType = 'Host',
        Mitre        = ('T1689', 'T1557', 'T1040'),
        Control      = ('cis-vmware-esxi-8:3.26'),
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
        try {
            $tls = @(Invoke-CisEsxi8EsxCli -VMHost $h -Command 'system.tls.server.get') | Select-Object -First 1
            $tlsProfile = $tls.PSObject.Properties | Where-Object { $_.Name -match 'profile' } | Select-Object -First 1
            if ($tlsProfile) { return "Profile: $($tlsProfile.Value)" }
        } catch { $null = $_ }
        "Disabled protocols: $(Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'UserVars.ESXiVPsDisabledProtocols')"
    } -Evaluate {
        param($v)
        if ("$v" -match '^Profile: (.*)$') {
            switch -Regex ($Matches[1]) {
                '^NIST_2024' { return 'Pass' }
                '^MANUAL' { return @{ Status = 'Review'; Note = 'Manual TLS profile: check the configured protocols and ciphers.' } }
                default { return @{ Status = 'Fail'; Note = 'Use the NIST_2024 TLS profile.' } }
            }
        }
        $disabled = @("$v" -replace '^Disabled protocols: ', '' -split ',' | ForEach-Object { $_.Trim().ToLowerInvariant() })
        if (@('sslv3', 'tlsv1', 'tlsv1.1' | Where-Object { $_ -notin $disabled }).Count -eq 0) { 'Pass' } else { @{ Status = 'Fail'; Note = 'SSLv3, TLS 1.0 and TLS 1.1 must be disabled.' } }
    } -Expected 'The host uses the NIST_2024 TLS profile, or (on builds without TLS profiles) disables SSLv3, TLS 1.0 and TLS 1.1.' -ValueHeader 'TLS'
}
