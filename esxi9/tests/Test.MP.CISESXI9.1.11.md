1.11 (L2) Host hardware must secure unused external hardware ports

Servers have external ports (USB, serial, SD card slots and similar) that are rarely needed once a host is installed.

#### Rationale

An unused port is a way to boot other media, connect a keyboard or copy data for someone with physical access to the server.

#### Impact

A port you disable cannot be used for installation, recovery or a USB license dongle until it is enabled again.

#### Audit procedure

For each server, check in the firmware setup or management controller which external ports (front and rear USB, serial, SD card) are enabled, and that each one has a purpose.

#### Remediation action

In the server's firmware setup or management controller, disable the external ports you don't use. Keep the ones you need, and protect the firmware setup with a password.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. External ports (USB, SD card, serial, ...) are enabled or disabled in the server firmware, which vCenter Server cannot read.

#### Related links

* [https://techdocs.broadcom.com/us/en/vmware-cis/vsphere/vsphere/8-0/vsphere-security/securing-esxi-hosts/general-security-recommendations/pci-pcie-devices-and-esxi.html](https://techdocs.broadcom.com/us/en/vmware-cis/vsphere/vsphere/8-0/vsphere-security/securing-esxi-hosts/general-security-recommendations/pci-pcie-devices-and-esxi.html)
* [https://knowledge.broadcom.com/external/article/323377/configuring-usb-hidccid-passthrough-to-e.html](https://knowledge.broadcom.com/external/article/323377/configuring-usb-hidccid-passthrough-to-e.html)
* [MITRE ATT&CK T1200: Hardware Additions](https://attack.mitre.org/techniques/T1200/)
* [MITRE ATT&CK T1091: Replication Through Removable Media](https://attack.mitre.org/techniques/T1091/)
* [MITRE ATT&CK T1052: Exfiltration Over Physical Medium](https://attack.mitre.org/techniques/T1052/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 38](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
