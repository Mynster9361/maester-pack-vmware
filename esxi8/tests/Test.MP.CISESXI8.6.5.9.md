6.5.9 (L1) Host SSH daemon, if enabled, must disable stream local forwarding

`AllowStreamLocalForwarding` decides whether SSH sessions can forward Unix domain sockets.

#### Rationale

Socket forwarding can expose local services of the host through an SSH session.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'allowstreamlocalforwarding'; value = 'no' })
```

Or on the host: `esxcli system ssh server config set -k allowstreamlocalforwarding -v no` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `allowstreamlocalforwarding` from `esxcli system ssh server config list` on every ESXi host in scope and passes when AllowStreamLocalForwarding is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [MITRE ATT&CK T1572: Protocol Tunneling](https://attack.mitre.org/techniques/T1572/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 208](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
