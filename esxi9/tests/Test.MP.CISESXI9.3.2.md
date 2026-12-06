3.2 (L1) Host must deactivate the ESXi shell

The ESXi Shell gives a local shell on the host, from the console (DCUI).

#### Rationale

The shell has full control of the host and bypasses the logging of the vSphere API. Keeping it stopped unless it is needed reduces what someone at the console can do.

#### Impact

Start the shell for troubleshooting and stop it afterwards (recommendation 3.9 can stop it automatically).

#### Remediation action

```powershell
$service = Get-VMHost | Get-VMHostService | Where-Object Key -eq 'TSM'
$service | Set-VMHostService -Policy Off -Confirm:$false
$service | Stop-VMHostService -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Services** > **ESXi Shell**: **Stop**, then **Edit Startup Policy** > **Start and stop manually**.

>Note: This test reads the ESXi Shell service (`TSM`) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-B5144CE9-F8BB-494D-8F5D-0D5621D65DAE.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-B5144CE9-F8BB-494D-8F5D-0D5621D65DAE.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-DFA67697-232E-4F7D-860F-96C0819570A8.html?hWord=N4IghgNiBcIKIDswCMIFMAEBBAxjtAzgRgC4D2pAFpnAMoAaAlhrdRFAL5A](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-DFA67697-232E-4F7D-860F-96C0819570A8.html?hWord=N4IghgNiBcIKIDswCMIFMAEBBAxjtAzgRgC4D2pAFpnAMoAaAlhrdRFAL5A)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [MITRE ATT&CK T1059.004: Unix Shell](https://attack.mitre.org/techniques/T1059/004/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 71](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
