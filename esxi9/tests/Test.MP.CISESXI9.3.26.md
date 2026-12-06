3.26 (L1) Host must enable the highest version of TLS supported

The host's TLS profile decides which TLS versions and cipher suites its services accept. ESXi 8.0 Update 3 and later offer the profiles COMPATIBLE and NIST_2024 (TLS 1.2 and 1.3 with stronger ciphers).

#### Rationale

Old TLS versions and weak ciphers can let an attacker on the network read or change management traffic.

#### Impact

Old clients and integrations that only speak older TLS versions or weaker ciphers can no longer connect. Test backup, monitoring and other tools first.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.tls.server.set.Invoke(@{ profile = 'NIST_2024' })
```

Or on the host: `esxcli system tls server set -p NIST_2024`. Reboot the host for the profile to take effect.

>Note: This test reads `esxcli system tls server get` on every ESXi host in scope and passes when the TLS profile is NIST_2024 (TLS 1.3 and 1.2 only). On builds without TLS profiles it checks that `UserVars.ESXiVPsDisabledProtocols` disables SSLv3, TLS 1.0 and TLS 1.1.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-82028A21-8AB5-4E2E-90B8-A01D1FAD77B1.html?hWord=N4IghgNiBcICYEsDOYBGECmACALhJIAvkA](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-82028A21-8AB5-4E2E-90B8-A01D1FAD77B1.html?hWord=N4IghgNiBcICYEsDOYBGECmACALhJIAvkA)
* [MITRE ATT&CK T1689: Downgrade Attack](https://attack.mitre.org/techniques/T1689/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 122](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
