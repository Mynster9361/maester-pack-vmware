3.19 (L1) Host must have an accurate Exception Users list

Exception users keep their permissions on the host when lockdown mode is on. They are meant for service accounts, such as backup or monitoring tools, that must reach the host directly.

#### Rationale

Every exception user is a way around lockdown mode. The list should hold only the service accounts you approved.

#### Impact

A tool whose account is removed from the list cannot reach the host directly while lockdown mode is on.

#### Remediation action

In the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Exception Users**, and remove the users you have not approved. List the approved ones in `CISESXI8.ExceptionUsers`.

>Note: This test reads the lockdown mode exception users of every ESXi host in scope and passes when each one is listed in the `CISESXI8.ExceptionUsers` setting (empty by default, so any exception user fails until it is approved).

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6CD8C2E3-7925-4706-8271-F42F2BCFF95D.html?hWord=N4IghgNiBcIQ9gYwNYBN4HcB2ACAtvKgKYgC+QA](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6CD8C2E3-7925-4706-8271-F42F2BCFF95D.html?hWord=N4IghgNiBcIQ9gYwNYBN4HcB2ACAtvKgKYgC+QA)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1098: Account Manipulation](https://attack.mitre.org/techniques/T1098/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 108](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
