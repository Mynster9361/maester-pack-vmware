function Test-CisEsxi8R3x25 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.25: Host must display a login banner for SSH connections.

    .DESCRIPTION
    This test reads the SSH daemon banner setting (esxcli system ssh server config list) and Config.Etc.issue on every ESXi host in scope. It passes when a banner is configured and /etc/issue is not empty. Check that the text is your approved banner.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.25',
        Title        = 'Host must display a login banner for SSH connections',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:3.25'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue {
        param($h)
        [ordered]@{
            Banner = Get-CisEsxi8EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'banner'
            Issue  = Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'Config.Etc.issue'
        }
    } -Evaluate {
        param($v)
        if (-not $v.Banner -or "$($v.Banner)" -eq 'none') { return @{ Status = 'Fail'; Note = 'sshd has no Banner.' } }
        if ("$($v.Banner)" -eq '/etc/issue' -and -not "$($v.Issue)".Trim()) { return @{ Status = 'Fail'; Note = 'Config.Etc.issue (/etc/issue) is empty.' } }
        'Pass'
    } -Expected 'The SSH daemon shows a banner (Banner /etc/issue) and `Config.Etc.issue` holds the approved text.' -ValueHeader 'SSH banner'
}
