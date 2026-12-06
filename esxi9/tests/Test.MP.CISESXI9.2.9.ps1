function Test-CisEsxi9R2x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.9: Host must not suppress warnings about unmitigated hyperthreading vulnerabilities.

    .DESCRIPTION
    This test reads the advanced setting UserVars.SuppressHyperthreadWarning on every ESXi host in scope and passes when it is 0.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.9',
        Title        = 'Host must not suppress warnings about unmitigated hyperthreading vulnerabilities',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-9:2.9'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'UserVars.SuppressHyperthreadWarning' -Operator eq -ExpectedValue 0 -Expected 'is 0'
}
