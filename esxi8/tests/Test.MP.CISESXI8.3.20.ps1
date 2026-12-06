function Test-CisEsxi8R3x20 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.20: Host must enable lockdown mode.

    .DESCRIPTION
    This test reads the lockdown mode of every ESXi host in scope and passes when it is Normal or Strict. Lockdown mode needs vCenter Server.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.20',
        Title        = 'Host must enable lockdown mode',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'access-control',
        ResourceType = 'Host',
        Mitre        = ('T1078.003', 'T1021', 'T1059.012'),
        Control      = ('cis-vmware-esxi-8:3.20'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue { param($h) [string]$h.ExtensionData.Config.LockdownMode } -Operator in -ExpectedValue @('lockdownNormal', 'lockdownStrict') -Expected 'Lockdown mode is Normal or Strict.' -ValueHeader 'Lockdown mode'
}
