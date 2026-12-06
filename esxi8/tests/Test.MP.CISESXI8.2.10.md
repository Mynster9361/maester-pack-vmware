2.10 (L1) Host must restrict inter-VM transparent page sharing

Transparent page sharing (TPS) lets ESXi store identical memory pages of VMs once. `Mem.ShareForceSalting` decides whether pages are shared between VMs: 2 shares them only within a VM, unless VMs are given the same salt on purpose.

#### Rationale

Research has shown that sharing pages between VMs can leak information from one VM to another. Salting keeps each VM's pages apart.

#### Impact

Hosts that relied on sharing between VMs to save memory use more memory.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Mem.ShareForceSalting' | Set-AdvancedSetting -Value 2 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Mem.ShareForceSalting` and set it to `2`.

>Note: This test reads the advanced setting `Mem.ShareForceSalting` on every ESXi host in scope and passes when it is 2.

#### Related links

* [https://kb.vmware.com/s/article/2097593](https://kb.vmware.com/s/article/2097593)
* [https://blogs.vmware.com/vsphere/2015/01/assess-the-performance-impact-of-the-security-change-in-transparent-page-sharing-behaviour.html](https://blogs.vmware.com/vsphere/2015/01/assess-the-performance-impact-of-the-security-change-in-transparent-page-sharing-behaviour.html)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 65](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
