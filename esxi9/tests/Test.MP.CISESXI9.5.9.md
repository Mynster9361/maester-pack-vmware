5.9 (L1) Host must restrict access to a default or native VLAN on standard virtual switches

Physical switches carry untagged traffic on a native VLAN, by default VLAN 1. A port group that uses the native VLAN mixes its VMs with that untagged traffic.

#### Rationale

Traffic on the native VLAN is easy to reach from other parts of the network and is used in VLAN hopping attacks.

#### Impact

VMs on a port group that moves to another VLAN need that VLAN on the physical switch ports.

#### Remediation action

```powershell
Get-VirtualPortGroup -Standard -Name 'VM Network' | Set-VirtualPortGroup -VLanId 20
```

Use a VLAN that is not the native VLAN of your physical switches.

>Note: This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses the native VLAN (default 1; set `NativeVlanId` in `TestSettings`).

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-3A9D9911-3632-4B81-9D2E-A2F9F2D01180.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-3A9D9911-3632-4B81-9D2E-A2F9F2D01180.html)
* [MITRE ATT&CK T1599: Network Boundary Bridging](https://attack.mitre.org/techniques/T1599/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 167](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
