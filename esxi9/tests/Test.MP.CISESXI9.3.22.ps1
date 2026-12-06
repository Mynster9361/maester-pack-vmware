function Test-CisEsxi9R3x22 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.22: Host must deny shell access for the dcui account.

    .DESCRIPTION
    This test reads esxcli system account list on every ESXi host in scope and passes when the dcui account has no shell access.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.22',
        Title        = 'Host must deny shell access for the dcui account',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1059.012'),
        Control      = ('cis-vmware-esxi-9:3.22'),
        Tag          = ('L1', 'Manual', 'Extended'),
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
        $account = $accounts | Where-Object { $_.UserID -eq 'dcui' } | Select-Object -First 1
        if (-not $account) { return 'Not present' }
        $shell = $account.PSObject.Properties | Where-Object { $_.Name -match 'shell' } | Select-Object -First 1
        if ($shell) { "Shell access: $($shell.Value)" } else { 'Shell access: unknown' }
    } -Evaluate {
        param($v)
        if ("$v" -eq 'Not present' -or "$v" -match '(?i)shell access: false') { 'Pass' }
        elseif ("$v" -match 'unknown') { 'Review' }
        else { 'Fail' }
    } -Expected 'The dcui account has no shell access.' -ValueHeader 'dcui'
}
