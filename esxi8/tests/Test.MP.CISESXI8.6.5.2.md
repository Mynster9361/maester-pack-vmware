6.5.2 (L1) Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated cryptographic modules

ESXi can run its SSH daemon in FIPS 140 mode, so it uses only the FIPS-validated cryptographic module of the platform.

#### Rationale

FIPS mode makes sure the SSH daemon's cryptography comes from a validated module, not from an unvetted replacement.

#### Impact

None expected: FIPS mode is on by default on current ESXi releases.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.security.fips140.ssh.set.Invoke(@{ enable = $true })
```

>Note: This test reads `esxcli system security fips140 ssh get` on every ESXi host in scope and passes when FIPS 140 mode is enabled for SSH. Also review installed VIBs for replacement SSH or crypto binaries.

#### Related links

* [MITRE ATT&CK T1600: Weaken Encryption](https://attack.mitre.org/techniques/T1600/)
* [MITRE ATT&CK T1689: Downgrade Attack](https://attack.mitre.org/techniques/T1689/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 194](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
