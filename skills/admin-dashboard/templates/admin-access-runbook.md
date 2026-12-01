# Runbook: admin console access

- Console URLs: staging <url> · prod <url>
- Role model: <admin only | admin + support>; where roles live: <custom claim | app_metadata | user_roles table>
- Last access review: YYYY-MM-DD (review every <period the user chose>)

## Grant access

1. The person signs in to the console once (creates their account), with MFA on.
2. The owner runs the grant script against **staging**, checks access, then **prod**:
   `<exact command or SQL file for this backend>`
3. The person signs out and back in. Record the grant: who, by whom, date.

## Revoke access (someone leaves, or a laptop is lost)

1. Run the grant script with revoke (or the revoke SQL) in **every** environment.
2. Revoke sessions / refresh tokens for that user.
3. Rotate any server secret the person could have seen.
4. Check the audit log for their last actions.

## Emergency lockout (suspected compromise)

1. Revoke the suspect account(s) as above.
2. Roll back or disable the console deployment in the host dashboard.
3. Rotate the console's server secrets and redeploy.
4. Review `admin_audit` / `adminAudit` since the suspected start time; revert changes.
5. Write an incident note with the `incident-runbook` skill's template.
