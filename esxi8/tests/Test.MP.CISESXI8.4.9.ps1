function Test-CisEsxi8R4x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.9: Host must transmit audit records to a remote log collector.

    .DESCRIPTION
    This test reads Syslog.global.auditRecord.remoteEnable and Syslog.global.logHost on every ESXi host in scope and passes when audit records are forwarded to a remote collector.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.9',
        Title        = 'Host must transmit audit records to a remote log collector',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.006', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.9'),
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
            RemoteEnable = Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'Syslog.global.auditRecord.remoteEnable'
            LogHost      = Get-CisEsxi8HostAdvancedSetting -VMHost $h -Name 'Syslog.global.logHost'
        }
    } -Evaluate {
        param($v)
        if ("$($v.RemoteEnable)" -notmatch '^(?i)true$') { return @{ Status = 'Fail'; Note = 'Syslog.global.auditRecord.remoteEnable is not true.' } }
        if (-not "$($v.LogHost)".Trim()) { return @{ Status = 'Fail'; Note = 'Syslog.global.logHost is empty.' } }
        'Pass'
    } -Expected '`Syslog.global.auditRecord.remoteEnable` is true and `Syslog.global.logHost` names a remote collector.' -ValueHeader 'Audit record forwarding'
}
