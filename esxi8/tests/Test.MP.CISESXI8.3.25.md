3.25 (L1) Host must display a login banner for SSH connections

The SSH daemon can show a banner before sign-in. On ESXi the banner is the file /etc/issue, which comes from the advanced setting `Config.Etc.issue`.

#### Rationale

Like the console banner, it states who may use the system before anyone signs in.

#### Impact

None.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Config.Etc.issue' |
    Set-AdvancedSetting -Value 'Authorized use only. Activity may be monitored.' -Confirm:$false
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'banner'; value = '/etc/issue' })
```

>Note: This test reads the SSH daemon `banner` setting (`esxcli system ssh server config list`) and `Config.Etc.issue` on every ESXi host in scope. It passes when a banner is configured and /etc/issue is not empty. Check that the text is your approved banner.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [https://knowledge.broadcom.com/external/article/401837](https://knowledge.broadcom.com/external/article/401837)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 120](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
