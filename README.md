<div align="center">

# 🔐 AWS IAM Security Audit

**Auditing IAM users, permissions and external access in an AWS account, then fixing the findings**

![AWS](https://img.shields.io/badge/AWS-IAM-orange?logo=amazonaws&logoColor=white)
![Access Analyzer](https://img.shields.io/badge/IAM-Access%20Analyzer-DD344C)
![PowerShell](https://img.shields.io/badge/PowerShell-Audit%20Script-5391FE?logo=powershell&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

</div>

---

## 👤 Intern Details

| Field | Details |
|-------|---------|
| **Intern ID** | CIS258 |
| **Full Name** | Shubham Akbari |
| **No. of Weeks** | 1 |
| **Project Name** | AWS IAM Security Audit |
| **Project Scope** | Audit the IAM configuration of an AWS account using the IAM dashboard, the credential report, the users and policies views, IAM Access Analyzer and the Policy Simulator. Document the findings, fix them on a test user, and verify the fixes. |
| **Internship** | Cloud Computing Internship, CodTech IT Solutions |

---

## 📌 Table of Contents
1. [Project Overview](#-project-overview)
2. [Objectives](#-objectives)
3. [Audit Approach](#-audit-approach)
4. [Tools Used](#-tools-used)
5. [Project Structure](#-project-structure)
6. [Source Code](#-source-code)
7. [Step-by-Step Implementation](#-step-by-step-implementation)
8. [Screenshots](#-screenshots)
9. [Findings and Remediation](#-findings-and-remediation)
10. [Testing and Verification](#-testing-and-verification)
11. [Troubleshooting](#-troubleshooting)
12. [Security Considerations](#-security-considerations)
13. [Cleanup](#-cleanup)
14. [Key Learnings](#-key-learnings)
15. [Conclusion](#-conclusion)

---

## 📖 Project Overview
IAM controls who can do what in an AWS account, so weak IAM settings (no MFA, too many administrators, old access keys) are one of the most common causes of cloud security incidents. This project audits the IAM setup of an AWS account, records the findings, fixes them on a purpose-made test user (`audit-test-user`) that was created with deliberate weaknesses, and then re-checks to prove the fixes worked.

## 🎯 Objectives
- Review the IAM dashboard security recommendations.
- Generate and analyze the IAM credential report.
- Review users, access keys and which identities have `AdministratorAccess`.
- Create an IAM Access Analyzer to look for external access.
- Use the Policy Simulator to test permissions before and after the fix.
- Fix the findings (MFA, least privilege, access key) and verify.

## 🧭 Audit Approach

```
 IAM Users / Roles / Policies
            │
   ┌────────┴──────────────────────────────┐
   │ 1. Dashboard security recommendations │
   │ 2. Credential report (CSV + PowerShell)│
   │ 3. Users, keys and AdministratorAccess │
   │ 4. IAM Access Analyzer (external access)│
   │ 5. Policy Simulator (before)           │
   └────────┬──────────────────────────────┘
            ▼
   Findings table  →  Fix  →  Re-check (Policy Simulator, user summary)
```

## 🛠️ Tools Used
- **AWS IAM** (users, groups, policies, MFA, access keys)
- **IAM Credential Report**
- **IAM Access Analyzer** (external access analysis)
- **IAM Policy Simulator**
- **PowerShell** (`Import-Csv`) to analyze the credential report

## 📂 Project Structure

```
aws-iam-security-audit/
├── README.md
├── source-code/
│   └── credential-report-analysis.ps1
└── screenshots/
    ├── 01-user-before-security-credentials.png
    ├── 02-user-admin-access-attached.png
    ├── 03-iam-dashboard-recommendations.png
    ├── 04-credential-report-download.png
    ├── 05-users-columns-preferences.png
    ├── 06-administratoraccess-entities-attached.png
    ├── 07-access-analyzer-details.png
    ├── 08-access-analyzer-findings.png
    ├── 09-policy-simulator-before-allowed.png
    ├── 10-policy-simulator-after-denied.png
    ├── 11-user-permissions-after.png
    ├── 12-user-group-membership.png
    ├── 13-user-summary-after-mfa.png
    └── 14-credential-report-powershell.png
```

## 💻 Source Code

### `source-code/credential-report-analysis.ps1`
This script reads the downloaded credential report and lists users without MFA, active access keys, keys older than 90 days, and the root account status.

```powershell
# Analyze the IAM credential report (credential-report.csv)
# Download it first: IAM > Credential report > Download credentials report

$r = Import-Csv "$HOME\Downloads\credential-report.csv"

Write-Host "`n1) Users with a console password but NO MFA"
$r | Where-Object { $_.password_enabled -eq "true" -and $_.mfa_active -eq "false" } |
    Select-Object user, password_enabled, mfa_active

Write-Host "`n2) Users with an active access key"
$r | Where-Object { $_.access_key_1_active -eq "true" } |
    Select-Object user, access_key_1_last_rotated, access_key_1_last_used_date

Write-Host "`n3) Access keys older than 90 days (empty output = none)"
$r | Where-Object {
    $_.user -ne "<root_account>" -and
    $_.access_key_1_active -eq "true" -and
    $_.access_key_1_last_rotated -ne "N/A" -and
    ([datetime]$_.access_key_1_last_rotated) -lt (Get-Date).AddDays(-90)
} | Select-Object user, access_key_1_last_rotated

Write-Host "`n4) Root account: MFA and access keys"
$r | Where-Object { $_.user -eq "<root_account>" } |
    Select-Object user, mfa_active, access_key_1_active, access_key_2_active
```

---

## 🚀 Step-by-Step Implementation

### Step 1: Create a test user with deliberate weaknesses
1. Open **IAM**, then **Users**, then **Create user**.
2. **User name:** `audit-test-user`, with console access and a custom password.
3. Attach **`AdministratorAccess`** directly to the user (this is the weakness to be found).
4. After creation, open **Security credentials** and create an **access key**. Do not enable MFA.

The user now has three weaknesses: no MFA, administrator access attached directly, and an active access key.

📸 *Screenshots: `01-user-before-security-credentials.png`, `02-user-admin-access-attached.png`*

### Step 2: Review the IAM dashboard
1. Open **IAM**, then **Dashboard**.
2. Check **Security recommendations**: root user has MFA, root user has no active access keys.
3. Note the **IAM resources** count (user groups, users, roles, policies).

📸 *Screenshot: `03-iam-dashboard-recommendations.png`*

### Step 3: Generate and analyze the credential report
1. Open **IAM**, then **Credential report**, then **Download credentials report**.
2. Run [`credential-report-analysis.ps1`](source-code/credential-report-analysis.ps1) in PowerShell (or paste its commands one by one).
3. Record users without MFA, active access keys, keys older than 90 days, and the root account status.

📸 *Screenshots: `04-credential-report-download.png`, `14-credential-report-powershell.png`*

### Step 4: Review users and administrator access
1. Open **IAM**, then **Users**, and use the table preferences to show **MFA, Last activity, Active key age** and **Access key last used**.
2. Open **IAM**, then **Policies**, then `AdministratorAccess`, then **Entities attached**, to see every identity that has full admin rights.

📸 *Screenshots: `05-users-columns-preferences.png`, `06-administratoraccess-entities-attached.png`*

### Step 5: Create an IAM Access Analyzer
1. Open **IAM**, then **Access reports**, then **Access Analyzer**, then **Analyzer settings**.
2. Create an **External access** analyzer with the **Current account** as the zone of trust, in the Mumbai region.
3. Open **External access** and review the findings list.

📸 *Screenshots: `07-access-analyzer-details.png`, `08-access-analyzer-findings.png`*

### Step 6: Test permissions with the Policy Simulator (before)
1. Open **IAM**, then **Policy simulator**, select `audit-test-user` and the **S3** service.
2. Run the simulation for several S3 actions.
3. With `AdministratorAccess`, all selected actions, including write and delete actions, are **Allowed**.

📸 *Screenshot: `09-policy-simulator-before-allowed.png`*

### Step 7: Fix the findings on the test user
1. **Least privilege:** remove `AdministratorAccess` from `audit-test-user`, create the group `read-only-group` with `AmazonS3ReadOnlyAccess`, and add the user to the group.
2. **MFA:** assign an authenticator-app MFA device to the user.
3. **Access key:** deactivate the unused access key.

📸 *Screenshots: `11-user-permissions-after.png`, `12-user-group-membership.png`, `13-user-summary-after-mfa.png`*

### Step 8: Re-check with the Policy Simulator (after)
1. Run the same simulation for `audit-test-user`.
2. Write and delete actions are now **Denied** (implicit deny), while read actions stay **Allowed**.

📸 *Screenshot: `10-policy-simulator-after-denied.png`*

---

## 🖼️ Screenshots

### 1. Test user before the fix (console access without MFA, active access key)
![User before](screenshots/01-user-before-security-credentials.png)

### 2. `AdministratorAccess` attached directly to the test user
![Admin access attached](screenshots/02-user-admin-access-attached.png)

### 3. IAM dashboard security recommendations
![IAM dashboard](screenshots/03-iam-dashboard-recommendations.png)

### 4. Credential report download
![Credential report](screenshots/04-credential-report-download.png)

### 5. Users table preferences (MFA, key age, last used columns)
![Users columns](screenshots/05-users-columns-preferences.png)

### 6. Identities with `AdministratorAccess` (Entities attached)
![Entities attached](screenshots/06-administratoraccess-entities-attached.png)

### 7. Access Analyzer details (External access, Active)
![Analyzer details](screenshots/07-access-analyzer-details.png)

### 8. Access Analyzer findings
![Analyzer findings](screenshots/08-access-analyzer-findings.png)

### 9. Policy Simulator before the fix (actions allowed)
![Simulator before](screenshots/09-policy-simulator-before-allowed.png)

### 10. Policy Simulator after the fix (actions denied)
![Simulator after](screenshots/10-policy-simulator-after-denied.png)

### 11. User permissions after the fix
![Permissions after](screenshots/11-user-permissions-after.png)

### 12. User group membership (`read-only-group`)
![Group membership](screenshots/12-user-group-membership.png)

### 13. User summary after the fix (MFA enabled, access key inactive)
![User after](screenshots/13-user-summary-after-mfa.png)

### 14. Credential report analysis in PowerShell
![PowerShell analysis](screenshots/14-credential-report-powershell.png)

---

## 🔎 Findings and Remediation

| # | Finding | Risk | Fix | Status |
|---|---------|------|-----|--------|
| 1 | `audit-test-user`: console access without MFA | High | Assigned an authenticator-app MFA device | ✅ Fixed |
| 2 | `audit-test-user`: `AdministratorAccess` attached directly | High | Removed it; user added to `read-only-group` (`AmazonS3ReadOnlyAccess`) | ✅ Fixed |
| 3 | `audit-test-user`: active access key that was never used | Medium | Access key deactivated | ✅ Fixed |
| 4 | `audit-user` and `intern-user`: console password enabled without MFA | High | Enable MFA for each user | ⚠️ Open (recommended) |
| 5 | `AdministratorAccess` attached to 4 identities (3 IAM users and 1 role) at audit time | High | Review and replace with least-privilege policies, assign through groups | ⚠️ 1 fixed, rest to review |
| 6 | Root user MFA and root access keys | Critical | Root has MFA and no access keys | ✅ Compliant |
| 7 | Access keys older than 90 days | Medium | None found (the 90-day check returned no users) | ✅ Compliant |
| 8 | External access to resources (Access Analyzer) | Medium | No findings were listed | ✅ No findings |

## ✅ Testing and Verification

| Check | Before | After |
|-------|--------|-------|
| MFA on `audit-test-user` | Console access enabled **without MFA** | Console access **enabled with MFA** |
| Access key of `audit-test-user` | **Active**, never used | **Inactive** |
| Permission source | `AdministratorAccess` attached **directly** | `AmazonS3ReadOnlyAccess` through **`read-only-group`** |
| Policy Simulator: S3 write and delete actions | **Allowed** (explicit allow) | **Denied** (implicit deny) |
| Policy Simulator: S3 read actions | Allowed | Allowed (read-only access kept) |
| Root user | MFA enabled, no access keys | Unchanged (already compliant) |

## 🧰 Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| Credential report does not download | The report is still being generated | Wait one or two minutes and try again |
| `Import-Csv` cannot find the file | Wrong path | Check that `credential-report.csv` is in the `Downloads` folder |
| The 90-day key check shows nothing | No key is older than 90 days | Expected, record it as compliant |
| MFA setup fails | The same code was entered twice | Enter two different consecutive 6-digit codes |
| Access Analyzer shows no findings | No resource is public or shared with another account | Expected, findings can also take a few minutes to appear |
| Simulator still shows Allowed | `AdministratorAccess` is still attached | Detach it and run the simulation again |
| Unexpected charges | The paid unused access analyzer was enabled | Use the external access analyzer only, or delete the unused access analyzer |

## 🔒 Security Considerations
- The test user was created only for this audit and is deleted afterwards.
- The credential report lists all users, so the downloaded `credential-report.csv` is deleted after the audit and is not committed to GitHub.
- Access key IDs, account ID, ARNs and some user names were hidden (blurred) in the screenshots. Never publish access keys or secret keys.
- Findings 4 and 5 are recommendations for the rest of the account: enable MFA for every user and avoid giving administrator access to users directly.

## 🧹 Cleanup
1. **IAM**, **Users**, `audit-test-user`: delete the access key, remove the MFA device, then delete the user.
2. **IAM**, **User groups**: delete `read-only-group`.
3. **IAM**, **Access Analyzer**: delete the analyzer if it is not needed.
4. Delete the downloaded `credential-report.csv` from your computer.

## 📚 Key Learnings
- How to read the IAM dashboard, credential report and `AdministratorAccess` entities to find weak spots.
- Why MFA, least privilege and group-based permissions matter.
- How IAM Access Analyzer detects resources shared outside the account.
- How the Policy Simulator proves a permission change without running real actions.
- How to document findings, fixes and verification in an audit report.

## 🏁 Conclusion
The audit found missing MFA, direct administrator access and an unused active access key on the test user, plus MFA gaps and widespread administrator access elsewhere in the account. The test user was fixed and the fix was verified with the user summary and the Policy Simulator (write actions changed from Allowed to Denied). The root user was already compliant and Access Analyzer listed no external access findings.

---

<div align="center">

**Made by Shubham Akbari** | Intern ID: CIS258 | CodTech IT Solutions

</div>
