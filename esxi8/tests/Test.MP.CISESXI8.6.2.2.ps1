function Test-CisEsxi8R6x2x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 6.2.2: Host must ensure all datastores have unique names.

    .DESCRIPTION
    This test lists the datastores of the ESXi hosts in scope and fails duplicate names and default names such as datastore1 or datastore1 (1).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.6.2.2',
        Title        = 'Host must ensure all datastores have unique names',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'storage',
        Area         = 'storage',
        ResourceType = 'Datastore',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:6.2.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $datastores = @(Get-Datastore -RelatedObject (Get-CisEsxi8VMHost) -ErrorAction Stop | Sort-Object Name -Unique)
    $names = @{}
    foreach ($d in $datastores) { $names[$d.Name] = 1 + [int]$names[$d.Name] }
    $rows = foreach ($d in $datastores) {
        if ($names[$d.Name] -gt 1) { New-CisEsxi8Row -Name $d.Name -Value $d.Type -Status Fail -Note 'Another datastore has the same name.' }
        elseif ($d.Name -match '^datastore\d+( \(\d+\))?$') { New-CisEsxi8Row -Name $d.Name -Value $d.Type -Status Fail -Note 'Default name: give it a unique, descriptive name.' }
        else { New-CisEsxi8Row -Name $d.Name -Value $d.Type -Status Pass }
    }
    Complete-CisEsxi8Check -Rows @($rows) -ObjectType 'datastore' -Expected 'Every datastore has a unique, descriptive name (not a default name such as datastore1).' -ValueHeader 'Type'
}
