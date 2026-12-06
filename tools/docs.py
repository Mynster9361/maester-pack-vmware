"""The text of each test's guide (Test.<ID>.md), written for this project.

The CIS benchmarks' own text (description, rationale, impact, audit and remediation) is not reproduced: CIS does not
allow its benchmarks to be published on other sites. Each guide names the recommendation (number, title, level,
page) and explains it in our own words. Write new text here in your own words too.

Each entry:
  d  what the setting or control is (the guide's opening paragraph)
  r  why it matters (Rationale)
  i  what changing it can affect (Impact)
  f  how to fix it (Remediation action), in Markdown. Leave it out where checks.py can generate it from the check.
  a  how to check it by hand (Audit procedure), for the tests that ask for a manual review
`__CODE__` becomes the pack's code.
"""

HOST_UI = 'In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for '
VM_UI = 'In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**).'
GUEST_FIX = ('Set it in each guest\'s VMware Tools configuration, with `vmware-toolbox-cmd config set {section} {key} {value}` '
             '(`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` '
             'for many guests at once:\n\n```ini\n[{section}]\n{key} = {value}\n```\n\nRestart the VMware Tools service for '
             'the change to take effect.')
GUEST_AUDIT = ('In each guest operating system, run `vmware-toolbox-cmd config get {section} {key}` (`VMwareToolboxCmd.exe` on '
               'Windows) and check that it returns `{value}`. A key that is not set uses the VMware Tools default.')
BMC_AUDIT = ('Sign in to the server\'s management controller (iDRAC, iLO, XClarity, CIMC or similar) or use the vendor\'s '
             'management tooling, and check the settings below for every host. `esxcli hardware ipmi bmc get` on the host '
             'shows the controller\'s address.')


def guest(section, key, value):
    return dict(f=GUEST_FIX.format(section=section, key=key, value=value), a=GUEST_AUDIT.format(section=section, key=key, value=value))


