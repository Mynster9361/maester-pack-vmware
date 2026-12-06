function Test-CisEsxi8R3x16 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.16: Host must configure a session timeout for the API.

    .DESCRIPTION
    This test reads Config.HostAgent.vmacore.soap.sessionTimeout on every ESXi host in scope and passes when it is between 1 and the approved value (default 30 minutes, set MaximumMinutes in TestSettings).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.16',
        Title        = 'Host must configure a session timeout for the API',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'session-management',
        ResourceType = 'Host',
        Mitre        = ('T1550', 'T1078'),
        Control      = ('cis-vmware-esxi-8:3.16'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The longest approved API session idle timeout in minutes.
        [int] $MaximumMinutes = 30
    )

    Test-CisEsxi8HostAdvancedSetting -Name 'Config.HostAgent.vmacore.soap.sessionTimeout' -Operator range -ExpectedValue @(1, $MaximumMinutes) -Expected "is between 1 and $MaximumMinutes minutes (0 turns the timeout off)"
}
