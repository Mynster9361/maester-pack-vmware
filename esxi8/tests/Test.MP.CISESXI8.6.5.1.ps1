function Test-CisEsxi8R6x5x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.5.1: Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated ciphers.

    .DESCRIPTION
    This test reads ciphers from esxcli system ssh server config list on every ESXi host in scope and passes when every cipher is in the approved list (AES-GCM and AES-CTR by default; set ApprovedCiphers in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.5.1',
        Title        = 'Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated ciphers',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1689', 'T1600', 'T1040'),
        Control      = ('cis-vmware-esxi-8:6.5.1'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The FIPS 140-2/140-3 validated ciphers your organisation approves.
        [string[]] $ApprovedCiphers = @('aes256-gcm@openssh.com', 'aes128-gcm@openssh.com', 'aes256-ctr', 'aes192-ctr', 'aes128-ctr')
    )

    Test-CisEsxi8HostCheck -GetValue { param($h) Get-CisEsxi8EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'ciphers' } -Evaluate {
        param($v, $h, $c)
        $ciphers = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($ciphers.Count -eq 0) { return @{ Status = 'Fail'; Note = 'No cipher list is set.' } }
        $other = @($ciphers | Where-Object { $_ -notin $c.Approved })
        if ($other.Count) { return @{ Status = 'Fail'; Note = "Not approved: $($other -join ', ')" } }
        'Pass'
    } -Context @{ Approved = $ApprovedCiphers } -Expected "The SSH daemon uses only approved ciphers: $($ApprovedCiphers -join ', ')." -ValueHeader 'ciphers'
}
