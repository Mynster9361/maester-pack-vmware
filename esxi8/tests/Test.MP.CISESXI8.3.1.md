3.1 (L1) Host should deactivate SSH

The SSH service gives a shell on the host over the network.

#### Rationale

SSH is a common way into ESXi for attackers who have a password, and the shell has full control of the host. Running it only when needed, for troubleshooting, reduces that exposure.

#### Impact

Tools and scripts that use SSH stop working while it is stopped. Start it for a task and stop it afterwards (recommendation 3.9 can stop it automatically).

#### Remediation action

```powershell
$service = Get-VMHost | Get-VMHostService | Where-Object Key -eq 'TSM-SSH'
$service | Set-VMHostService -Policy Off -Confirm:$false
$service | Stop-VMHostService -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Services** > **SSH**: **Stop**, then **Edit Startup Policy** > **Start and stop manually**.

>Note: This test reads the SSH service (`TSM-SSH`) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-12E27BF3-3769-4665-8769-DA76C2BC9FFE.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-12E27BF3-3769-4665-8769-DA76C2BC9FFE.html)
* [MITRE ATT&CK T1021.004: SSH](https://attack.mitre.org/techniques/T1021/004/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 72](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
