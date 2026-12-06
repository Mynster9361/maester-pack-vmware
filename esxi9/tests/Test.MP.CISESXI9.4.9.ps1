function Test-CisEsxi9R4x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.9: Host must transmit audit records to a remote log collector.

    .DESCRIPTION
    This test reads Syslog.global.auditRecord.remoteEnable and Syslog.global.logHost on every ESXi host in scope and passes when audit records are forwarded to a remote collector.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.9',
        Title        = 'Host must transmit audit records to a remote log collector',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.006', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.9'),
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
            RemoteEnable = Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Syslog.global.auditRecord.remoteEnable'
            LogHost      = Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logHost'
        }
    } -Evaluate {
        param($v)
        if ("$($v.RemoteEnable)" -notmatch '^(?i)true$') { return @{ Status = 'Fail'; Note = 'Syslog.global.auditRecord.remoteEnable is not true.' } }
        if (-not "$($v.LogHost)".Trim()) { return @{ Status = 'Fail'; Note = 'Syslog.global.logHost is empty.' } }
        'Pass'
    } -Expected '`Syslog.global.auditRecord.remoteEnable` is true and `Syslog.global.logHost` names a remote collector.' -ValueHeader 'Audit record forwarding'
}
