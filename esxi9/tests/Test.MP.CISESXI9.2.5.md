2.5 (L1) Host must only run binaries delivered via signed VIB

The kernel option `execInstalledOnly` makes ESXi run only programs that were installed as part of a VIB and are unchanged since.

#### Rationale

An attacker who gets a file onto the host (a script or a binary in a datastore) cannot run it, which stops a common step of ransomware attacks on ESXi.

#### Impact

Tools that copy their own binaries to the host and run them stop working. Install them as VIBs instead.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.settings.kernel.set.Invoke(@{ setting = 'execInstalledOnly'; value = 'TRUE' })
```

Or on the host: `esxcli system settings kernel set -s execInstalledOnly -v TRUE`. Reboot the host for the runtime value to change. With a TPM, also set `esxcli system settings encryption set --require-exec-installed-only=T`.

>Note: This test reads `esxcli system settings kernel list -o execInstalledOnly` on every ESXi host in scope and passes when both the configured and the runtime value are TRUE.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_software.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_software.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1554: Compromise Host Software Binary](https://attack.mitre.org/techniques/T1554/)
* [MITRE ATT&CK T1059.004: Unix Shell](https://attack.mitre.org/techniques/T1059/004/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 52](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
