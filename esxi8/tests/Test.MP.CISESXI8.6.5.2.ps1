function Test-CisEsxi8R6x5x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.5.2: Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated cryptographic modules.

    .DESCRIPTION
    This test reads esxcli system security fips140 ssh get on every ESXi host in scope and passes when FIPS 140 mode is enabled for SSH. Also review installed VIBs for replacement SSH or crypto binaries.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.5.2',
        Title        = 'Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated cryptographic modules',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'ssh',
        Area         = 'remote-access',
        ResourceType = 'Host',
        Mitre        = ('T1600', 'T1689'),
        Control      = ('cis-vmware-esxi-8:6.5.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostEsxCli -Command 'system.security.fips140.ssh.get' -Property 'Enabled' -Operator eq -ExpectedValue $true -Expected 'SSH uses the FIPS 140 validated cryptographic module (`esxcli system security fips140 ssh get` reports Enabled: true).'
}
