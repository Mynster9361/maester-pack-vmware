function Test-CisEsxi9R4x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.10: Host must verify certificates for TLS remote logging endpoints.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.certificate.checkSSLCerts on every ESXi host in scope and passes when it is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.10',
        Title        = 'Host must verify certificates for TLS remote logging endpoints',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1557', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.10'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Syslog.global.certificate.checkSSLCerts' -Operator eq -ExpectedValue $true -Expected 'is true'
}
