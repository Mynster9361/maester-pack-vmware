2.4 (L1) Host image profile acceptance level must be PartnerSupported or higher

Every VIB (software package) has an acceptance level that says who signed and tested it: VMwareCertified, VMwareAccepted, PartnerSupported or CommunitySupported. The host's acceptance level is the lowest level it allows to be installed.

#### Rationale

CommunitySupported VIBs are not tested or signed by VMware or a partner. Allowing them lets unvetted code run in the hypervisor.

#### Impact

A host that already has a CommunitySupported VIB keeps it, but you cannot install new ones. Replace such VIBs with supported versions first.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.software.acceptance.set.Invoke(@{ level = 'PartnerSupported' })
```

Or in the vSphere Client: host > **Configure** > **System** > **Security Profile** > **Host Image Profile Acceptance Level** > **Edit**.

>Note: This test reads `esxcli software acceptance get` on every ESXi host in scope and passes when the acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-751034F3-5337-4DB2-8272-8DAC0980EACA.html?hWord=N4IghgNiBcIApgE4BcB2BTRBlArgBzwHsV0ATEAXyA](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-751034F3-5337-4DB2-8272-8DAC0980EACA.html?hWord=N4IghgNiBcIApgE4BcB2BTRBlArgBzwHsV0ATEAXyA)
* [MITRE ATT&CK T1553.006: Code Signing Policy Modification](https://attack.mitre.org/techniques/T1553/006/)
* [MITRE ATT&CK T1554: Compromise Host Software Binary](https://attack.mitre.org/techniques/T1554/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 51](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
