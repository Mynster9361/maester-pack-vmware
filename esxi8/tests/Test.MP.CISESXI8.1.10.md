1.10 (L2) Host hardware must enable Intel SGX, if available

Intel Software Guard Extensions (SGX) lets an application in a VM keep code and data in an enclave that even the hypervisor cannot read. It must be enabled in the server firmware first.

#### Rationale

Enabling SGX in the firmware lets workloads that need enclaves use them on this host.

#### Impact

A VM with vSGX cannot use vMotion, snapshots or Fault Tolerance. Enabling it in the firmware alone changes nothing for other VMs.

#### Audit procedure

For each Intel host whose processor supports SGX, check in the firmware setup or the management controller that SGX is enabled. Hosts with other processors don't apply.

#### Remediation action

Put the host in maintenance mode, reboot into the firmware setup, enable SGX (with the memory size the workloads need), save and reboot.

>Note: SGX is a firmware setting that the vSphere API does not report. This test passes hosts that do not have Intel processors and asks for a review of Intel hosts.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-72D1F8FA-391C-41E2-83E0-32C5B062145D.html?hWord=N4IghgNiBcIJIDsAuBTCACAygcQBogF8g](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-72D1F8FA-391C-41E2-83E0-32C5B062145D.html?hWord=N4IghgNiBcIJIDsAuBTCACAygcQBogF8g)
* [MITRE ATT&CK T1003: OS Credential Dumping](https://attack.mitre.org/techniques/T1003/)
* [MITRE ATT&CK T1005: Data from Local System](https://attack.mitre.org/techniques/T1005/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 38](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
