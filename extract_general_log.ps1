# -------------------------------------------------------------
# Extract MySQL General Log (User, Host, Command, Query)
# Forensic Log Export Script (Verbose Version)
# -------------------------------------------------------------

Write-Host "=== Starting MySQL General Log Extraction ==="

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outputDir = "C:\temp\forensic_evidence"
$outputFile = "$outputDir\general_log_report_$timestamp.csv"

# Ensure directory exists
if (!(Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
    Write-Host "Created directory: $outputDir"
}

$mysqlExe = "C:\xamppv2\mysql\bin\mysql.exe"
$mysqlUser = "root"
$mysqlPass = "your_root_password"   # <-- change to actual password
$mysqlDB = "mysql"

$Query = @"
SELECT event_time AS 'Timestamp',
       user_host AS 'User@Host',
       command_type AS 'Command',
       argument AS 'SQL_Statement'
FROM general_log
WHERE command_type IN ('Query', 'Connect', 'Quit')
ORDER BY event_time DESC;
"@

Write-Host "Running MySQL query..."
& $mysqlExe -u $mysqlUser -D $mysqlDB -e $Query | Out-File $outputFile

if (Test-Path $outputFile) {
    Write-Host "✅ Forensic report saved at: $outputFile"
} else {
    Write-Host "⚠️ No output file found. Please check MySQL path or credentials."
}

Write-Host "=== Extraction Completed ==="
