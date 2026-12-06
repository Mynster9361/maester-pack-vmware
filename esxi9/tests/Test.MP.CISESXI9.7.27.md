7.27 (L1) Virtual machines must limit the size of diagnostic logs

`log.rotateSize` is the size, in bytes, at which a VM starts a new vmware.log file.

#### Rationale

Without a size limit, one log can grow until it fills the datastore.

#### Impact

Logs rotate more often.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'log.rotateSize' -Value '1024000' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `log.rotateSize` to `1024000`. The change takes effect when the VM is powered off and on again.

>Note: This test reads `log.rotateSize` of every virtual machine in scope and passes when it is set to 1024000 bytes or less. A VM that does not set it fails.

#### Related links

* [http://kb.vmware.com/kb/8182749](http://kb.vmware.com/kb/8182749)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.monitoring.doc/GUID-2DD66869-52C7-42C5-8F5B-145EBD26BBA1.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.monitoring.doc/GUID-2DD66869-52C7-42C5-8F5B-145EBD26BBA1.html)
* [MITRE ATT&CK T1499: Endpoint Denial of Service](https://attack.mitre.org/techniques/T1499/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 269](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
