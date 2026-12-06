8.15 (L2) VMware Tools must deactivate Guest Operations unless required

Guest Operations let someone with rights in vCenter Server run programs and copy files in a guest through VMware Tools, with the guest's credentials. `[guestoperations] disabled` turns them off.

#### Rationale

Guest Operations are a way from vCenter Server into every guest, used in attacks that start on the hypervisor (ESXi administration commands).

#### Impact

Tools that use Guest Operations, such as some backup or management products, stop working for that guest.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get guestoperations disabled` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `true`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set guestoperations disabled true` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[guestoperations]
disabled = true
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1675: ESXi Administration Command](https://attack.mitre.org/techniques/T1675/)
* [MITRE ATT&CK T1059: Command and Scripting Interpreter](https://attack.mitre.org/techniques/T1059/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 304](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
