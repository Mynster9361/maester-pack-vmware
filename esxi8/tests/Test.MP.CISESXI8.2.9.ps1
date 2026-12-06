function Test-CisEsxi8R2x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 2.9: Host must not suppress warnings about unmitigated hyperthreading vulnerabilities.

    .DESCRIPTION
    This test reads the advanced setting UserVars.SuppressHyperthreadWarning on every ESXi host in scope and passes when it is 0.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.2.9',
        Title        = 'Host must not suppress warnings about unmitigated hyperthreading vulnerabilities',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:2.9'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'UserVars.SuppressHyperthreadWarning' -Operator eq -ExpectedValue 0 -Expected 'is 0'
}
