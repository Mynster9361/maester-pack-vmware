function Test-CisEsxi9R3x18 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.18: Host must have an accurate DCUI.Access list.

    .DESCRIPTION
    This test reads DCUI.Access on every ESXi host in scope and passes when it lists exactly the users in the CISESXI9.DcuiAccess setting (default root).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.18',
        Title        = 'Host must have an accurate DCUI.Access list',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1098'),
        Control      = ('cis-vmware-esxi-9:3.18'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The users allowed to use the DCUI when lockdown mode is on. Empty: root.
        [MaesterParameter(Setting = 'CISESXI9.DcuiAccess')]
        [string[]] $DcuiAccess
    )

    $approved = @($DcuiAccess | Where-Object { $_ })
    if ($approved.Count -eq 0) { $approved = @('root') }
    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'DCUI.Access' } -Evaluate {
        param($v, $h, $c)
        $users = @("$v".Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $extra = @($users | Where-Object { $_ -notin $c.Approved })
        $missing = @($c.Approved | Where-Object { $_ -notin $users })
        if ($extra.Count -or $missing.Count) {
            return @{ Status = 'Fail'; Note = (@($(if ($extra.Count) { "Not approved: $($extra -join ', ')" }), $(if ($missing.Count) { "Missing: $($missing -join ', ')" })) | Where-Object { $_ }) -join '. ' }
        }
        'Pass'
    } -Context @{ Approved = $approved } -Expected "``DCUI.Access`` lists exactly the approved users: $($approved -join ', ')." -ValueHeader 'DCUI.Access'
}
