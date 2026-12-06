5.5 (L2) Host should deactivate virtual hardware management network interfaces

Some servers present the management controller to ESXi as a USB network interface (vusb0), used for vendor tools and Redfish.

#### Rationale

The interface connects the management controller and the hypervisor directly, outside the firewalls between their networks.

#### Impact

Vendor tools that use the interface stop working.

#### Audit procedure

On each host, list the network interfaces with `esxcli network nic list` and `esxcli network ip interface list` (the VMkernel interfaces are listed below), and check that none is used for the management controller unless you need it.

#### Remediation action

Turn off the internal network with `Net.BMCNetworkEnable` (recommendation 1.12), or disable the host interface in the management controller.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Check that no VMkernel interface or NIC is used for hardware management (for example the vusb0 Redfish host interface), unless it is required. The VMkernel interfaces of each host are listed below.

#### Related links

* [MITRE ATT&CK T1599: Network Boundary Bridging](https://attack.mitre.org/techniques/T1599/)
* [MITRE ATT&CK T1133: External Remote Services](https://attack.mitre.org/techniques/T1133/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 159](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
