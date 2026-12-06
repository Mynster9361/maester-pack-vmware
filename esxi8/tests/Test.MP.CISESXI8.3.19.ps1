function Test-CisEsxi8R3x19 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.19: Host must have an accurate Exception Users list.

    .DESCRIPTION
    This test reads the lockdown mode exception users of every ESXi host in scope and passes when each one is listed in the CISESXI8.ExceptionUsers setting (empty by default, so any exception user fails until it is approved).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.19',
        Title        = 'Host must have an accurate Exception Users list',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1098'),
        Control      = ('cis-vmware-esxi-8:3.19'),
        Tag          = ('L1', 'Manual', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The users approved as lockdown mode exception users.
        [MaesterParameter(Setting = 'CISESXI8.ExceptionUsers')]
        [string[]] $ExceptionUsers
    )

    Test-CisEsxi8HostCheck -GetValue {
        param($h)
        $manager = Get-View -Id $h.ExtensionData.ConfigManager.HostAccessManager -Server (Get-CisEsxi8Server) -ErrorAction Stop
        try { @($manager.QueryLockdownExceptions()) }
        catch { throw "Reading the lockdown exception users was refused: the account needs Global.Settings on the host (see Permissions in the pack README)." }
    } -Evaluate {
        param($v, $h, $c)
        $users = @($v | Where-Object { $_ })
        $extra = @($users | Where-Object { $_ -notin $c.Approved })
        if ($extra.Count) { return @{ Status = 'Fail'; Note = "Not approved: $($extra -join ', ')" } }
        'Pass'
    } -Context @{ Approved = @($ExceptionUsers | Where-Object { $_ }) } -Expected $(if (@($ExceptionUsers | Where-Object { $_ }).Count) { "Exception users are only the approved users: $($ExceptionUsers -join ', ')." } else { 'No exception users are configured. List approved exception users in the `CISESXI8.ExceptionUsers` setting.' }) -ValueHeader 'Exception users'
}
