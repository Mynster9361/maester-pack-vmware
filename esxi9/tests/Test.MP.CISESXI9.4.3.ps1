function Test-CisEsxi9R4x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.3: Host must log sufficient information for events.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. What is sufficient depends on your log retention and investigation needs. The rotation settings of each host are listed below; also review esxcli system syslog config logger list.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.3',
        Title        = 'Host must log sufficient information for events',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1070'),
        Control      = ('cis-vmware-esxi-9:4.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        try {
            $c = @(Invoke-CisEsxi9EsxCli -VMHost $h -Command 'system.syslog.config.get') | Select-Object -First 1
            $text = ($c.PSObject.Properties | Where-Object { $_.Name -match 'Rotat|Size' } | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join '; '
            New-CisEsxi9Row -Name $h.Name -Value $text -Status Review
        } catch {
            New-CisEsxi9Row -Name $h.Name -Value $null -Status Review -Note "Could not read the syslog configuration: $($_.Exception.Message)"
        }
    }
    Add-CisEsxi9ManualReview -Reason 'What is sufficient depends on your log retention and investigation needs. The rotation settings of each host are listed below; also review `esxcli system syslog config logger list`.' -Rows @($rows)
}
