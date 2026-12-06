function Test-CisEsxi9R6x3x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.3.2: Host iSCSI client, if enabled, must employ unique CHAP authentication secrets.

    .DESCRIPTION
    CHAP secrets cannot be read back from a host. This test lists every iSCSI adapter that uses CHAP for a review, and passes when none does.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.3.2',
        Title        = 'Host iSCSI client, if enabled, must employ unique CHAP authentication secrets',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'iscsi',
        Area         = 'authentication',
        ResourceType = 'Host',
        Mitre        = ('T1078', 'T1110'),
        Control      = ('cis-vmware-esxi-9:6.3.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        foreach ($hba in @(Get-VMHostHba -VMHost $h -Type IScsi -ErrorAction Stop)) {
            $auth = $hba.ExtensionData.AuthenticationProperties
            if ($auth.ChapAuthEnabled -or $auth.MutualChapAuthenticationType -ne 'chapProhibited') {
                New-CisEsxi9Row -Name "$($h.Name) / $($hba.Device)" -Value "CHAP name: $($auth.ChapName); Mutual CHAP name: $($auth.MutualChapName)" -Status Review
            }
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'iSCSI adapter' -ObjectHeader 'Host / iSCSI adapter' -Expected 'Each iSCSI adapter uses its own CHAP secrets.' -ValueHeader 'CHAP' -Note 'CHAP secrets cannot be read back from the hosts. Check that every adapter (and the target side) uses a unique secret.' -EmptyResult '✅ No iSCSI adapters use CHAP on the hosts in scope, so this recommendation does not apply.'
}
