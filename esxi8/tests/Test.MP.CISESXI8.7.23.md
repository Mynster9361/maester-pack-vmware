7.23 (L1) Virtual machines must restrict sharing of memory pages with other VMs

`sched.mem.pshare.salt` sets a VM's salt for transparent page sharing. VMs with the same salt share memory pages with each other.

#### Rationale

Pages shared between VMs can leak information from one VM to another (see recommendation 2.10). A salt should not be shared between VMs that should be kept apart.

#### Impact

VMs that no longer share pages use more memory.

#### Remediation action

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Remove `sched.mem.pshare.salt`, or give the VM a value of its own. The change takes effect when the VM is powered off and on again.

>Note: This test reads `sched.mem.pshare.salt` of every virtual machine in scope and fails VMs that share a salt with another VM. Recommendation 2.10 checks that hosts restrict page sharing.

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 262](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
