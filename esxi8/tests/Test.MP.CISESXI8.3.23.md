3.23 (L2) Host must deny shell access for the vpxuser account

The `vpxuser` account is created and used by vCenter Server to manage the host. It does not need a shell.

#### Rationale

vpxuser has full rights on the host. Taking away its shell access removes one way to misuse those rights.

#### Impact

None expected. vCenter Server manages the host through the API, not a shell.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.account.set.Invoke(@{ id = 'vpxuser'; shellaccess = 'false' })
```

Or on the host: `esxcli system account set -i vpxuser -s false`.

>Note: This test reads `esxcli system account list` on every ESXi host in scope and passes when the `vpxuser` account has no shell access. A host that vCenter Server does not manage has no `vpxuser` and passes.

>Permission: this test needs more than the Read-only role, because it runs `esxcli system account list`, which ESXi allows only for an administrator. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 116](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
