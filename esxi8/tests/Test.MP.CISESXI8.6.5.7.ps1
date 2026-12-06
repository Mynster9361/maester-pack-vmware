function Test-CisEsxi8R6x5x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.5.7: Host SSH daemon, if enabled, must display the system login banner before granting access.

    .DESCRIPTION
    This test reads banner from esxcli system ssh server config list on every ESXi host in scope and passes when a banner file is set. Check that the file holds your approved text (recommendation 3.25).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.5.7',
        Title        = 'Host SSH daemon, if enabled, must display the system login banner before granting access',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:6.5.7'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue { param($h) Get-CisEsxi8EsxCliValue -VMHost $h -Command 'system.ssh.server.config.list' -Key 'banner' } -Evaluate {
        param($v)
        if ("$v".Trim() -and "$v" -ne 'none') { 'Pass' } else { 'Fail' }
    } -Expected 'The SSH daemon shows a banner before login (Banner /etc/issue).' -ValueHeader 'banner'
}
