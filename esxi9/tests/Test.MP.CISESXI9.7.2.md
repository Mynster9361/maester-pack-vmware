7.2 (L1) Virtual machines must require encryption for vMotion

Encrypted vMotion encrypts a VM's memory while it moves to another host. Its setting is Disabled, Opportunistic (the default: encrypt when both hosts support it) or Required.

#### Rationale

A VM's memory holds its data and secrets. Required makes sure it never crosses the network unencrypted.

#### Impact

A VM set to Required cannot move to a host that does not support encrypted vMotion.

#### Remediation action

```powershell
$spec = New-Object VMware.Vim.VirtualMachineConfigSpec
$spec.MigrateEncryption = 'required'
Get-VM | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }
```

Or in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Encryption** > **Encrypted vMotion** > **Required**.

>Note: This test reads the encrypted vMotion setting of every virtual machine in scope and passes when it is Required (the default is Opportunistic).

#### Related links

* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 216](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
