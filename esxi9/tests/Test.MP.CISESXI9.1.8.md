1.8 (L2) Host integrated hardware management controller must secure authentication

The management controller has its own accounts, separate from ESXi's, and often supports directory sign-in, multi-factor authentication and lockout.

#### Rationale

Default or shared accounts on a management controller are a well-known way in. Personal accounts, strong passwords, MFA and lockout make it as hard to sign in to as any other administrative system.

#### Impact

Tools that sign in to the controller with a shared or default account need their own account.

#### Audit procedure

Sign in to the server's management controller (iDRAC, iLO, XClarity, CIMC or similar) or use the vendor's management tooling, and check the settings below for every host. `esxcli hardware ipmi bmc get` on the host shows the controller's address.

- No default accounts or passwords are in use.
- Each administrator has a personal account, or sign-in goes through the directory.
- Passwords are strong, and lockout and MFA are enabled where supported.
- Service accounts have only the rights they need.

#### Remediation action

Change the default passwords, give each administrator a personal account (or use directory sign-in), remove unused accounts, enable MFA and lockout where supported, and give a monitoring tool an account with only the rights it needs.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Authentication of the integrated management controller is configured in the controller, which vCenter Server cannot read.

#### Related links

* [https://knowledge.broadcom.com/external/article/433220/changing-the-bmc-login-password-from-an.html](https://knowledge.broadcom.com/external/article/433220/changing-the-bmc-login-password-from-an.html)
* [MITRE ATT&CK T1078.001: Default Accounts](https://attack.mitre.org/techniques/T1078/001/)
* [MITRE ATT&CK T1110: Brute Force](https://attack.mitre.org/techniques/T1110/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 32](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
