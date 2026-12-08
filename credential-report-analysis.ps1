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
