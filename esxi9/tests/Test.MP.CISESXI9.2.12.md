2.12 (L2) Host must enable volatile key destruction

`Mem.MemEagerZero` makes ESXi zero a VM's memory pages as soon as the VM releases them, instead of when another VM needs them.

#### Rationale

Pages that are not cleared hold data, including keys, after a VM powers off. Zeroing them early leaves nothing to recover from the host's memory.

#### Impact

Powering off a VM and freeing its memory take a little longer.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Mem.MemEagerZero' | Set-AdvancedSetting -Value 1 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Mem.MemEagerZero` and set it to `1`.

>Note: This test reads the advanced setting `Mem.MemEagerZero` on every ESXi host in scope and passes when it is 1.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [MITRE ATT&CK T1005: Data from Local System](https://attack.mitre.org/techniques/T1005/)
* [MITRE ATT&CK T1552: Unsecured Credentials](https://attack.mitre.org/techniques/T1552/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 66](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
