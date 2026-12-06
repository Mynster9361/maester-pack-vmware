function Test-CisEsxi8R5x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 5.11: Host must isolate management communications.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.5.11',
        Title        = 'Host must isolate management communications',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1599', 'T1040', 'T1210'),
        Control      = ('cis-vmware-esxi-8:5.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi8VMHost)) {
        $vmk = @(Get-VMHostNetworkAdapter -VMHost $h -VMKernel -ErrorAction Stop | ForEach-Object {
                $traffic = @(
                    $(if ($_.ManagementTrafficEnabled) { 'Management' }), $(if ($_.VMotionEnabled) { 'vMotion' }),
                    $(if ($_.VsanTrafficEnabled) { 'vSAN' }), $(if ($_.FaultToleranceLoggingEnabled) { 'FT' })
                ) | Where-Object { $_ }
                "$($_.Name) $($_.IP) [$($traffic -join '/')]"
            })
        New-CisEsxi8Row -Name $h.Name -Value ($vmk -join '; ') -Status Review
    }
    Add-CisEsxi8ManualReview -Reason 'Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.' -Rows @($rows)
}
