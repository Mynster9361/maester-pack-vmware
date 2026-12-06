3.22 (L1) Host must deny shell access for the dcui account

The `dcui` account is used by the console (DCUI) process. It does not need a shell.

#### Rationale

An account that can open a shell can run any command. Denying shell access to service accounts limits what an attacker can do with them.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.account.set.Invoke(@{ id = 'dcui'; shellaccess = 'false' })
```

Or on the host: `esxcli system account set -i dcui -s false`.

>Note: This test reads `esxcli system account list` on every ESXi host in scope and passes when the `dcui` account has no shell access.

>Permission: this test needs more than the Read-only role, because it runs `esxcli system account list`, which ESXi allows only for an administrator. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 114](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
