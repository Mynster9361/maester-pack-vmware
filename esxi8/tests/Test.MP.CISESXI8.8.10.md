8.10 (L1) VMware Tools must deactivate Guest Store Upgrade operations unless required

Guest Store upgrade lets VMware Tools upgrade itself from the Guest Store on the host. `[gueststoreupgrade] policy` off turns it off.

#### Rationale

Tools upgrades should come through your normal change process, not from the host on their own.

#### Impact

Tools is upgraded through your other upgrade process.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get gueststoreupgrade policy` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `off`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set gueststoreupgrade policy off` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[gueststoreupgrade]
policy = off
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1675: ESXi Administration Command](https://attack.mitre.org/techniques/T1675/)
* [MITRE ATT&CK T1105: Ingress Tool Transfer](https://attack.mitre.org/techniques/T1105/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 295](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
