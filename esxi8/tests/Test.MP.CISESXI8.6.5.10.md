6.5.10 (L1) Host SSH daemon, if enabled, must disable TCP forwarding

`AllowTcpForwarding` decides whether SSH sessions can forward TCP ports through the host.

#### Rationale

TCP forwarding turns the host into a relay that can reach networks it is connected to, around firewalls.

#### Impact

Administrators who use SSH tunnels through the host need another way.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'allowtcpforwarding'; value = 'no' })
```

Or on the host: `esxcli system ssh server config set -k allowtcpforwarding -v no` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `allowtcpforwarding` from `esxcli system ssh server config list` on every ESXi host in scope and passes when AllowTcpForwarding is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1572: Protocol Tunneling](https://attack.mitre.org/techniques/T1572/)
* [MITRE ATT&CK T1090: Proxy](https://attack.mitre.org/techniques/T1090/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 210](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
