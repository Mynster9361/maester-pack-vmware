6.1.1 (L1) Host CIM services, if enabled, must limit access

When the CIM server is enabled, hardware monitoring tools sign in to it. They need only an account with the CIM privileges, not an administrator.

#### Rationale

A monitoring tool that signs in as root or another administrator puts a full-control password into another system.

#### Impact

None expected once the tool uses its own account.

#### Audit procedure

Check which accounts your hardware monitoring tools use to connect to the host over CIM, and that each has a role with only the CIM privileges.

#### Remediation action

Create a local account for the monitoring tool, give it a role with only **Host.Config.SystemManagement** and **Host.CIM.CIMInteraction** (Host > CIM > CIM interaction), and configure the tool to use it. Or turn CIM off (recommendation 3.5).

>Note: This test reads `esxcli system wbem get` on every ESXi host in scope. It passes a host where CIM (WBEM) is disabled and asks for a review of the accounts that can use it where it is enabled.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-645EBD81-CF86-44D7-BE77-224EF963D145.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-645EBD81-CF86-44D7-BE77-224EF963D145.html)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 174](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
