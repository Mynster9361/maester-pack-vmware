function Test-CisEsxi9R3x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.11: Host must enforce password complexity.

    .DESCRIPTION
    This test reads Security.PasswordQualityControl on every ESXi host in scope and passes when N0 to N3 of the min= rule are disabled and N4 is 15 or more.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.11',
        Title        = 'Host must enforce password complexity',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1110.001', 'T1110.002', 'T1110.003'),
        Control      = ('cis-vmware-esxi-9:3.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The shortest accepted password length for passwords that use four character classes (N4).
        [int] $MinimumLength = 15
    )

    Test-CisEsxi9HostCheck -GetValue { param($h) Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name 'Security.PasswordQualityControl' } -Evaluate {
        param($v, $h, $c)
        if ("$v" -notmatch 'min=([^\s]+)') { return @{ Status = 'Fail'; Note = 'No min= rule is set.' } }
        $min = $Matches[1].Split(',')
        if ($min.Count -ne 5) { return @{ Status = 'Fail'; Note = 'min= does not have five values (N0..N4).' } }
        $classes = @($min[0..3] | Where-Object { $_ -ne 'disabled' })
        $n4 = 0
        if ($classes.Count -gt 0) { return @{ Status = 'Fail'; Note = 'N0 to N3 must be disabled.' } }
        if (-not [int]::TryParse($min[4], [ref]$n4) -or $n4 -lt $c.MinimumLength) { return @{ Status = 'Fail'; Note = "N4 must be $($c.MinimumLength) or more." } }
        'Pass'
    } -Context @{ MinimumLength = $MinimumLength } -Expected "``Security.PasswordQualityControl`` sets min=disabled,disabled,disabled,disabled,N4 with N4 of $MinimumLength or more." -ValueHeader 'Security.PasswordQualityControl'
}