DOCS = {
    # ------------------------------------------------------------------ 1 Hardware
    '1.1': dict(
        d='The firmware of the server and its components (BIOS/UEFI, management controller, network and storage adapters, disks, TPM) runs below ESXi and is trusted by it. Firmware is patched like any other software, and it should come from the hardware vendor.',
        r='Old firmware has known vulnerabilities that ESXi cannot protect against, and an attacker who changes firmware can survive a reinstall of the hypervisor. Firmware the vendor signed and still supports is the baseline for a trustworthy host.',
        i='Firmware updates usually need a maintenance window and a reboot. Update firmware together with the ESXi drivers the VMware Compatibility Guide pairs with it.',
        f='1. Check each server model in the VMware Compatibility Guide for the firmware and driver versions supported with your ESXi release.\n2. Download firmware only from the hardware vendor, and prefer the vendor\'s update tooling (for example a vSphere Lifecycle Manager hardware support manager, iDRAC, iLO or XClarity).\n3. Put the host in maintenance mode, apply the update, reboot, and check the versions again.',
        a='List the firmware versions of every host (the vendor\'s management controller or a vSphere Lifecycle Manager hardware support manager shows them all) and compare them with the versions your hardware vendor currently supports for your ESXi release. The table below shows each host\'s model and BIOS version as a starting point.'),
    '1.2': dict(
        d='UEFI Secure Boot makes the server\'s firmware check the signature of the boot loader before it runs it. ESXi then checks every module and VIB it loads, so the chain of trust starts in the firmware.',
        r='Without Secure Boot, an attacker with access to the boot disk can replace the boot loader or kernel with a modified one that hides from ESXi. Secure Boot stops unsigned boot code from running.',
        i='Turning Secure Boot on for an installed host can stop it from booting when an unsigned VIB is installed. Check first with `/usr/lib/vmware/secureboot/bin/secureBoot.py -c` on the host.',
        f='1. On the host, check that it can boot with Secure Boot: `/usr/lib/vmware/secureboot/bin/secureBoot.py -c`.\n2. Put the host in maintenance mode and reboot it into the server\'s firmware setup.\n3. Set the boot mode to UEFI and enable Secure Boot, save and reboot.',
        a='In the ESXi Shell or over SSH, run `/usr/lib/vmware/secureboot/bin/secureBoot.py -s`: it returns `Enabled` when the server booted ESXi with UEFI Secure Boot. Recommendation 2.3 checks that ESXi also requires it.'),
    '1.3': dict(
        d='Intel Trusted Execution Technology (TXT) measures the boot of the platform with the help of the TPM, so ESXi and vCenter Server can attest that a host started in a known state.',
        r='TXT gives a hardware root of trust for the boot process: a host whose firmware or boot code was changed no longer attests as trusted.',
        i='Some firmware updates or unclean shutdowns can trigger attestation alarms in vCenter Server until the host is restarted or the firmware is updated.',
        f='Put the host in maintenance mode, reboot into the firmware setup, enable the TPM and Intel TXT (sometimes called Trusted Execution or DRTM), save and reboot. Check again with `esxcli hardware trustedboot get`.'),
    '1.4': dict(
        d='A TPM 2.0 chip stores keys and boot measurements in hardware. ESXi uses it to seal the host\'s configuration encryption keys and to report the boot measurements to vCenter Server.',
        r='Without a TPM, the keys that protect the host\'s configuration are stored with the configuration itself, and vCenter Server cannot attest how the host booted.',
        i='Enabling the TPM after installation needs a reboot. Back up the host\'s recovery key (`esxcli system settings encryption recovery list`) once the TPM is in use.',
        f='Put the host in maintenance mode, reboot into the firmware setup, enable the TPM in TPM 2.0 mode (with the hash algorithm SHA-256 where the setup offers a choice), save and reboot. Check again with `esxcli hardware trustedboot get`.'),
    '1.5': dict(
        d='The server\'s integrated management controller (iDRAC, iLO, XClarity, CIMC and others) gives full control of the hardware: power, console, virtual media and firmware. It runs its own operating system and network services.',
        r='Anyone who controls the management controller controls the host, whatever the ESXi settings say. Its unused services, default accounts and open network access are a direct way in.',
        i='Turning off a management feature or access method can break monitoring or tooling that uses it. Check what uses the controller before changing it.',
        f='Following the vendor\'s hardening guide: update its firmware, disable the services and access methods you don\'t use (for example IPMI over LAN, SSH, Redfish or virtual media), change default passwords, restrict access to a management network, and turn on its event logging.',
        a=BMC_AUDIT + '\n\n- Firmware is current and supported by the vendor.\n- Unused services and access methods are disabled.\n- No default accounts or passwords are in use.\n- It is reachable only from the management network or administrators\' workstations.\n- Web and API access use TLS.'),
    '1.6': dict(
        d='The management controller keeps its own clock, which it uses for its logs, certificates and sessions.',
        r='Logs with the wrong time cannot be matched with the host\'s and other systems\' logs during an investigation, and a wrong clock can make certificate checks fail.',
        i='None expected. The controller needs to reach the NTP servers on the network.',
        f='In the management controller\'s network or date and time settings, enable NTP and enter your organisation\'s NTP servers.',
        a=BMC_AUDIT + '\n\n- NTP (or another approved time source) is enabled.\n- It uses your organisation\'s time servers.\n- Its clock agrees with the host\'s.'),
    '1.7': dict(
        d='The management controller records hardware events and every sign-in and change made through it, in its own log.',
        r='Changes made through the management controller don\'t appear in ESXi\'s logs. Sending its log to your central log collector keeps a record that an attacker who takes over the controller cannot erase.',
        i='None expected. The controller needs network access to the log collector.',
        f='In the management controller\'s logging or alerting settings, enable remote syslog and enter your central log collector. Use TLS where the controller supports it.',
        a=BMC_AUDIT + '\n\n- Remote logging (syslog or the vendor\'s equivalent) is enabled.\n- It sends security, authentication and hardware events to your central log collector.'),
    '1.8': dict(
        d='The management controller has its own accounts, separate from ESXi\'s, and often supports directory sign-in, multi-factor authentication and lockout.',
        r='Default or shared accounts on a management controller are a well-known way in. Personal accounts, strong passwords, MFA and lockout make it as hard to sign in to as any other administrative system.',
        i='Tools that sign in to the controller with a shared or default account need their own account.',
        f='Change the default passwords, give each administrator a personal account (or use directory sign-in), remove unused accounts, enable MFA and lockout where supported, and give a monitoring tool an account with only the rights it needs.',
        a=BMC_AUDIT + '\n\n- No default accounts or passwords are in use.\n- Each administrator has a personal account, or sign-in goes through the directory.\n- Passwords are strong, and lockout and MFA are enabled where supported.\n- Service accounts have only the rights they need.'),
    '1.9': dict(
        d='AMD SEV-ES (Secure Encrypted Virtualization with Encrypted State) encrypts a VM\'s memory and CPU registers with keys the hypervisor cannot read. It must be enabled in the server firmware before a VM can use it.',
        r='SEV-ES protects the data of sensitive workloads from someone who controls the hypervisor or reads the host\'s memory.',
        i='A VM that uses SEV-ES gives up some features, such as vMotion and snapshots, and its guest operating system must support it. Enabling it in the firmware alone changes nothing for VMs that don\'t use it.',
        f='Put the host in maintenance mode, reboot into the firmware setup, enable SEV-ES (often under memory encryption) and set the number of encrypted guests, save and reboot.',
        a='For each AMD EPYC host, check in the firmware setup or the management controller that SEV-ES is enabled. Hosts with other processors don\'t apply.'),
    '1.10': dict(
        d='Intel Software Guard Extensions (SGX) lets an application in a VM keep code and data in an enclave that even the hypervisor cannot read. It must be enabled in the server firmware first.',
        r='Enabling SGX in the firmware lets workloads that need enclaves use them on this host.',
        i='A VM with vSGX cannot use vMotion, snapshots or Fault Tolerance. Enabling it in the firmware alone changes nothing for other VMs.',
        f='Put the host in maintenance mode, reboot into the firmware setup, enable SGX (with the memory size the workloads need), save and reboot.',
        a='For each Intel host whose processor supports SGX, check in the firmware setup or the management controller that SGX is enabled. Hosts with other processors don\'t apply.'),
    '1.11': dict(
        d='Servers have external ports (USB, serial, SD card slots and similar) that are rarely needed once a host is installed.',
        r='An unused port is a way to boot other media, connect a keyboard or copy data for someone with physical access to the server.',
        i='A port you disable cannot be used for installation, recovery or a USB license dongle until it is enabled again.',
        f='In the server\'s firmware setup or management controller, disable the external ports you don\'t use. Keep the ones you need, and protect the firmware setup with a password.',
        a='For each server, check in the firmware setup or management controller which external ports (front and rear USB, serial, SD card) are enabled, and that each one has a purpose.'),
    '1.12': dict(
        d='Some servers give the management controller a network connection into ESXi over an internal USB network interface (vusb0). `Net.BMCNetworkEnable` turns that connection on or off.',
        r='The internal network connects the management controller and the hypervisor directly, outside the firewalls between their networks. Turning it off removes that path.',
        i='Vendor tools that use the internal connection (for example to collect inventory from the host) stop working through it.'),

    # ------------------------------------------------------------------ 2 Base
    '2.1': dict(
        d='Each ESXi release has a published end of general support date. After it, the release gets no more security updates.',
        r='A host on a release that is out of support collects vulnerabilities that will never be fixed.',
        i='Upgrading to a supported release needs planning: hardware compatibility, vCenter Server version and a maintenance window for each host.',
        f='Upgrade the host to a release that is in general support, with vSphere Lifecycle Manager (through vCenter Server) or `esxcli software profile update` on a standalone host. Check the Broadcom product lifecycle page for the dates.',
        a='Compare the version and build of each host (listed below) with the Broadcom product lifecycle matrix. A host passes when its release is still in general support.'),
    '2.2': dict(
        d='Broadcom publishes ESXi patches and updates that fix security vulnerabilities. A host is up to date when its build is the newest one for its release, or the newest your organisation has approved.',
        r='Most attacks on ESXi use vulnerabilities that a patch already fixes. Keeping hosts on a current build closes them.',
        i='Patching needs a maintenance window. Hosts in a cluster can be patched one at a time while their VMs move to other hosts.',
        f='Patch the hosts with vSphere Lifecycle Manager (through vCenter Server), or with `esxcli software profile update` on a standalone host. Then set `__CODE__.MinimumBuild` to the build of your new baseline.',
        a='Compare the build of each host (listed below) with the newest patch for its release in the Broadcom release notes, or set `__CODE__.MinimumBuild` to the build your organisation has approved so the test checks it.'),
    '2.3': dict(
        d='With Secure Boot enforcement, ESXi refuses to start unless the server booted it with UEFI Secure Boot. The setting is part of the host\'s secure configuration (`esxcli system settings encryption`).',
        r='Without enforcement, someone with the boot disk can move it to a server without Secure Boot and boot a changed copy of ESXi. Enforcement makes the host\'s configuration unusable in that case.',
        i='A host with enforcement does not boot when Secure Boot is turned off in the firmware. Turn on UEFI Secure Boot (recommendation 1.2) and a TPM (1.4) first.',
        f='Once the server boots with UEFI Secure Boot and a TPM:\n\n```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.settings.encryption.set.Invoke(@{ requiresecureboot = $true })\n```\n\nOr on the host: `esxcli system settings encryption set --require-secure-boot=T`. Back up the recovery key afterwards (`esxcli system settings encryption recovery list`).'),
    '2.4': dict(
        d='Every VIB (software package) has an acceptance level that says who signed and tested it: VMwareCertified, VMwareAccepted, PartnerSupported or CommunitySupported. The host\'s acceptance level is the lowest level it allows to be installed.',
        r='CommunitySupported VIBs are not tested or signed by VMware or a partner. Allowing them lets unvetted code run in the hypervisor.',
        i='A host that already has a CommunitySupported VIB keeps it, but you cannot install new ones. Replace such VIBs with supported versions first.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.software.acceptance.set.Invoke(@{ level = \'PartnerSupported\' })\n```\n\nOr in the vSphere Client: host > **Configure** > **System** > **Security Profile** > **Host Image Profile Acceptance Level** > **Edit**.'),
    '2.5': dict(
        d='The kernel option `execInstalledOnly` makes ESXi run only programs that were installed as part of a VIB and are unchanged since.',
        r='An attacker who gets a file onto the host (a script or a binary in a datastore) cannot run it, which stops a common step of ransomware attacks on ESXi.',
        i='Tools that copy their own binaries to the host and run them stop working. Install them as VIBs instead.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.settings.kernel.set.Invoke(@{ setting = \'execInstalledOnly\'; value = \'TRUE\' })\n```\n\nOr on the host: `esxcli system settings kernel set -s execInstalledOnly -v TRUE`. Reboot the host for the runtime value to change. With a TPM, also set `esxcli system settings encryption set --require-exec-installed-only=T`.'),
    '2.6': dict(
        d='ESXi takes its time from NTP (or PTP) servers. The clock is used for logs, certificates, authentication and the timestamps of VM events.',
        r='Logs with a wrong or drifting clock cannot be matched with other systems during an investigation, and certificate and token checks can fail.',
        i='None expected. The host needs to reach the time servers, and the NTP client firewall rule must be enabled.',
        f='```powershell\nGet-VMHost | Add-VMHostNtpServer -NtpServer \'ntp1.contoso.local\', \'ntp2.contoso.local\'\nGet-VMHost | Get-VMHostFirewallException | Where-Object Name -eq \'NTP Client\' | Set-VMHostFirewallException -Enabled $true\n```\n\nOr in the vSphere Client: host > **Configure** > **System** > **Time Configuration** > **Edit**. List the servers in `__CODE__.NtpServers` to check that only those are used.'),
    '2.7': dict(
        d='The NTP daemon (`ntpd`) keeps the host\'s clock in step with its time servers. Configuring servers is not enough: the service must run, and start with the host.',
        r='When the service is stopped, the clock drifts, with the same consequences as having no time source at all.',
        i='None expected.',
        f='```powershell\nGet-VMHost | Get-VMHostService | Where-Object Key -eq \'ntpd\' | Set-VMHostService -Policy On -Confirm:$false\nGet-VMHost | Get-VMHostService | Where-Object Key -eq \'ntpd\' | Start-VMHostService -Confirm:$false\n```'),
    '2.8': dict(
        d='ESXi encrypts its configuration. In TPM mode, the key is sealed in the host\'s TPM, so the configuration can only be decrypted on that host.',
        r='Without TPM mode, the key is stored next to the configuration on the boot device, and anyone with a copy of the boot disk can read the configuration and its secrets.',
        i='A host in TPM mode needs its recovery key if the TPM or motherboard is replaced. Back it up when you turn TPM mode on.',
        f='With a TPM 2.0 enabled (recommendation 1.4):\n\n```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.settings.encryption.set.Invoke(@{ mode = \'TPM\' })\n```\n\nOr on the host: `esxcli system settings encryption set --mode=TPM`. Then save the recovery key from `esxcli system settings encryption recovery list` somewhere safe.'),
    '2.9': dict(
        d='When a host\'s CPUs are affected by a hyperthreading side-channel vulnerability (such as L1TF) and the mitigation is not on, ESXi shows a warning. `UserVars.SuppressHyperthreadWarning` hides it.',
        r='Hiding the warning hides a known risk: VMs on hyperthreads of the same core could read each other\'s data.',
        i='None. The warning appears until the vulnerability is mitigated (for example with the side-channel aware scheduler).'),
    '2.10': dict(
        d='Transparent page sharing (TPS) lets ESXi store identical memory pages of VMs once. `Mem.ShareForceSalting` decides whether pages are shared between VMs: 2 shares them only within a VM, unless VMs are given the same salt on purpose.',
        r='Research has shown that sharing pages between VMs can leak information from one VM to another. Salting keeps each VM\'s pages apart.',
        i='Hosts that relied on sharing between VMs to save memory use more memory.'),
    '2.11': dict(
        d='ESXi takes random numbers for its cryptography from several entropy sources, including the CPU\'s hardware random number generator (RDRAND and RDSEED). The kernel option `disableHwrng` turns that source off.',
        r='Keys and certificates are only as strong as the randomness they are made from. The hardware generator is one of the best sources a host has.',
        i='None expected.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.settings.kernel.set.Invoke(@{ setting = \'disableHwrng\'; value = \'FALSE\' })\n```\n\nReboot the host for the runtime value to change.'),
    '2.12': dict(
        d='`Mem.MemEagerZero` makes ESXi zero a VM\'s memory pages as soon as the VM releases them, instead of when another VM needs them.',
        r='Pages that are not cleared hold data, including keys, after a VM powers off. Zeroing them early leaves nothing to recover from the host\'s memory.',
        i='Powering off a VM and freeing its memory take a little longer.'),

    # ------------------------------------------------------------------ 3 Management
    '3.1': dict(
        d='The SSH service gives a shell on the host over the network.',
        r='SSH is a common way into ESXi for attackers who have a password, and the shell has full control of the host. Running it only when needed, for troubleshooting, reduces that exposure.',
        i='Tools and scripts that use SSH stop working while it is stopped. Start it for a task and stop it afterwards (recommendation 3.9 can stop it automatically).'),
    '3.2': dict(
        d='The ESXi Shell gives a local shell on the host, from the console (DCUI).',
        r='The shell has full control of the host and bypasses the logging of the vSphere API. Keeping it stopped unless it is needed reduces what someone at the console can do.',
        i='Start the shell for troubleshooting and stop it afterwards (recommendation 3.9 can stop it automatically).'),
    '3.3': dict(
        d='The Managed Object Browser (MOB) is a web page on the host for browsing and calling the vSphere API, meant for developers.',
        r='The MOB lets anyone with credentials read and change the host\'s configuration through a browser, outside the normal tools and their safeguards.',
        i='Developers who use the MOB to explore the API need to use another tool, or turn it on for a while on a test host.'),
    '3.4': dict(
        d='The Service Location Protocol daemon (`slpd`) lets other systems find services on the host. Very few environments use it.',
        r='OpenSLP on ESXi has had several critical remote vulnerabilities, used at scale by the ESXiArgs ransomware. Keeping the service off removes that attack surface.',
        i='CIM clients that find hosts through SLP need the host\'s address instead.'),
    '3.5': dict(
        d='The CIM server (WBEM) gives hardware monitoring tools information about the host\'s health and components.',
        r='CIM is another network service with its own vulnerabilities. Hosts that are monitored in other ways don\'t need it.',
        i='Hardware monitoring tools that read the host over CIM stop working. vCenter Server\'s own hardware health monitoring may use it too; check before turning it off.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.wbem.set.Invoke(@{ enable = $false })\n```\n\nOr on the host: `esxcli system wbem set --enable false`. If CIM is needed, recommendation 6.1.1 covers who can use it.'),
    '3.6': dict(
        d='The SNMP agent lets monitoring systems read the host\'s status and receive traps from it.',
        r='SNMP, especially v1 and v2c with community strings, is a weak protocol that can leak configuration. Turn it off unless your monitoring needs it.',
        i='Monitoring that reads the host over SNMP or waits for its traps stops working.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.snmp.set.Invoke(@{ enable = $false })\n```\n\nOr on the host: `esxcli system snmp set --enable false`. If SNMP is needed, recommendation 6.4.1 covers how to limit it.'),
    '3.7': dict(
        d='`UserVars.DcuiTimeOut` signs out an idle session on the host\'s console (DCUI) after the given number of seconds.',
        r='A console left signed in gives full control of the host to anyone who walks past it, or connects to the server\'s remote console.',
        i='An administrator who leaves the console idle signs in again.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'UserVars.DcuiTimeOut\' | Set-AdvancedSetting -Value 600 -Confirm:$false\n```\n\n' + HOST_UI + '`UserVars.DcuiTimeOut`.'),
    '3.8': dict(
        d='`UserVars.ESXiShellInteractiveTimeOut` closes an idle ESXi Shell or SSH session after the given number of seconds.',
        r='A shell session left open is a ready way into the host for anyone who reaches that terminal.',
        i='An idle session closes, and long-running commands should run in the background.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'UserVars.ESXiShellInteractiveTimeOut\' | Set-AdvancedSetting -Value 300 -Confirm:$false\n```\n\n' + HOST_UI + '`UserVars.ESXiShellInteractiveTimeOut`.'),
    '3.9': dict(
        d='`UserVars.ESXiShellTimeOut` stops the ESXi Shell and SSH services the given number of seconds after they were started. Sessions that are already open stay open.',
        r='A shell or SSH service started for a task and then forgotten stays reachable. The timeout turns it off again on its own.',
        i='An administrator who needs the shell longer starts it again.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'UserVars.ESXiShellTimeOut\' | Set-AdvancedSetting -Value 3600 -Confirm:$false\n```\n\n' + HOST_UI + '`UserVars.ESXiShellTimeOut`.'),
    '3.10': dict(
        d='When the ESXi Shell or SSH is enabled, the vSphere Client shows a warning on the host. `UserVars.SuppressShellWarning` hides it.',
        r='The warning tells administrators that a shell is open on the host. Hiding it makes a forgotten or unexpected shell easy to miss.',
        i='None.'),
    '3.11': dict(
        d='`Security.PasswordQualityControl` sets the password rules for local ESXi accounts. Its `min=` value gives the shortest password allowed for one, two, three and four character classes, and for pass phrases.',
        r='Local accounts, including root, are a target for password guessing. Long passwords that mix character classes resist guessing and cracking.',
        i='New passwords for local accounts must meet the rules. Existing passwords keep working until they are changed.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Security.PasswordQualityControl\' |\n    Set-AdvancedSetting -Value \'retry=3 min=disabled,disabled,disabled,disabled,15\' -Confirm:$false\n```\n\nThis allows only passwords of 15 characters or more that use all four character classes.'),
    '3.12': dict(
        d='`Security.AccountLockFailures` locks a local account after the given number of failed sign-ins over SSH, the Host Client or the vSphere API.',
        r='Locking an account after a few failures stops password guessing against root and other local accounts.',
        i='Someone who mistypes the password, or a script with an old password, can lock the account until it unlocks (recommendation 3.13).',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Security.AccountLockFailures\' | Set-AdvancedSetting -Value 5 -Confirm:$false\n```\n\n' + HOST_UI + '`Security.AccountLockFailures`.'),
    '3.13': dict(
        d='`Security.AccountUnlockTime` is how many seconds a locked local account stays locked.',
        r='A long enough lockout slows password guessing down to a few attempts an hour, without leaving accounts locked for good.',
        i='A user who locks their account waits for it to unlock, or an administrator unlocks it.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Security.AccountUnlockTime\' | Set-AdvancedSetting -Value 900 -Confirm:$false\n```\n\n' + HOST_UI + '`Security.AccountUnlockTime`.'),
    '3.14': dict(
        d='`Security.PasswordHistory` is how many earlier passwords of a local account ESXi remembers and refuses to reuse.',
        r='Without a history, a user can change a password and change it back at once, so a leaked password stays valid.',
        i='Users choose a new password each time.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Security.PasswordHistory\' | Set-AdvancedSetting -Value 5 -Confirm:$false\n```\n\n' + HOST_UI + '`Security.PasswordHistory`.'),
    '3.15': dict(
        d='`Security.PasswordMaxDays` is how many days a local account\'s password is valid before it must be changed. 99999 means it does not expire.',
        r='Your password policy decides whether passwords expire. When it requires rotation, the host should enforce it for its local accounts too.',
        i='Accounts with an expired password must change it at the next sign-in. Service accounts that sign in non-interactively can stop working when their password expires.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Security.PasswordMaxDays\' | Set-AdvancedSetting -Value 90 -Confirm:$false\n```\n\nUse the number of days your policy sets, and set the same value as `MaximumDays` for this test in `TestSettings`.'),
    '3.16': dict(
        d='`Config.HostAgent.vmacore.soap.sessionTimeout` closes an idle vSphere API session to the host after the given number of minutes.',
        r='An idle API session holds a valid sign-in. Closing it limits how long a stolen session can be used.',
        i='Scripts and tools that keep a session open without using it sign in again.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Config.HostAgent.vmacore.soap.sessionTimeout\' | Set-AdvancedSetting -Value 30 -Confirm:$false\n```'),
    '3.17': dict(
        d='`UserVars.HostClientSessionTimeout` signs out an idle session of the ESXi Host Client (the host\'s web interface) after the given number of seconds. 0 turns the timeout off.',
        r='A browser left signed in to the Host Client gives full control of the host to whoever uses that browser next.',
        i='Administrators who leave the Host Client idle sign in again.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'UserVars.HostClientSessionTimeout\' | Set-AdvancedSetting -Value 900 -Confirm:$false\n```'),
    '3.18': dict(
        d='`DCUI.Access` lists the users who can sign in to the host\'s console (DCUI) when lockdown mode is on, without being administrators of the host.',
        r='These users keep access to the host when lockdown mode closes every other way in. The list should hold only the accounts you mean to keep for emergencies.',
        i='A user who is removed from the list cannot use the console while lockdown mode is on.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'DCUI.Access\' | Set-AdvancedSetting -Value \'root\' -Confirm:$false\n```\n\nList your approved users, separated by commas, and the same users in `__CODE__.DcuiAccess`.'),
    '3.19': dict(
        d='Exception users keep their permissions on the host when lockdown mode is on. They are meant for service accounts, such as backup or monitoring tools, that must reach the host directly.',
        r='Every exception user is a way around lockdown mode. The list should hold only the service accounts you approved.',
        i='A tool whose account is removed from the list cannot reach the host directly while lockdown mode is on.',
        f='In the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Exception Users**, and remove the users you have not approved. List the approved ones in `__CODE__.ExceptionUsers`.'),
    '3.20': dict(
        d='Lockdown mode makes a host managed by vCenter Server accept changes only through vCenter Server. In normal lockdown mode the console (DCUI) still works for the users in `DCUI.Access`.',
        r='With lockdown mode, an attacker cannot use local accounts or a direct API connection to the host; every change goes through vCenter Server, with its permissions and logging.',
        i='Direct connections to the host (the Host Client, PowerCLI, SSH with local accounts) stop working, except for exception users (3.19). Lockdown mode needs vCenter Server.',
        f='```powershell\n(Get-VMHost <host> | Get-View).EnterLockdownMode()\n```\n\nOr in the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Normal**.'),
    '3.21': dict(
        d='Strict lockdown mode works like normal lockdown mode, and also stops the console (DCUI) service.',
        r='With strict lockdown mode, the only way to manage the host is vCenter Server, so the console cannot be used to get around it.',
        i='If vCenter Server cannot reach the host, only exception users can manage it, and recovery may need a reinstall. Make sure exception users (3.19) are set up first.',
        f='In the vSphere Client: select the host > **Configure** > **System** > **Security Profile** > **Lockdown Mode** > **Edit** > **Strict**.'),
    '3.22': dict(
        d='The `dcui` account is used by the console (DCUI) process. It does not need a shell.',
        r='An account that can open a shell can run any command. Denying shell access to service accounts limits what an attacker can do with them.',
        i='None expected.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.account.set.Invoke(@{ id = \'dcui\'; shellaccess = \'false\' })\n```\n\nOr on the host: `esxcli system account set -i dcui -s false`.'),
    '3.23': dict(
        d='The `vpxuser` account is created and used by vCenter Server to manage the host. It does not need a shell.',
        r='vpxuser has full rights on the host. Taking away its shell access removes one way to misuse those rights.',
        i='None expected. vCenter Server manages the host through the API, not a shell.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.account.set.Invoke(@{ id = \'vpxuser\'; shellaccess = \'false\' })\n```\n\nOr on the host: `esxcli system account set -i vpxuser -s false`.'),
    '3.24': dict(
        d='`Annotations.WelcomeMessage` sets the text the host\'s console (DCUI) and the Host Client sign-in page show.',
        r='A login banner states who may use the system and that use is monitored, which many organisations need for legal reasons.',
        i='None.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Annotations.WelcomeMessage\' |\n    Set-AdvancedSetting -Value \'Authorized use only. Activity may be monitored.\' -Confirm:$false\n```\n\nUse the text your organisation has approved.'),
    '3.25': dict(
        d='The SSH daemon can show a banner before sign-in. On ESXi the banner is the file /etc/issue, which comes from the advanced setting `Config.Etc.issue`.',
        r='Like the console banner, it states who may use the system before anyone signs in.',
        i='None.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Config.Etc.issue\' |\n    Set-AdvancedSetting -Value \'Authorized use only. Activity may be monitored.\' -Confirm:$false\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = \'banner\'; value = \'/etc/issue\' })\n```'),
    '3.26': dict(
        d='The host\'s TLS profile decides which TLS versions and cipher suites its services accept. ESXi 8.0 Update 3 and later offer the profiles COMPATIBLE and NIST_2024 (TLS 1.2 and 1.3 with stronger ciphers).',
        r='Old TLS versions and weak ciphers can let an attacker on the network read or change management traffic.',
        i='Old clients and integrations that only speak older TLS versions or weaker ciphers can no longer connect. Test backup, monitoring and other tools first.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.tls.server.set.Invoke(@{ profile = \'NIST_2024\' })\n```\n\nOr on the host: `esxcli system tls server set -p NIST_2024`. Reboot the host for the profile to take effect.'),

    # ------------------------------------------------------------------ 4 Logging
    '4.1': dict(
        d='`Syslog.global.logDir` is where the host keeps its log files. When it points to the scratch location, the scratch location must be on persistent storage.',
        r='Logs on a RAM disk are lost when the host reboots, which is often when they are needed most.',
        i='The datastore needs room for the logs.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Syslog.global.logDir\' | Set-AdvancedSetting -Value \'[datastore1] logs\' -Confirm:$false\n```\n\nUse a datastore every host can write to. With `Syslog.global.logDirUnique` set to true, each host writes to its own folder.'),
    '4.2': dict(
        d='`Syslog.global.logHost` sends the host\'s logs to one or more remote log collectors.',
        r='Logs that exist only on the host can be deleted by an attacker who takes it over. A copy on a central collector survives, and can be searched with the logs of other systems.',
        i='The host needs network access to the collector, and the syslog firewall rule must be enabled.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Syslog.global.logHost\' | Set-AdvancedSetting -Value \'ssl://syslog.contoso.local:1514\' -Confirm:$false\nGet-VMHost | Get-VMHostFirewallException | Where-Object Name -eq \'syslog\' | Set-VMHostFirewallException -Enabled $true\n```\n\nList your collectors in `__CODE__.SyslogHosts`.'),
    '4.3': dict(
        d='Each log on the host is rotated: when it reaches a set size, ESXi starts a new file and keeps a set number of old ones.',
        r='When logs rotate too soon, the events of an incident may be gone from the host before anyone looks.',
        i='Bigger and more log files use more space on the log location.',
        f='Raise the rotation for the logs you need, for example:\n\n```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.syslog.config.logger.set.Invoke(@{ id = \'hostd\'; rotate = 20; size = 10240 })\n$esxcli.system.syslog.reload.Invoke()\n```',
        a='On each host, run `esxcli system syslog config get` and `esxcli system syslog config logger list`, and check that the rotation size and number of rotations keep the logs as long as your log retention policy needs. The defaults of each host are listed below.'),
    '4.4': dict(
        d='`Syslog.global.logLevel` sets how much the syslog service itself logs: error, warning, info or debug.',
        r='With the info level, the logs hold enough detail to follow what happened on the host.',
        i='More detailed logs use more space and network bandwidth to the collector.'),
    '4.5': dict(
        d='Log filtering (`Syslog.global.logFiltersEnable`) drops log messages that match filters set on the host.',
        r='Filters can hide the messages an investigation needs, and an attacker could add filters to hide their tracks.',
        i='Messages that were filtered out are logged again.'),
    '4.6': dict(
        d='Audit records are a separate log of security events on the host, such as sign-ins and changes. `Syslog.global.auditRecord.storageEnable` turns their local storage on.',
        r='Audit records give the who, what and when of changes to the host, which ordinary logs don\'t always show.',
        i='The audit records use space on the audit record location (recommendations 4.7 and 4.8).'),
    '4.7': dict(
        d='`Syslog.global.auditRecord.storageDirectory` is where the host keeps its audit records.',
        r='Audit records on a RAM disk are lost when the host reboots.',
        i='The datastore needs room for the audit records.',
        f='```powershell\nGet-VMHost | ForEach-Object {\n    Get-AdvancedSetting -Entity $_ -Name \'Syslog.global.auditRecord.storageDirectory\' |\n        Set-AdvancedSetting -Value "/vmfs/volumes/datastore1/audit/$($_.Name)" -Confirm:$false\n}\n```\n\nUse a datastore each host can write to, with a folder per host.'),
    '4.8': dict(
        d='`Syslog.global.auditRecord.storageCapacity` is how much space, in MiB, the host keeps for audit records. When it is full, the oldest records are overwritten.',
        r='The space should hold at least a week of audit records, so that recent events are still on the host when someone looks.',
        i='The space is taken from the audit record location.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Syslog.global.auditRecord.storageCapacity\' | Set-AdvancedSetting -Value 100 -Confirm:$false\n```\n\nSize it for at least seven days of records on your busiest host.'),
    '4.9': dict(
        d='`Syslog.global.auditRecord.remoteEnable` sends the audit records to the remote log collectors in `Syslog.global.logHost` as well.',
        r='Audit records that exist only on the host can be deleted by an attacker who takes it over.',
        i='More traffic to the log collector.',
        f='```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Syslog.global.auditRecord.remoteEnable\' | Set-AdvancedSetting -Value $true -Confirm:$false\n```\n\nAnd set a collector in `Syslog.global.logHost` (recommendation 4.2).'),
    '4.10': dict(
        d='`Syslog.global.certificate.checkSSLCerts` makes the host check the certificate of a log collector it connects to over TLS.',
        r='Without the check, anyone who can intercept the connection can pose as the collector and read or drop the logs.',
        i='The host must trust the certificate of the collector (its CA certificate must be in the host\'s trust store).'),
    '4.11': dict(
        d='`Syslog.global.certificate.strictX509Compliance` makes the host check a log collector\'s certificate strictly against the X.509 standard.',
        r='Strict checks refuse malformed or weak certificates that a lenient check would accept.',
        i='Collectors with certificates that don\'t follow the standard can no longer receive logs until their certificate is replaced.'),

    # ------------------------------------------------------------------ 5 Network
    '5.1': dict(
        d='The ESXi firewall has a ruleset for each service. A ruleset can accept connections from all addresses or only from the addresses and networks you list.',
        r='Limiting each service to the networks that need it (management workstations, vCenter Server, backup) keeps the rest of the network from reaching it at all.',
        i='A system that is left off the allowed list cannot reach the service. Add vCenter Server and your management tools before you limit a ruleset.',
        f='For each ruleset, list the allowed addresses:\n\n```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.network.firewall.ruleset.set.Invoke(@{ rulesetid = \'sshServer\'; allowedall = $false })\n$esxcli.network.firewall.ruleset.allowedip.add.Invoke(@{ rulesetid = \'sshServer\'; ipaddress = \'10.0.10.0/24\' })\n```\n\nOr in the vSphere Client: host > **Configure** > **System** > **Firewall** > **Edit**.'),
    '5.2': dict(
        d='The ESXi firewall can be turned off, and its default action decides what happens to traffic that no ruleset allows.',
        r='With the firewall on and the default action DROP, only the services you enabled can be reached.',
        i='None expected: these are the ESXi defaults.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.network.firewall.set.Invoke(@{ enabled = $true; defaultaction = $false })\n```\n\n(`defaultaction = $false` is DROP.) Then review the enabled rulesets with `esxcli network firewall ruleset list`.'),
    '5.3': dict(
        d='The dvFilter network API lets a security appliance VM inspect the traffic of other VMs on the host. `Net.DVFilterBindIpAddress` is the address the appliance uses.',
        r='When no appliance uses the API, an address there means traffic could be sent to a VM you don\'t expect.',
        i='Don\'t clear it while an approved appliance uses it.',
        f='When no appliance uses the API:\n\n```powershell\nGet-VMHost | Get-AdvancedSetting -Name \'Net.DVFilterBindIpAddress\' | Set-AdvancedSetting -Value \'\' -Confirm:$false\n```'),
    '5.4': dict(
        d='`Net.BlockGuestBPDU` makes the host drop Bridge Protocol Data Unit (BPDU) frames that VMs send.',
        r='A VM that sends BPDUs can make the physical switch disable the port (BPDU guard), cutting off every VM on that uplink, or change the spanning tree.',
        i='VMs that need to send BPDUs, such as virtual bridges, cannot.'),
    '5.5': dict(
        d='Some servers present the management controller to ESXi as a USB network interface (vusb0), used for vendor tools and Redfish.',
        r='The interface connects the management controller and the hypervisor directly, outside the firewalls between their networks.',
        i='Vendor tools that use the interface stop working.',
        f='Turn off the internal network with `Net.BMCNetworkEnable` (recommendation 1.12), or disable the host interface in the management controller.',
        a='On each host, list the network interfaces with `esxcli network nic list` and `esxcli network ip interface list` (the VMkernel interfaces are listed below), and check that none is used for the management controller unless you need it.'),
    '5.6': dict(
        d='Forged transmits on a virtual switch or port group decide whether a VM can send frames with a source MAC address other than its own.',
        r='Accepting forged transmits lets a VM pretend to be another machine on the network, for example to intercept its traffic.',
        i='Workloads that send traffic for other MAC addresses on purpose, such as some nested ESXi or clustering setups, stop working on that port group.',
        f='```powershell\nGet-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -ForgedTransmits $false\nGet-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -ForgedTransmitsInherited $true\n```'),
    '5.7': dict(
        d='MAC address changes on a virtual switch or port group decide whether a VM can change its MAC address and still receive traffic for the new one.',
        r='Accepting MAC changes lets a VM take over another machine\'s address.',
        i='Workloads that change their MAC address on purpose, such as some clustering software, stop working on that port group.',
        f='```powershell\nGet-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -MacChanges $false\nGet-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -MacChangesInherited $true\n```'),
    '5.8': dict(
        d='Promiscuous mode on a virtual switch or port group decides whether a VM can see all the traffic on that switch, not only its own.',
        r='A VM in promiscuous mode can read other VMs\' traffic.',
        i='Network monitoring or intrusion detection VMs that need to see all traffic need a port group of their own with promiscuous mode allowed.',
        f='```powershell\nGet-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -AllowPromiscuous $false\nGet-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -AllowPromiscuousInherited $true\n```'),
    '5.9': dict(
        d='Physical switches carry untagged traffic on a native VLAN, by default VLAN 1. A port group that uses the native VLAN mixes its VMs with that untagged traffic.',
        r='Traffic on the native VLAN is easy to reach from other parts of the network and is used in VLAN hopping attacks.',
        i='VMs on a port group that moves to another VLAN need that VLAN on the physical switch ports.',
        f='```powershell\nGet-VirtualPortGroup -Standard -Name \'VM Network\' | Set-VirtualPortGroup -VLanId 20\n```\n\nUse a VLAN that is not the native VLAN of your physical switches.'),
    '5.10': dict(
        d='VLAN 4095 on a standard port group turns on Virtual Guest Tagging: the VMs receive tagged traffic of all VLANs and choose their own.',
        r='A VM with VGT can reach every VLAN on the uplink, not only the one it should be on.',
        i='VMs that really need several VLANs, such as virtual routers or firewalls, need VGT; exclude their hosts with `__CODE__.HostFilter`.',
        f='```powershell\nGet-VirtualPortGroup -Standard | Where-Object VLanId -eq 4095 | Set-VirtualPortGroup -VLanId <vlan>\n```'),
    '5.11': dict(
        d='The VMkernel interfaces that carry management traffic should be on a network of their own, apart from VM, storage and vMotion traffic.',
        r='When management traffic shares a network with VMs or other services, more systems can reach the host\'s management services and its traffic.',
        i='Moving management traffic to its own network needs network changes and careful planning, so as not to lose the connection to the host.',
        f='Put the management VMkernel interface on a dedicated VLAN or physical network that only administrators and management systems can reach, and enable only the traffic types each interface needs.',
        a='List the VMkernel interfaces of each host and the traffic they carry (below), and check that management traffic has its own interface on a network that only management systems can reach.'),

    # ------------------------------------------------------------------ 6 Features
    '6.1.1': dict(
        d='When the CIM server is enabled, hardware monitoring tools sign in to it. They need only an account with the CIM privileges, not an administrator.',
        r='A monitoring tool that signs in as root or another administrator puts a full-control password into another system.',
        i='None expected once the tool uses its own account.',
        f='Create a local account for the monitoring tool, give it a role with only **Host.Config.SystemManagement** and **Host.CIM.CIMInteraction** (Host > CIM > CIM interaction), and configure the tool to use it. Or turn CIM off (recommendation 3.5).',
        a='Check which accounts your hardware monitoring tools use to connect to the host over CIM, and that each has a role with only the CIM privileges.'),
    '6.2.1': dict(
        d='Storage traffic (iSCSI, NFS, NVMe over TCP, Fibre Channel) should run on networks of its own, apart from VM and management traffic.',
        r='Storage traffic is often not encrypted. On a shared network it can be read or changed by other systems.',
        i='Separating storage traffic needs network changes and planning.',
        f='Put storage traffic on dedicated VLANs or physical networks, or use Fibre Channel zoning, so that only the hosts and storage arrays can reach it.',
        a='Check, with your network and storage teams, that each host\'s storage traffic runs on a dedicated VLAN, network or Fibre Channel zone. How to check this depends on your storage and network products.'),
    '6.2.2': dict(
        d='Datastores have a name in vCenter Server and on each host. Default names such as datastore1 repeat on every new host.',
        r='Unclear or duplicate names lead to mistakes, such as placing a VM or its backup on the wrong storage, or deleting the wrong datastore.',
        i='Scripts, backup jobs and monitoring that use a datastore\'s name need the new name.',
        f='```powershell\nGet-Datastore -Name \'datastore1\' | Set-Datastore -Name \'esx01-local\'\n```\n\nUse a naming convention that tells the datastores apart.'),
    '6.3.1': dict(
        d='CHAP authenticates iSCSI connections. With bidirectional (mutual) CHAP, the host checks the storage array as well as the array checking the host.',
        r='Without CHAP, any system on the storage network can connect to the iSCSI targets. With only one-way CHAP, the host could connect to a fake target.',
        i='The storage array must be set up with the same CHAP names and secrets, and connections drop until both sides match.',
        f='In the vSphere Client: host > **Configure** > **Storage Adapters** > the iSCSI adapter > **Properties** > **Authentication** > **Edit**, and choose **Use bidirectional CHAP**. Set the same secrets on the storage array.'),
    '6.3.2': dict(
        d='Each iSCSI adapter should have its own CHAP secrets, different from those of other hosts and adapters.',
        r='When many hosts share one secret, finding it on one host gives access from all of them.',
        i='Changing a secret needs the same change on the storage array.',
        f='Give each iSCSI adapter its own CHAP secrets, and set them on the storage array.',
        a='The secrets cannot be read back from a host. Check in your password vault or storage array that every iSCSI adapter (listed below) has CHAP secrets of its own.'),
    '6.4.1': dict(
        d='When SNMP is enabled on the host, its configuration decides who can read data from it and where it sends traps.',
        r='SNMP v1 and v2c send community strings in clear text. SNMPv3 with authentication and encryption, and a firewall limited to the monitoring systems, keep it from being misused.',
        i='Monitoring systems must use SNMPv3 credentials.',
        f='Use SNMPv3 with authentication and privacy (`esxcli system snmp set --authentication SHA1 --privacy AES128` and a user), limit the SNMP firewall ruleset to your monitoring systems, and remove v1/v2c communities. Or turn SNMP off (recommendation 3.6).',
        a='On each host with SNMP enabled, run `esxcli system snmp get` and check that only SNMPv3 users are set up, no v1/v2c communities, and that the snmp firewall ruleset allows only your monitoring systems.'),
    '6.5.1': dict(
        d='The `ciphers` setting of the SSH daemon lists the encryption algorithms it accepts.',
        r='Only ciphers validated for FIPS 140-2/140-3, such as AES in GCM or CTR mode, should protect the shell sessions to the host.',
        i='Old SSH clients that only support weaker ciphers cannot connect.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = \'ciphers\'; value = \'aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr\' })\n```'),
    '6.5.2': dict(
        d='ESXi can run its SSH daemon in FIPS 140 mode, so it uses only the FIPS-validated cryptographic module of the platform.',
        r='FIPS mode makes sure the SSH daemon\'s cryptography comes from a validated module, not from an unvetted replacement.',
        i='None expected: FIPS mode is on by default on current ESXi releases.',
        f='```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n$esxcli.system.security.fips140.ssh.set.Invoke(@{ enable = $true })\n```'),
    '6.5.3': dict(
        d='`GatewayPorts` decides whether ports the SSH daemon forwards can be reached from other machines, not only from the host itself.',
        r='With gateway ports, an SSH session can open a port on the host for the whole network, a way around the firewall.',
        i='None expected.'),
    '6.5.4': dict(
        d='`HostbasedAuthentication` lets a user sign in because they come from a trusted host, without their own credentials.',
        r='Trust between hosts means that taking over one host gives access to the others.',
        i='None expected.'),
    '6.5.5': dict(
        d='`ClientAliveCountMax` is how many keep-alive messages the SSH daemon sends without an answer before it closes the session. With `ClientAliveInterval` (6.5.6), it decides how soon a dead or idle connection closes.',
        r='Closing sessions that no longer answer frees them and keeps them from being taken over.',
        i='Sessions over unreliable networks may close sooner.'),
    '6.5.6': dict(
        d='`ClientAliveInterval` is how many seconds the SSH daemon waits before it checks that an idle client still answers.',
        r='With `ClientAliveCountMax` (6.5.5), it closes sessions that stopped answering.',
        i='Sessions over unreliable networks may close sooner.'),
    '6.5.7': dict(
        d='The `banner` setting of the SSH daemon names the file it shows before sign-in.',
        r='The banner states who may use the system before anyone signs in (see also recommendation 3.25).',
        i='None.'),
    '6.5.8': dict(
        d='`IgnoreRhosts` makes the SSH daemon ignore .rhosts and .shosts files, an old way to trust users from other hosts.',
        r='Trust through .rhosts files lets someone sign in without a password from a host they control.',
        i='None expected.'),
    '6.5.9': dict(
        d='`AllowStreamLocalForwarding` decides whether SSH sessions can forward Unix domain sockets.',
        r='Socket forwarding can expose local services of the host through an SSH session.',
        i='None expected.'),
    '6.5.10': dict(
        d='`AllowTcpForwarding` decides whether SSH sessions can forward TCP ports through the host.',
        r='TCP forwarding turns the host into a relay that can reach networks it is connected to, around firewalls.',
        i='Administrators who use SSH tunnels through the host need another way.'),
    '6.5.11': dict(
        d='`PermitTunnel` decides whether SSH sessions can create network tunnels (tun devices) through the host.',
        r='A tunnel through the hypervisor connects networks that should be kept apart.',
        i='None expected.'),
    '6.5.12': dict(
        d='`PermitUserEnvironment` lets users set environment variables for their SSH sessions from files in their home folder.',
        r='User-set environment variables can change how commands run, for example to load other code.',
        i='None expected.'),
}

