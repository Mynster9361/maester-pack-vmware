4.10 (L1) Host must verify certificates for TLS remote logging endpoints

`Syslog.global.certificate.checkSSLCerts` makes the host check the certificate of a log collector it connects to over TLS.

#### Rationale

Without the check, anyone who can intercept the connection can pose as the collector and read or drop the logs.

#### Impact

The host must trust the certificate of the collector (its CA certificate must be in the host's trust store).

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.certificate.checkSSLCerts' | Set-AdvancedSetting -Value $true -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Syslog.global.certificate.checkSSLCerts` and set it to `true`.

>Note: This test reads the advanced setting `Syslog.global.certificate.checkSSLCerts` on every ESXi host in scope and passes when it is true.

#### Related links

* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 145](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
