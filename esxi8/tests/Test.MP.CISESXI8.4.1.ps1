function Test-CisEsxi8R4x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.1: Host must configure a persistent log location for all locally stored system logs.

    .DESCRIPTION
    This test reads Syslog.global.logDir and ScratchConfig.CurrentScratchLocation on every ESXi host in scope. It passes when logs go to a datastore, or to a scratch location under /vmfs/volumes.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.1',
        Title        = 'Host must configure a persistent log location for all locally stored system logs',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.006', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.1'),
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
        [ordered]@{
            LogDir  = Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logDir'
            Scratch = Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'ScratchConfig.CurrentScratchLocation'
        }
    } -Evaluate {
        param($v)
        $dir = "$($v.LogDir)".Trim()
        if (-not $dir) { return @{ Status = 'Fail'; Note = 'Syslog.global.logDir is empty.' } }
        if ($dir -match '^\[[^\]]+\]') { return 'Pass' }
        if ($dir -match 'scratch' -and "$($v.Scratch)" -match '^/vmfs/volumes/') { return @{ Status = 'Pass'; Note = 'Logs go to the scratch location, which is on persistent storage.' } }
        @{ Status = 'Fail'; Note = 'The log location is not on persistent storage.' }
    } -Expected '`Syslog.global.logDir` points to a datastore, or to a scratch location on persistent storage (/vmfs/volumes/...).' -ValueHeader 'Log location'
}
