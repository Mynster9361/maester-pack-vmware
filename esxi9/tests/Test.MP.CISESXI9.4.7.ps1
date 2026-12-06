function Test-CisEsxi9R4x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.7: Host must configure a persistent log location for all locally stored audit records.

    .DESCRIPTION
    This test reads Syslog.global.auditRecord.storageDirectory and ScratchConfig.CurrentScratchLocation on every ESXi host in scope and passes when audit records are stored under /vmfs/volumes.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.7',
        Title        = 'Host must configure a persistent log location for all locally stored audit records',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.006', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.7'),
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
        [ordered]@{
            Directory = Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Syslog.global.auditRecord.storageDirectory'
            Scratch   = Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'ScratchConfig.CurrentScratchLocation'
        }
    } -Evaluate {
        param($v)
        $dir = "$($v.Directory)".Trim()
        if (-not $dir) { return @{ Status = 'Fail'; Note = 'No audit record directory is set.' } }
        if ($dir -match '^(/vmfs/volumes/|\[[^\]]+\])') { return 'Pass' }
        if ($dir -match '^(\[\]\s*)?/scratch' -and "$($v.Scratch)" -match '^/vmfs/volumes/') { return @{ Status = 'Pass'; Note = 'The scratch location is on persistent storage.' } }
        @{ Status = 'Fail'; Note = 'The audit record directory is not on persistent storage.' }
    } -Expected '`Syslog.global.auditRecord.storageDirectory` is on persistent storage (/vmfs/volumes/... or a scratch location on persistent storage).' -ValueHeader 'Audit record directory'
}
