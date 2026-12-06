6.5.1 (L1) Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated ciphers

The `ciphers` setting of the SSH daemon lists the encryption algorithms it accepts.

#### Rationale

Only ciphers validated for FIPS 140-2/140-3, such as AES in GCM or CTR mode, should protect the shell sessions to the host.

#### Impact

Old SSH clients that only support weaker ciphers cannot connect.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'ciphers'; value = 'aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr' })
```

>Note: This test reads `ciphers` from `esxcli system ssh server config list` on every ESXi host in scope and passes when every cipher is in the approved list (AES-GCM and AES-CTR by default; set `ApprovedCiphers` in `TestSettings`).

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [MITRE ATT&CK T1689: Downgrade Attack](https://attack.mitre.org/techniques/T1689/)
* [MITRE ATT&CK T1600: Weaken Encryption](https://attack.mitre.org/techniques/T1600/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 192](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
