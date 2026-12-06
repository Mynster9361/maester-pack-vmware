7.13 (L1) Virtual machines must remove unnecessary serial port devices

A serial port connects a VM to a host device, a file, a named pipe or the network.

#### Rationale

Serial ports can carry data out of a VM, or to other VMs and the network, past the usual controls.

#### Impact

Workloads that use a serial port (for example a serial console to the network) lose it.

#### Remediation action

Power off the VM and remove the serial port in the vSphere Client: VM > **Edit Settings** > **Serial port** > **Remove**.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a serial port. Remove the device, or exclude a VM that needs it with the `CISESXI8.VmFilter` setting.

#### Related links

* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 241](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
