6.2.1 (L1) Host must isolate storage communications

Storage traffic (iSCSI, NFS, NVMe over TCP, Fibre Channel) should run on networks of its own, apart from VM and management traffic.

#### Rationale

Storage traffic is often not encrypted. On a shared network it can be read or changed by other systems.

#### Impact

Separating storage traffic needs network changes and planning.

#### Audit procedure

Check, with your network and storage teams, that each host's storage traffic runs on a dedicated VLAN, network or Fibre Channel zone. How to check this depends on your storage and network products.

#### Remediation action

Put storage traffic on dedicated VLANs or physical networks, or use Fibre Channel zoning, so that only the hosts and storage arrays can reach it.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Storage network segregation is designed in the physical and virtual network, and checking it depends on the SAN product.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.storage.doc/GUID-6029358F-8EE8-4143-9BB0-16ABB3CA0FE3.html](https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.storage.doc/GUID-6029358F-8EE8-4143-9BB0-16ABB3CA0FE3.html)
* [https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.security.doc/GUID-BFE9046A-2278-4026-809A-ED8F9D8FDACE.html](https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.security.doc/GUID-BFE9046A-2278-4026-809A-ED8F9D8FDACE.html)
* [https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.storage.doc/GUID-39A4551F-4B03-43A6-BEDF-FAB1528C070D.html](https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.storage.doc/GUID-39A4551F-4B03-43A6-BEDF-FAB1528C070D.html)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 177](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
