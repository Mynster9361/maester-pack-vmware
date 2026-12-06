7.3 (L1) Virtual machines must require encryption for Fault Tolerance

Encrypted Fault Tolerance encrypts the traffic between a fault tolerant VM and its secondary copy on another host.

#### Rationale

The FT logging traffic carries the VM's memory and state. Required makes sure it is always encrypted.

#### Impact

Only VMs that use Fault Tolerance are affected.

#### Remediation action

```powershell
$spec = New-Object VMware.Vim.VirtualMachineConfigSpec
$spec.FtEncryptionMode = 'ftEncryptionRequired'
Get-VM | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }
```

Or in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Encryption** > **Encrypted FT** > **Required**.

>Note: This test reads the Fault Tolerance encryption mode of every virtual machine in scope and passes when it is Required (the default is Opportunistic).

#### Related links

* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 221](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
