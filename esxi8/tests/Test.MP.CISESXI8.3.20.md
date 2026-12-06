3.20 (L1) Host must enable lockdown mode

Lockdown mode makes a host managed by vCenter Server accept changes only through vCenter Server. In normal lockdown mode the console (DCUI) still works for the users in `DCUI.Access`.

#### Rationale

With lockdown mode, an attacker cannot use local accounts or a direct API connection to the host; every change goes through vCenter Server, with its permissions and logging.

#### Impact

Direct connections to the host (the Host Client, PowerCLI, SSH with local accounts) stop working, except for exception users (3.19). Lockdown mode needs vCenter Server.

#### Remediation action

```powershell
(Get-VMHost <host> | Get-View).EnterLockdownMode()
```

Or in the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Normal**.

>Note: This test reads the lockdown mode of every ESXi host in scope and passes when it is Normal or Strict. Lockdown mode needs vCenter Server.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-88B24613-E8F9-40D2-B838-225F5FF480FF.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-88B24613-E8F9-40D2-B838-225F5FF480FF.html)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1021: Remote Services](https://attack.mitre.org/techniques/T1021/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 110](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
