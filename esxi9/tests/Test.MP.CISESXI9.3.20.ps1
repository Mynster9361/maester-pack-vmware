function Test-CisEsxi9R3x20 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.20: Host must enable lockdown mode.

    .DESCRIPTION
    This test reads the lockdown mode of every ESXi host in scope and passes when it is Normal or Strict. Lockdown mode needs vCenter Server.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.20',
        Title        = 'Host must enable lockdown mode',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1021', 'T1059.012'),
        Control      = ('cis-vmware-esxi-9:3.20'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostCheck -GetValue { param($h) [string]$h.ExtensionData.Config.LockdownMode } -Operator in -ExpectedValue @('lockdownNormal', 'lockdownStrict') -Expected 'Lockdown mode is Normal or Strict.' -ValueHeader 'Lockdown mode'
}
