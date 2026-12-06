8.8 (L2) VMware Tools must deactivate ContainerInfo unless required

ContainerInfo makes VMware Tools collect a list of the containers running in the guest and report it to vCenter Server. `[containerinfo] poll-interval` 0 turns it off.

#### Rationale

The list tells anyone who can read the VM's properties what runs inside it.

#### Impact

vCenter Server no longer shows the guest's containers.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get containerinfo poll-interval` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `0`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set containerinfo poll-interval 0` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[containerinfo]
poll-interval = 0
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [MITRE ATT&CK T1613: Container and Resource Discovery](https://attack.mitre.org/techniques/T1613/)
* [MITRE ATT&CK T1082: System Information Discovery](https://attack.mitre.org/techniques/T1082/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 290](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
