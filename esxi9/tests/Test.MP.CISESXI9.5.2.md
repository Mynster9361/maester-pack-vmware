5.2 (L1) Host must block network traffic by default

The ESXi firewall can be turned off, and its default action decides what happens to traffic that no ruleset allows.

#### Rationale

With the firewall on and the default action DROP, only the services you enabled can be reached.

#### Impact

None expected: these are the ESXi defaults.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.network.firewall.set.Invoke(@{ enabled = $true; defaultaction = $false })
```

(`defaultaction = $false` is DROP.) Then review the enabled rulesets with `esxcli network firewall ruleset list`.

>Note: This test reads `esxcli network firewall get` on every ESXi host in scope and passes when the firewall is enabled and drops traffic by default. Review the enabled rulesets with `esxcli network firewall ruleset list`.

#### Related links

* [MITRE ATT&CK T1686: Disable or Modify System Firewall](https://attack.mitre.org/techniques/T1686/)
* [MITRE ATT&CK T1046: Network Service Discovery](https://attack.mitre.org/techniques/T1046/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 153](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
