6.3.2 (L1) Host iSCSI client, if enabled, must employ unique CHAP authentication secrets

Each iSCSI adapter should have its own CHAP secrets, different from those of other hosts and adapters.

#### Rationale

When many hosts share one secret, finding it on one host gives access from all of them.

#### Impact

Changing a secret needs the same change on the storage array.

#### Audit procedure

The secrets cannot be read back from a host. Check in your password vault or storage array that every iSCSI adapter (listed below) has CHAP secrets of its own.

#### Remediation action

Give each iSCSI adapter its own CHAP secrets, and set them on the storage array.

>Note: CHAP secrets cannot be read back from a host. This test lists every iSCSI adapter that uses CHAP for a review, and passes when none does.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-AC65D747-728F-4109-96DD-49B433E2F266.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-AC65D747-728F-4109-96DD-49B433E2F266.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-2F1E64DB-20BB-4D18-A083-8E65FE380899.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-2F1E64DB-20BB-4D18-A083-8E65FE380899.html)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [MITRE ATT&CK T1110: Brute Force](https://attack.mitre.org/techniques/T1110/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 185](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
