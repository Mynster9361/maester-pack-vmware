6.3.1 (L1) Host iSCSI client, if enabled, must employ bidirectional/mutual CHAP authentication

CHAP authenticates iSCSI connections. With bidirectional (mutual) CHAP, the host checks the storage array as well as the array checking the host.

#### Rationale

Without CHAP, any system on the storage network can connect to the iSCSI targets. With only one-way CHAP, the host could connect to a fake target.

#### Impact

The storage array must be set up with the same CHAP names and secrets, and connections drop until both sides match.

#### Remediation action

In the vSphere Client: host > **Configure** > **Storage Adapters** > the iSCSI adapter > **Properties** > **Authentication** > **Edit**, and choose **Use bidirectional CHAP**. Set the same secrets on the storage array.

>Note: This test reads the authentication of every iSCSI adapter on the ESXi hosts in scope and passes when each one requires CHAP and mutual CHAP. Hosts without iSCSI adapters pass.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-AC65D747-728F-4109-96DD-49B433E2F266.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-AC65D747-728F-4109-96DD-49B433E2F266.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-2F1E64DB-20BB-4D18-A083-8E65FE380899.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.storage.doc/GUID-2F1E64DB-20BB-4D18-A083-8E65FE380899.html)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 182](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
