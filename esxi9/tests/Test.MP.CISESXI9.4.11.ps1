function Test-CisEsxi9R4x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.11: Host must use strict x509 verification for TLS-enabled remote logging endpoints.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.certificate.strictX509Compliance on every ESXi host in scope and passes when it is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.11',
        Title        = 'Host must use strict x509 verification for TLS-enabled remote logging endpoints',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1557', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Syslog.global.certificate.strictX509Compliance' -Operator eq -ExpectedValue $true -Expected 'is true'
}
