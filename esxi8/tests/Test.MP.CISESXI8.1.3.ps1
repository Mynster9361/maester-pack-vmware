function Test-CisEsxi8R1x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 1.3: Host hardware must enable Intel TXT, if available.

    .DESCRIPTION
    This test reads esxcli hardware trustedboot get on every ESXi host in scope. An Intel host with DRTM enabled passes, a host with another CPU vendor passes, and an Intel host without DRTM asks for a review, because the test cannot tell whether the server supports TXT.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.1.3',
        Title        = 'Host hardware must enable Intel TXT, if available',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1542.001', 'T1014'),
        Control      = ('cis-vmware-esxi-8:1.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostCheck -GetValue {
        param($h)
        $tb = Invoke-CisEsxi8EsxCli -VMHost $h -Command 'hardware.trustedboot.get'
        [ordered]@{ CPU = $h.ProcessorType; DrtmEnabled = $tb.DrtmEnabled; TpmPresent = $tb.TpmPresent }
    } -Evaluate {
        param($v)
        if ($v.CPU -notmatch 'Intel') { return @{ Status = 'Pass'; Note = 'Not an Intel host.' } }
        if ("$($v.DrtmEnabled)" -eq 'true') { return 'Pass' }
        @{ Status = 'Review'; Note = 'Intel TXT (DRTM) is not enabled. If the server supports TXT, enable it in the firmware.' }
    } -Expected 'Intel TXT (DRTM) is enabled on Intel hosts that support it.' -ValueHeader 'Trusted boot'
}
