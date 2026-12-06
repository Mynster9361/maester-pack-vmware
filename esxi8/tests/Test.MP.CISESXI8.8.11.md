8.11 (L2) VMware Tools must deactivate Service Discovery unless required

Service Discovery makes VMware Tools collect the guest's services, processes and network connections for VMware Aria Operations. `[servicediscovery] disabled` turns it off.

#### Rationale

The data shows how the guest is connected to other systems, which is useful to an attacker too.

#### Impact

Aria Operations service discovery no longer sees this guest.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get servicediscovery disabled` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `true`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set servicediscovery disabled true` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[servicediscovery]
disabled = true
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1007: System Service Discovery](https://attack.mitre.org/techniques/T1007/)
* [MITRE ATT&CK T1046: Network Service Discovery](https://attack.mitre.org/techniques/T1046/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 297](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
