function Test-CisEsxi9R1x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.4: Host hardware must enable and configure a TPM 2.0.

    .DESCRIPTION
    This test reads esxcli hardware trustedboot get on every ESXi host in scope and passes when a TPM is present. Check in the firmware that the TPM runs in 2.0 mode.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.4',
        Title        = 'Host hardware must enable and configure a TPM 2.0',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1542.001', 'T1553.006'),
        Control      = ('cis-vmware-esxi-9:1.4'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'hardware.trustedboot.get' -Property 'TpmPresent' -Operator eq -ExpectedValue $true -Expected 'A TPM is present and used by ESXi (`esxcli hardware trustedboot get` reports Tpm Present: true).'
}
