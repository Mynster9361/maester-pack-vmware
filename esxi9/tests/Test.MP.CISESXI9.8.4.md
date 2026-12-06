8.4 (L2) VMware Tools on deployed virtual machines must prevent being recustomized

Guest customization lets vCenter Server change a deployed VM's identity, network and passwords through VMware Tools. `[deployPkg] enable-customization` in tools.conf turns it off for a guest.

#### Rationale

On a VM that is already deployed, customization is a way to change the guest from outside, for example to reset its password.

#### Impact

Leave it on for templates and VMs that are still being deployed.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get deployPkg enable-customization` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `false`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set deployPkg enable-customization false` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[deployPkg]
enable-customization = false
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf, `[deployPkg] enable-customization`), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1675: ESXi Administration Command](https://attack.mitre.org/techniques/T1675/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 282](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
