function Test-CisEsxi9R3x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.10: Host must not suppress warnings that the shell is enabled.

    .DESCRIPTION
    This test reads the advanced setting UserVars.SuppressShellWarning on every ESXi host in scope and passes when it is 0.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.10',
        Title        = 'Host must not suppress warnings that the shell is enabled',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1059.012', 'T1685'),
        Control      = ('cis-vmware-esxi-9:3.10'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'UserVars.SuppressShellWarning' -Operator eq -ExpectedValue 0 -Expected 'is 0'
}
