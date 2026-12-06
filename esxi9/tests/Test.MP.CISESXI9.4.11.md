4.11 (L1) Host must use strict x509 verification for TLS-enabled remote logging endpoints

`Syslog.global.certificate.strictX509Compliance` makes the host check a log collector's certificate strictly against the X.509 standard.

#### Rationale

Strict checks refuse malformed or weak certificates that a lenient check would accept.

#### Impact

Collectors with certificates that don't follow the standard can no longer receive logs until their certificate is replaced.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.certificate.strictX509Compliance' | Set-AdvancedSetting -Value $true -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Syslog.global.certificate.strictX509Compliance` and set it to `true`.

>Note: This test reads the advanced setting `Syslog.global.certificate.strictX509Compliance` on every ESXi host in scope and passes when it is true.

#### Related links

* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 147](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
