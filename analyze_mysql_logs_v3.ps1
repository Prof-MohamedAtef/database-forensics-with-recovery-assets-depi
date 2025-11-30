<# 
-------------------------------------------------------------------
 MySQL / MariaDB Forensic Log Analyzer (v3)
 Author: Mohamed Atef (Digital Forensics Investigation)
 Purpose:
   - Parse general and binary log files from a forensic copy
   - Extract SQL operations (INSERT, UPDATE, DELETE, DROP, CREATE)
   - Build a chronological timeline of possible tampering actions
   - Save results in a structured timeline report
-------------------------------------------------------------------
#>

# --- CONFIGURATION ---
$evidenceRoot = "C:\temp\forensic_evidence"
$latestFolder = Get-ChildItem $evidenceRoot | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$evidenceDir = $latestFolder.FullName
$timelineFile = "$evidenceDir\forensic_timeline_report.txt"

Write-Host "Analyzing MySQL logs in: $evidenceDir"
Write-Host "Saving timeline report to: $timelineFile"

# --- PATTERNS OF INTEREST ---
$keywords = @("INSERT", "UPDATE", "DELETE", "DROP", "CREATE", "ALTER", "TRUNCATE")

# --- READ LOG FILES ---
Get-ChildItem $evidenceDir -Include *.log, *.err, *.0000*, *.bin -Recurse | ForEach-Object {
    Write-Host "Scanning file: $($_.Name)"

    $lines = Get-Content $_.FullName
    foreach ($line in $lines) {
        foreach ($key in $keywords) {
            if ($line -match $key) {
                # Try to extract timestamp if present
                if ($line -match "(\d{4}-\d{2}-\d{2}|\d{2}:\d{2}:\d{2})") {
                    $timestamp = $matches[0]
                } else {
                    $timestamp = "(No timestamp)"
                }

                # Clean and shorten the SQL snippet
                $snippet = $line.Trim()
                if ($snippet.Length -gt 200) { $snippet = $snippet.Substring(0,200) + "..." }

                # Append to timeline
                "[$timestamp]  [$key]  $snippet" | Out-File $timelineFile -Append
            }
        }
    }
}

Write-Host "`n✅ Forensic timeline reconstruction complete!"
Write-Host "Timeline saved at: $timelineFile"
