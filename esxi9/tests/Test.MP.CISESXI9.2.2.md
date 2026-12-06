2.2 (L1) Host must have all software updates installed

Broadcom publishes ESXi patches and updates that fix security vulnerabilities. A host is up to date when its build is the newest one for its release, or the newest your organisation has approved.

#### Rationale

Most attacks on ESXi use vulnerabilities that a patch already fixes. Keeping hosts on a current build closes them.

#### Impact

Patching needs a maintenance window. Hosts in a cluster can be patched one at a time while their VMs move to other hosts.

#### Audit procedure

Compare the build of each host (listed below) with the newest patch for its release in the Broadcom release notes, or set `CISESXI9.MinimumBuild` to the build your organisation has approved so the test checks it.

#### Remediation action

Patch the hosts with vSphere Lifecycle Manager (through vCenter Server), or with `esxcli software profile update` on a standalone host. Then set `CISESXI9.MinimumBuild` to the build of your new baseline.

>Note: With the `CISESXI9.MinimumBuild` setting, this test passes hosts whose build is that build or later. Without it, the test lists the version and build of each host for a manual review.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-lifecycle-manager/GUID-74295A37-E8BB-4EB9-BFBA-47B78F0C570D.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-lifecycle-manager/GUID-74295A37-E8BB-4EB9-BFBA-47B78F0C570D.html)
* [https://kb.vmware.com/s/article/52477](https://kb.vmware.com/s/article/52477)
* [MITRE ATT&CK T1190: Exploit Public-Facing Application](https://attack.mitre.org/techniques/T1190/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1068: Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 45](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
