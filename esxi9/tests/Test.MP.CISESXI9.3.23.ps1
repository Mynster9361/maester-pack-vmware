function Test-CisEsxi9R3x23 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.23: Host must deny shell access for the vpxuser account.

    .DESCRIPTION
    This test reads esxcli system account list on every ESXi host in scope and passes when the vpxuser account has no shell access. A host that vCenter Server does not manage has no vpxuser and passes.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.23',
        Title        = 'Host must deny shell access for the vpxuser account',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1059.012'),
        Control      = ('cis-vmware-esxi-9:3.23'),
        Tag          = ('L2', 'Manual', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Administrator'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue {
        param($h)
        $accounts = @(Invoke-CisEsxi9EsxCli -VMHost $h -Command 'system.account.list')
        $account = $accounts | Where-Object { $_.UserID -eq 'vpxuser' } | Select-Object -First 1
        if (-not $account) { return 'Not present' }
        $shell = $account.PSObject.Properties | Where-Object { $_.Name -match 'shell' } | Select-Object -First 1
        if ($shell) { "Shell access: $($shell.Value)" } else { 'Shell access: unknown' }
    } -Evaluate {
        param($v)
        if ("$v" -eq 'Not present' -or "$v" -match '(?i)shell access: false') { 'Pass' }
        elseif ("$v" -match 'unknown') { 'Review' }
        else { 'Fail' }
    } -Expected 'The vpxuser account has no shell access.' -ValueHeader 'vpxuser'
}
