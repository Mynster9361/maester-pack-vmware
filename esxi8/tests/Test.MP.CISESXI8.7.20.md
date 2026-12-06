7.20 (L1) Virtual machines must limit access through the "dvfilter" network API

A dvFilter on a VM's network adapter (`ethernet*.filter*.name`) sends its traffic through a filter, such as a security appliance.

#### Rationale

A filter you don't know about could inspect or change the VM's traffic.

#### Impact

Don't remove filters that an approved security product uses.

#### Audit procedure

For each VM listed below, check that every `ethernet<n>.filter<n>.name` entry belongs to a security product you have approved.

#### Remediation action

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Remove the `ethernet<n>.filter<n>.name` entries that no approved product uses.

>Note: This test reads the `ethernet*.filter*.name` settings of every virtual machine in scope. It passes VMs without a dvFilter and asks for a review of VMs with one.

#### Related links

* [http://kb.vmware.com/kb/1714](http://kb.vmware.com/kb/1714)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-CD0783C9-1734-4B9A-B821-ED17A77B0206.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-CD0783C9-1734-4B9A-B821-ED17A77B0206.html)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 255](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
