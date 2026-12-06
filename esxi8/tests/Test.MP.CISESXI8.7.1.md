7.1 (L2) Virtual machines must enable Secure Boot

UEFI Secure Boot for a VM makes its virtual firmware check the signatures of the guest's boot loader and kernel, as on a physical machine.

#### Rationale

Secure Boot stops boot kits and changed boot loaders inside the guest.

#### Impact

The VM must use EFI firmware, and its guest operating system and drivers must support Secure Boot. Switching a VM from BIOS to EFI usually means reinstalling or converting the guest.

#### Remediation action

Power off the VM, then:

```powershell
$vm = Get-VM <vm>
$spec = New-Object VMware.Vim.VirtualMachineConfigSpec
$spec.BootOptions = New-Object VMware.Vim.VirtualMachineBootOptions
$spec.BootOptions.EfiSecureBootEnabled = $true
$vm.ExtensionData.ReconfigVM($spec)
```

Or in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Boot Options** > **Secure Boot**.

>Note: This test reads the firmware and boot options of every virtual machine in scope and passes when Secure Boot is enabled.

#### Related links

* [MITRE ATT&CK T1542.003: Bootkit](https://attack.mitre.org/techniques/T1542/003/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 217](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
