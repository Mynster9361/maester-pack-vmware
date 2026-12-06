function Test-CisEsxi8R4x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.10: Host must verify certificates for TLS remote logging endpoints.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.certificate.checkSSLCerts on every ESXi host in scope and passes when it is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.10',
        Title        = 'Host must verify certificates for TLS remote logging endpoints',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1557', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.10'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Syslog.global.certificate.checkSSLCerts' -Operator eq -ExpectedValue $true -Expected 'is true'
}
