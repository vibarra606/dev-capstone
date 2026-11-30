\# User Story 6: Least-Privilege Employee Account



\## Overview



The purpose of this implementation is to demonstrate

the principle of least privilege within the

business-box Docker container.



Instead of running the container as root, the

application uses a dedicated employee account.



\## Employee Account Verification



The following commands were used to verify

the container's user identity:



\- `whoami` - Displays the current username.

\- `id` - Displays the user's UID and GID.



The container successfully returned employee

with UID 1000 and GID 1000.



\## Permission Testing



Two permission tests were performed.



\### Restricted Action



Attempted to create a file inside `/etc/`.



Result: Permission denied.



This demonstrates that the employee account

cannot write to the protected system directory.



\### Allowed Action



Created a file inside `/home/employee/`.



Result: Successful.



The file was verified using `ls -la`.



This demonstrates that the employee account

can still perform normal operations within

its own workspace.



\## Evidence



\- `non-root-user.png`

\- `blocked-action.png`

\- `allowed-action.png`



\## Security Benefits and Limitations



Least privilege limits the permissions available

to a compromised account. This reduces the

potential damage an attacker can cause.



However, it does not prevent social engineering

or stop an employee from executing malicious

commands. An attacker may still access resources

that the employee account is permitted to use.



Least privilege reduces the impact of a compromise

but does not eliminate security threats.

