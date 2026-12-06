6.5.7 (L1) Host SSH daemon, if enabled, must display the system login banner before granting access

The `banner` setting of the SSH daemon names the file it shows before sign-in.

#### Rationale

The banner states who may use the system before anyone signs in (see also recommendation 3.25).

#### Impact

None.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'banner'; value = '/etc/issue' })
```

And put your approved text in `Config.Etc.issue` (recommendation 3.25).

>Note: This test reads `banner` from `esxcli system ssh server config list` on every ESXi host in scope and passes when a banner file is set. Check that the file holds your approved text (recommendation 3.25).

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 202](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
