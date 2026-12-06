function Test-CisEsxi8R3x21 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.21: Host should enable strict lockdown mode.

    .DESCRIPTION
    This test reads the lockdown mode of every ESXi host in scope and passes when it is Strict.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.21',
        Title        = 'Host should enable strict lockdown mode',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1021', 'T1059.012'),
        Control      = ('cis-vmware-esxi-8:3.21'),
        Tag          = ('L2', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue { param($h) [string]$h.ExtensionData.Config.LockdownMode } -Operator eq -ExpectedValue 'lockdownStrict' -Expected 'Lockdown mode is Strict.' -ValueHeader 'Lockdown mode'
}
