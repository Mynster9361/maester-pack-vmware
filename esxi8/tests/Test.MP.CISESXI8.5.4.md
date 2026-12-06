5.4 (L1) Host must filter Bridge Protocol Data Unit (BPDU) packets

`Net.BlockGuestBPDU` makes the host drop Bridge Protocol Data Unit (BPDU) frames that VMs send.

#### Rationale

A VM that sends BPDUs can make the physical switch disable the port (BPDU guard), cutting off every VM on that uplink, or change the spanning tree.

#### Impact

VMs that need to send BPDUs, such as virtual bridges, cannot.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Net.BlockGuestBPDU' | Set-AdvancedSetting -Value 1 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Net.BlockGuestBPDU` and set it to `1`.

>Note: This test reads the advanced setting `Net.BlockGuestBPDU` on every ESXi host in scope and passes when it is 1.

#### Related links

* [MITRE ATT&CK T1498: Network Denial of Service](https://attack.mitre.org/techniques/T1498/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 156](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
