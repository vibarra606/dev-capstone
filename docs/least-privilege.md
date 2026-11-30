
# User Story 6: Least-Privilege Employee Account

## Overview

The purpose of this implementation is to demonstrate the principle of least privilege within the business-box Docker container.

Instead of running the container as root, the application uses a dedicated employee account.

## Employee Account Verification

The following commands were used to verify the container's user identity:

- `whoami` - Displays the current username.
- `id` - Displays the user's UID and GID.

The container successfully returned employee with UID 1000 and GID 1000.

## Permission Testing

Two permission tests were performed.

### Restricted Action

Attempted to create a file inside `/etc/`.

Result: Permission denied.

This demonstrates that the employee account cannot write to the protected system directory.

### Allowed Action

Created a file inside `/home/employee/`.

Result: Successful.

The file was verified using `ls -la`.

This demonstrates that the employee account can still perform normal operations within its own workspace.

## Evidence

- `non-root-user.png`
- `blocked-action.png`
- `allowed-action.png`


## Security Benefits and Limitations


### How Least Privilege Helps Contain a ClickFix-Style Compromise

A ClickFix-style compromise uses deception to trick a user into performing an action that can compromise their computer. For example, a user may be presented with a fake update message that encourages them to run something they believe is legitimate.

Least privilege helps limit the damage because the employee account does not have administrator or root permissions. If the account is compromised, malicious activity is restricted by the permissions available to that account.

For example, the employee account cannot write to protected system directories such as `/etc/`. This helps prevent an attacker from making changes that require higher-level permissions.



### What Least Privilege Does NOT Protect Against

Least privilege does not prevent a user from being tricked by a fake update or other social engineering. It also does not prevent malicious activity that can happen using the employee account's existing permissions.

An attacker may still access or change files that the employee account is allowed to use. Other security measures are still needed to help protect against threats such as phishing, stolen credentials, and malicious software.

Least privilege reduces the potential impact of a compromise, but it does not prevent every attack.


