8.3 (L1) VMware Tools should configure automatic upgrades as appropriate for the environment

A VM's Tools upgrade policy is Manual or Upgrade at power cycle (`upgradeAtPowerCycle`).

#### Rationale

The policy should match how your organisation tests and rolls out changes, so Tools gets upgraded on purpose.

#### Impact

With upgrade at power cycle, a restart of the VM can also upgrade Tools.

#### Remediation action

```powershell
$spec = New-Object VMware.Vim.VirtualMachineConfigSpec
$spec.Tools = New-Object VMware.Vim.ToolsConfigInfo
$spec.Tools.ToolsUpgradePolicy = 'upgradeAtPowerCycle'   # or manual
Get-VM <vm> | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }
```

Set `UpgradePolicy` for this test in `TestSettings` to check it.

>Note: This test reads the VMware Tools upgrade policy of every virtual machine in scope. With the `UpgradePolicy` test parameter it passes VMs that use that policy; without it, it lists the policies for a review.

#### Related links

* [https://knowledge.broadcom.com/external/article/392913](https://knowledge.broadcom.com/external/article/392913)
* [https://knowledge.broadcom.com/external/article/413891](https://knowledge.broadcom.com/external/article/413891)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1068: Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 281](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