VM_POWER = ' The change takes effect when the VM is powered off and on again.'


def vm_fix(name, value, note=''):
    return (f"```powershell\nGet-VM | ForEach-Object {{ New-AdvancedSetting -Entity $_ -Name '{name}' -Value '{value}' -Force -Confirm:$false }}\n```\n\n"
            f"{VM_UI} Set `{name}` to `{value}`.{VM_POWER}{note}")


DOCS.update({
    # ------------------------------------------------------------------ 7 Virtual machines
    '7.1': dict(
        d='UEFI Secure Boot for a VM makes its virtual firmware check the signatures of the guest\'s boot loader and kernel, as on a physical machine.',
        r='Secure Boot stops boot kits and changed boot loaders inside the guest.',
        i='The VM must use EFI firmware, and its guest operating system and drivers must support Secure Boot. Switching a VM from BIOS to EFI usually means reinstalling or converting the guest.',
        f='Power off the VM, then:\n\n```powershell\n$vm = Get-VM <vm>\n$spec = New-Object VMware.Vim.VirtualMachineConfigSpec\n$spec.BootOptions = New-Object VMware.Vim.VirtualMachineBootOptions\n$spec.BootOptions.EfiSecureBootEnabled = $true\n$vm.ExtensionData.ReconfigVM($spec)\n```\n\nOr in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Boot Options** > **Secure Boot**.'),
    '7.2': dict(
        d='Encrypted vMotion encrypts a VM\'s memory while it moves to another host. Its setting is Disabled, Opportunistic (the default: encrypt when both hosts support it) or Required.',
        r='A VM\'s memory holds its data and secrets. Required makes sure it never crosses the network unencrypted.',
        i='A VM set to Required cannot move to a host that does not support encrypted vMotion.',
        f='```powershell\n$spec = New-Object VMware.Vim.VirtualMachineConfigSpec\n$spec.MigrateEncryption = \'required\'\nGet-VM | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }\n```\n\nOr in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Encryption** > **Encrypted vMotion** > **Required**.'),
    '7.3': dict(
        d='Encrypted Fault Tolerance encrypts the traffic between a fault tolerant VM and its secondary copy on another host.',
        r='The FT logging traffic carries the VM\'s memory and state. Required makes sure it is always encrypted.',
        i='Only VMs that use Fault Tolerance are affected.',
        f='```powershell\n$spec = New-Object VMware.Vim.VirtualMachineConfigSpec\n$spec.FtEncryptionMode = \'ftEncryptionRequired\'\nGet-VM | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }\n```\n\nOr in the vSphere Client: VM > **Edit Settings** > **VM Options** > **Encryption** > **Encrypted FT** > **Required**.'),
    '7.4': dict(
        d='`mks.enable3d` gives the VM 3D graphics acceleration.',
        r='3D acceleration adds code paths between the guest and the hypervisor that VMs which don\'t need graphics should not use.',
        i='Workloads that need 3D graphics (for example virtual desktops with graphical applications) render more slowly.',
        f=vm_fix('mks.enable3d', 'FALSE')),
    '7.5': dict(
        d='`tools.guest.desktop.autolock` makes VMware Tools lock the guest\'s desktop when the last remote console connection closes.',
        r='A console session left signed in can be picked up by the next person who opens the VM\'s console.',
        i='Users sign in to the guest again after reopening the console.',
        f=vm_fix('tools.guest.desktop.autolock', 'TRUE')),
    '7.6': dict(
        d='`RemoteDisplay.maxConnections` is how many remote console connections a VM accepts at once.',
        r='With more than one, someone else can watch, or take over, an administrator\'s console session.',
        i='A second person cannot open the console while one connection is open.',
        f=vm_fix('RemoteDisplay.maxConnections', '1')),
    '7.7': dict(
        d='PCI and PCIe passthrough gives a VM direct access to a physical device of the host (`pciPassthru*.present`).',
        r='A VM with direct device access can reach the host\'s hardware, and through DMA its memory, outside the hypervisor\'s control.',
        i='VMs that need a passthrough device (for example a GPU) keep it; exclude them with `__CODE__.VmFilter`.',
        f='Power off the VM and remove the PCI device in the vSphere Client: VM > **Edit Settings** > the PCI device > **Remove**.'),
    '7.8': dict(
        d='`isolation.device.edit.disable` stops a user or process inside the guest from changing or disconnecting the VM\'s devices through VMware Tools.',
        r='Without it, the guest can change its virtual hardware, for example to disconnect a network or connect a device.',
        i='Users in the guest cannot change devices through the VMware Tools menu.',
        f=vm_fix('isolation.device.edit.disable', 'TRUE')),
    '7.9': dict(
        d='`isolation.device.connectable.disable` stops a user or process inside the guest from connecting removable devices (CD/DVD, floppy, network) through VMware Tools.',
        r='Without it, the guest can connect devices that were left disconnected on purpose.',
        i='Users in the guest cannot connect devices through the VMware Tools menu.',
        f=vm_fix('isolation.device.connectable.disable', 'TRUE')),
    '7.10': dict(
        d='A sound card is a virtual device that server VMs rarely need.',
        r='Every virtual device is more code between the guest and the hypervisor that can have vulnerabilities.',
        i='Workloads that play or record sound lose it.',
        f='Power off the VM and remove the sound card in the vSphere Client: VM > **Edit Settings** > **Sound card** > **Remove**.'),
    '7.11': dict(
        d='A SATA (AHCI) controller is a virtual device for disks and CD/DVD drives. Many VMs have one only for a CD/DVD drive they don\'t use.',
        r='An unused controller is attack surface without a purpose.',
        i='Don\'t remove a controller that a disk or CD/DVD drive you need is attached to.',
        f='Power off the VM, move or remove the devices on the controller, then remove it in the vSphere Client: VM > **Edit Settings** > **SATA controller** > **Remove**.'),
    '7.12': dict(
        d='USB controllers (USB 2.0 and xHCI) let a VM use USB devices from the host or a client machine.',
        r='USB devices are a way to bring data into a VM or take it out, and the controller is more attack surface.',
        i='Workloads that use USB devices, such as license dongles, lose them.',
        f='Power off the VM and remove the USB controller in the vSphere Client: VM > **Edit Settings** > **USB controller** > **Remove**. `Get-VM | Get-UsbDevice | Remove-UsbDevice` removes connected USB devices.'),
    '7.13': dict(
        d='A serial port connects a VM to a host device, a file, a named pipe or the network.',
        r='Serial ports can carry data out of a VM, or to other VMs and the network, past the usual controls.',
        i='Workloads that use a serial port (for example a serial console to the network) lose it.',
        f='Power off the VM and remove the serial port in the vSphere Client: VM > **Edit Settings** > **Serial port** > **Remove**.'),
    '7.14': dict(
        d='A parallel port connects a VM to a host device or a file.',
        r='Like a serial port, it can carry data out of the VM, and servers don\'t need it.',
        i='None expected.',
        f='Power off the VM and remove the parallel port in the vSphere Client: VM > **Edit Settings** > **Parallel port** > **Remove**.'),
    '7.15': dict(
        d='A CD/DVD drive lets a VM mount an ISO image or the host\'s drive.',
        r='A mounted image can bring tools or malware into the VM, and the drive is more attack surface.',
        i='Installing an operating system or VMware Tools from an ISO needs a drive. Add one for the task and remove it afterwards.',
        f='```powershell\nGet-VM <vm> | Get-CDDrive | Remove-CDDrive -Confirm:$false\n```\n\nThe VM must be powered off.'),
    '7.16': dict(
        d='A floppy drive is a legacy virtual device that VMs no longer need.',
        r='Floppy controller emulation has had serious vulnerabilities (such as VENOM). Removing the drive removes that code path.',
        i='None expected.',
        f='```powershell\nGet-VM <vm> | Get-FloppyDrive | Remove-FloppyDrive -Confirm:$false\n```\n\nThe VM must be powered off.'),
    '7.17': dict(
        d='`isolation.tools.dnd.disable` turns off drag and drop between the remote console and the guest.',
        r='Drag and drop is a way to copy files into or out of a VM past the usual controls.',
        i='Users cannot drag files between their machine and the VM\'s console.',
        f=vm_fix('isolation.tools.dnd.disable', 'TRUE')),
    '7.18': dict(
        d='`isolation.tools.copy.disable` turns off copying from the guest to the remote console\'s clipboard.',
        r='Copying out of the console is a way to take data out of a VM.',
        i='Users cannot copy text from the VM\'s console to their machine.',
        f=vm_fix('isolation.tools.copy.disable', 'TRUE')),
    '7.19': dict(
        d='`isolation.tools.paste.disable` turns off pasting from the remote console\'s clipboard into the guest.',
        r='Pasting into the console is a way to bring data or commands into a VM.',
        i='Users cannot paste text into the VM\'s console.',
        f=vm_fix('isolation.tools.paste.disable', 'TRUE')),
    '7.20': dict(
        d='A dvFilter on a VM\'s network adapter (`ethernet*.filter*.name`) sends its traffic through a filter, such as a security appliance.',
        r='A filter you don\'t know about could inspect or change the VM\'s traffic.',
        i='Don\'t remove filters that an approved security product uses.',
        f=VM_UI + ' Remove the `ethernet<n>.filter<n>.name` entries that no approved product uses.',
        a='For each VM listed below, check that every `ethernet<n>.filter<n>.name` entry belongs to a security product you have approved.'),
    '7.21': dict(
        d='`isolation.tools.diskShrink.disable` stops users in the guest from shrinking the VM\'s virtual disks through VMware Tools.',
        r='Shrinking a disk can be started repeatedly from the guest and use the datastore heavily, affecting other VMs.',
        i='Disks can still be shrunk by an administrator outside the guest.',
        f=vm_fix('isolation.tools.diskShrink.disable', 'TRUE')),
    '7.22': dict(
        d='`isolation.tools.diskWiper.disable` stops users in the guest from wiping (zeroing) the VM\'s free disk space through VMware Tools.',
        r='Like shrinking, wiping can be used to load the datastore and affect other VMs.',
        i='None expected.',
        f=vm_fix('isolation.tools.diskWiper.disable', 'TRUE')),
    '7.23': dict(
        d='`sched.mem.pshare.salt` sets a VM\'s salt for transparent page sharing. VMs with the same salt share memory pages with each other.',
        r='Pages shared between VMs can leak information from one VM to another (see recommendation 2.10). A salt should not be shared between VMs that should be kept apart.',
        i='VMs that no longer share pages use more memory.',
        f=VM_UI + ' Remove `sched.mem.pshare.salt`, or give the VM a value of its own.' + VM_POWER),
    '7.24': dict(
        d='`tools.guestlib.enableHostInfo` lets the guest read information about the host (such as its resources and performance) through VMware Tools.',
        r='Host information helps an attacker in a VM learn about the hypervisor and plan an attack on it.',
        i='Monitoring tools in the guest that read host information see less.',
        f=vm_fix('tools.guestlib.enableHostInfo', 'FALSE')),
    '7.25': dict(
        d='`logging` turns the VM\'s diagnostic log (vmware.log, in the VM\'s folder) on or off.',
        r='The log records the VM\'s events, such as power operations and device changes, which help troubleshooting and investigations.',
        i='The log uses a little datastore space (limited by recommendations 7.26 and 7.27).',
        f=vm_fix('logging', 'TRUE')),
    '7.26': dict(
        d='`log.keepOld` is how many old vmware.log files a VM keeps.',
        r='A limit keeps logs from filling the datastore, while enough files are kept to look back.',
        i='Older log files are deleted.',
        f=vm_fix('log.keepOld', '10')),
    '7.27': dict(
        d='`log.rotateSize` is the size, in bytes, at which a VM starts a new vmware.log file.',
        r='Without a size limit, one log can grow until it fills the datastore.',
        i='Logs rotate more often.',
        f=vm_fix('log.rotateSize', '1024000')),
    '7.28': dict(
        d='`tools.setInfo.sizeLimit` limits how much information, in bytes, VMware Tools in the guest can write to the VM\'s configuration (VMX) file.',
        r='Without a limit, the guest could fill the VMX file or the datastore.',
        i='None expected.',
        f=vm_fix('tools.setInfo.sizeLimit', '1048576')),
    '7.29': dict(
        d='The virtual hardware version decides which virtual devices and security features a VM can use. Version 19 is the first that supports, among others, current guest security features of vSphere 7.0 Update 2 and later.',
        r='Older hardware versions lack security features and fixes that newer versions have.',
        i='Upgrading needs the VM powered off, and the VM can then only run on hosts that support the new version.',
        f='```powershell\nGet-VM <vm> | Set-VM -HardwareVersion vmx-19 -Confirm:$false\n```\n\nThe VM must be powered off. Take a snapshot or backup first.'),

    # ------------------------------------------------------------------ 8 VMware Tools
    '8.1': dict(
        d='VMware Tools releases have an end of general support date, like ESXi. vCenter Server reports a VM\'s Tools version as current, supported, too old or blocked.',
        r='Tools runs with high privileges in the guest. A version out of support collects vulnerabilities that will not be fixed.',
        i='Upgrading Tools can need a guest restart.',
        f='Upgrade VMware Tools, with `Get-VM <vm> | Update-Tools -NoReboot`, the vSphere Client, or the guest\'s package manager for open-vm-tools.',
        a=None),
    '8.2': dict(
        d='Broadcom publishes VMware Tools updates that fix security vulnerabilities.',
        r='Keeping Tools current closes vulnerabilities in a component that runs with high privileges in every guest.',
        i='Upgrading Tools can need a guest restart.',
        f='Upgrade VMware Tools, with `Get-VM <vm> | Update-Tools -NoReboot`, the vSphere Client, or the guest\'s package manager for open-vm-tools.'),
    '8.3': dict(
        d='A VM\'s Tools upgrade policy is Manual or Upgrade at power cycle (`upgradeAtPowerCycle`).',
        r='The policy should match how your organisation tests and rolls out changes, so Tools gets upgraded on purpose.',
        i='With upgrade at power cycle, a restart of the VM can also upgrade Tools.',
        f='```powershell\n$spec = New-Object VMware.Vim.VirtualMachineConfigSpec\n$spec.Tools = New-Object VMware.Vim.ToolsConfigInfo\n$spec.Tools.ToolsUpgradePolicy = \'upgradeAtPowerCycle\'   # or manual\nGet-VM <vm> | ForEach-Object { $_.ExtensionData.ReconfigVM($spec) }\n```\n\nSet `UpgradePolicy` for this test in `TestSettings` to check it.'),
    '8.4': dict(
        d='Guest customization lets vCenter Server change a deployed VM\'s identity, network and passwords through VMware Tools. `[deployPkg] enable-customization` in tools.conf turns it off for a guest.',
        r='On a VM that is already deployed, customization is a way to change the guest from outside, for example to reset its password.',
        i='Leave it on for templates and VMs that are still being deployed.',
        **guest('deployPkg', 'enable-customization', 'false')),
    '8.5': dict(
        d='When VMware Tools upgrades, it can add optional features to the guest. `[autoupgrade] allow-add-feature` in tools.conf controls that.',
        r='Features you didn\'t choose add services and attack surface to the guest.',
        i='New Tools features are installed only when you choose them.',
        **guest('autoupgrade', 'allow-add-feature', 'false')),
    '8.6': dict(
        d='When VMware Tools upgrades, it can remove features from the guest. `[autoupgrade] allow-remove-feature` in tools.conf controls that.',
        r='A feature removed without notice can turn off a control you rely on, such as logging.',
        i='Features are removed only when you choose.',
        **guest('autoupgrade', 'allow-remove-feature', 'false')),
    '8.7': dict(
        d='GlobalConf lets VMware Tools take its configuration from a file in the Guest Store, managed centrally from the host. `[globalconf] enabled` in tools.conf turns it on or off.',
        r='GlobalConf is a way to change the guest\'s Tools configuration from outside. Turn it off unless you manage Tools that way.',
        i='Central management of Tools configuration through the Guest Store stops for that guest.',
        **guest('globalconf', 'enabled', 'false')),
    '8.8': dict(
        d='ContainerInfo makes VMware Tools collect a list of the containers running in the guest and report it to vCenter Server. `[containerinfo] poll-interval` 0 turns it off.',
        r='The list tells anyone who can read the VM\'s properties what runs inside it.',
        i='vCenter Server no longer shows the guest\'s containers.',
        **guest('containerinfo', 'poll-interval', '0')),
    '8.9': dict(
        d='AppInfo makes VMware Tools collect a list of the applications running in the guest and report it to vCenter Server. `[appinfo] disabled` turns it off.',
        r='The list tells anyone who can read the VM\'s properties what software runs inside it, which helps an attacker plan.',
        i='Tools that read the application list from vCenter Server see nothing for this VM.',
        **guest('appinfo', 'disabled', 'true')),
    '8.10': dict(
        d='Guest Store upgrade lets VMware Tools upgrade itself from the Guest Store on the host. `[gueststoreupgrade] policy` off turns it off.',
        r='Tools upgrades should come through your normal change process, not from the host on their own.',
        i='Tools is upgraded through your other upgrade process.',
        **guest('gueststoreupgrade', 'policy', 'off')),
    '8.11': dict(
        d='Service Discovery makes VMware Tools collect the guest\'s services, processes and network connections for VMware Aria Operations. `[servicediscovery] disabled` turns it off.',
        r='The data shows how the guest is connected to other systems, which is useful to an attacker too.',
        i='Aria Operations service discovery no longer sees this guest.',
        **guest('servicediscovery', 'disabled', 'true')),
    '8.12': dict(
        d='On Windows, VMware Tools upgrades can apply MSI transforms that change how Tools is installed. `[autoupgrade] allow-msi-transforms` controls that.',
        r='A transform can change what the installer does, with full rights in the guest.',
        i='Only Windows guests. Upgrades use the standard installation.',
        **guest('autoupgrade', 'allow-msi-transforms', 'false')),
    '8.13': dict(
        d='VMware Tools can log its own activity in the guest. `[logging] log` turns that on.',
        r='Tools runs with high privileges and can be used from the host. Its log shows what it did.',
        i='The log uses a little disk space in the guest.',
        **guest('logging', 'log', 'true')),
    '8.14': dict(
        d='VMware Tools can send its log to the guest\'s system log instead of a file of its own, for example with `[logging] vmsvc.handler = syslog` on Linux.',
        r='In the system log, Tools\' messages reach your central log collection with the guest\'s other logs.',
        i='None expected.',
        **guest('logging', 'vmsvc.handler', 'syslog')),
    '8.15': dict(
        d='Guest Operations let someone with rights in vCenter Server run programs and copy files in a guest through VMware Tools, with the guest\'s credentials. `[guestoperations] disabled` turns them off.',
        r='Guest Operations are a way from vCenter Server into every guest, used in attacks that start on the hypervisor (ESXi administration commands).',
        i='Tools that use Guest Operations, such as some backup or management products, stop working for that guest.',
        **guest('guestoperations', 'disabled', 'true')),
})
DOCS['8.1'].pop('a')
DOCS['6.5.7']['f'] = ('```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n'
                      '$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = \'banner\'; value = \'/etc/issue\' })\n```\n\n'
                      'And put your approved text in `Config.Etc.issue` (recommendation 3.25).')
