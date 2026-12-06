8.7 (L1) VMware Tools must deactivate GlobalConf unless required

GlobalConf lets VMware Tools take its configuration from a file in the Guest Store, managed centrally from the host. `[globalconf] enabled` in tools.conf turns it on or off.

#### Rationale

GlobalConf is a way to change the guest's Tools configuration from outside. Turn it off unless you manage Tools that way.

#### Impact

Central management of Tools configuration through the Guest Store stops for that guest.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get globalconf enabled` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `false`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set globalconf enabled false` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[globalconf]
enabled = false
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1675: ESXi Administration Command](https://attack.mitre.org/techniques/T1675/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 289](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
