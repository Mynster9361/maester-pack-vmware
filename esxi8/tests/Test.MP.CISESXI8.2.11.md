2.11 (L1) Host must use sufficient entropy for cryptographic operations

ESXi takes random numbers for its cryptography from several entropy sources, including the CPU's hardware random number generator (RDRAND and RDSEED). The kernel option `disableHwrng` turns that source off.

#### Rationale

Keys and certificates are only as strong as the randomness they are made from. The hardware generator is one of the best sources a host has.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.settings.kernel.set.Invoke(@{ setting = 'disableHwrng'; value = 'FALSE' })
```

Reboot the host for the runtime value to change.

>Note: This test reads `esxcli system settings kernel list -o disableHwrng` on every ESXi host in scope and passes when the option is absent or FALSE.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1600: Weaken Encryption](https://attack.mitre.org/techniques/T1600/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 67](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
