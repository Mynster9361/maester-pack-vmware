5.1 (L1) Host firewall must only allow traffic from authorized networks

The ESXi firewall has a ruleset for each service. A ruleset can accept connections from all addresses or only from the addresses and networks you list.

#### Rationale

Limiting each service to the networks that need it (management workstations, vCenter Server, backup) keeps the rest of the network from reaching it at all.

#### Impact

A system that is left off the allowed list cannot reach the service. Add vCenter Server and your management tools before you limit a ruleset.

#### Remediation action

For each ruleset, list the allowed addresses:

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.network.firewall.ruleset.set.Invoke(@{ rulesetid = 'sshServer'; allowedall = $false })
$esxcli.network.firewall.ruleset.allowedip.add.Invoke(@{ rulesetid = 'sshServer'; ipaddress = '10.0.10.0/24' })
```

Or in the vSphere Client: host > **Configure** > **System** > **Firewall** > **Edit**.

>Note: This test reads the firewall rulesets of every ESXi host in scope and fails a host where an enabled ruleset with inbound rules allows all IP addresses.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-8912DD42-C6EA-4299-9B10-5F3AEA52C605.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-8912DD42-C6EA-4299-9B10-5F3AEA52C605.html)
* [MITRE ATT&CK T1133: External Remote Services](https://attack.mitre.org/techniques/T1133/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1021: Remote Services](https://attack.mitre.org/techniques/T1021/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 150](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
