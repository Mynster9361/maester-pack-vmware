3.21 (L2) Host should enable strict lockdown mode

Strict lockdown mode works like normal lockdown mode, and also stops the console (DCUI) service.

#### Rationale

With strict lockdown mode, the only way to manage the host is vCenter Server, so the console cannot be used to get around it.

#### Impact

If vCenter Server cannot reach the host, only exception users can manage it, and recovery may need a reinstall. Make sure exception users (3.19) are set up first.

#### Remediation action

In the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Strict**.

>Note: This test reads the lockdown mode of every ESXi host in scope and passes when it is Strict.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-88B24613-E8F9-40D2-B838-225F5FF480FF.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-88B24613-E8F9-40D2-B838-225F5FF480FF.html)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1021: Remote Services](https://attack.mitre.org/techniques/T1021/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 112](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
