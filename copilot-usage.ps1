<#
.SYNOPSIS
    Tracks VS Code Copilot Chat credit usage.

.DESCRIPTION
    Parses local chatSessions logs to calculate daily and total AI credit usage,
    along with budget tracking.

.PARAMETER BasePath
    Path to VS Code workspaceStorage directory.

.PARAMETER MonthlyBudget
    Monthly AI credit allowance.

.EXAMPLE
    .\copilot-usage.ps1

.EXAMPLE
    .\copilot-usage.ps1 -MonthlyBudget 4000
#>
param(
    [string]$BasePath = "$env:APPDATA\Code\User\workspaceStorage",
    [double]$MonthlyBudget = 3000
)

# Calculate daily budget
$today = Get-Date
$startOfMonth = Get-Date -Year $today.Year -Month $today.Month -Day 1
$endOfMonth = $startOfMonth.AddMonths(1).AddDays(-1)

$workingDays = 0

for ($d = $startOfMonth; $d -le $endOfMonth; $d = $d.AddDays(1)) {
    if ($d.DayOfWeek -notin @("Saturday", "Sunday")) {
        $workingDays++
    }
}

$publicHolidays = @(
    (Get-Date "2026-06-01").Date # WA Day
)

foreach ($ph in $publicHolidays) {
    if ($ph.Month -eq $today.Month -and $ph.Year -eq $today.Year) {
        $workingDays--
    }
}

$DailyBudget = [math]::Round($MonthlyBudget / $workingDays, 2)

## Track pacing
$elapsedWorkingDays = 0

for ($d = $startOfMonth.Date; $d -le (Get-Date).Date; $d = $d.AddDays(1)) {
    $isWeekend = $d.DayOfWeek -in @("Saturday", "Sunday")
    $isHoliday = $publicHolidays | Where-Object { $_ -eq $d }
    if (-not $isWeekend -and -not $isHoliday) {
        $elapsedWorkingDays++
    }
}

Write-Host "Scanning Copilot chat sessions..." -ForegroundColor Cyan

$results = New-Object System.Collections.Generic.List[PSCustomObject]

# Find all chatSessions folders
$workspaceDirs = Get-ChildItem -Path $BasePath -Directory -ErrorAction SilentlyContinue

$chatSessionDirs = foreach ($ws in $workspaceDirs) {
    $chatPath = Join-Path $ws.FullName "chatSessions"
    if (Test-Path $chatPath) {
        Get-Item $chatPath
    }
}

foreach ($dir in $chatSessionDirs) {
    $files = Get-ChildItem -Path $dir.FullName -Filter *.jsonl -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-30) }

    foreach ($file in $files) {
        Select-String -Path $file.FullName -Pattern '"details"' | ForEach-Object {
            $line = $_.Line

            if ($line -match '([0-9]+(\.[0-9]+)?)\s+credits') {
                $creditMatch = $matches
                $credits = [double]$creditMatch[1]

                if ($line -match '"timestamp":\s*([0-9]+)') {
                    $timestampMatch = $matches
                    $timestamp = [int64]$timestampMatch[1]
                    $date = [DateTimeOffset]::FromUnixTimeMilliseconds($timestamp).LocalDateTime

                    $results.Add([PSCustomObject]@{
                            Date      = $date.Date
                            DateTime  = $date
                            Credits   = $credits
                            Workspace = (Split-Path $dir.FullName -Parent | Split-Path -Leaf)
                            File      = $file.FullName
                        })
                }
            }
        }
    }
}

if (-not $results) {
    Write-Warning "No credit data found."
    return
}

# Aggregate by day + workspace (for breakdown)
$workspaceBreakdown = $results |
Group-Object Date, Workspace |
Sort-Object { $_.Group[0].Date } |
ForEach-Object {
    $total = ($_.Group | Measure-Object Credits -Sum).Sum

    [PSCustomObject]@{
        Date      = $_.Group[0].Date
        Workspace = $_.Group[0].Workspace
        Credits   = [math]::Round($total, 2)
    }
}

# Aggregate by day only (for budget comparison)
$daily = $results |
Group-Object Date |
Sort-Object { $_.Group[0].Date } |
ForEach-Object {
    $total = ($_.Group | Measure-Object Credits -Sum).Sum

    [PSCustomObject]@{
        Date         = $_.Group[0].Date
        TotalCredits = [math]::Round($total, 2)
        Budget       = $DailyBudget
        Delta        = [math]::Round($total - $DailyBudget, 2)
        Status       = if ($total -gt $DailyBudget) { "Over ❌" } else { "OK   ✅" }
    }
}

# Overall total
$totalCredits = ($results | Measure-Object Credits -Sum).Sum

# Pacing Summary
$expectedSpend = [math]::Round($elapsedWorkingDays * $DailyBudget, 2)
$variance = [math]::Round($totalCredits - $expectedSpend, 2)

Write-Host "`n=== Workspace Breakdown ===" -ForegroundColor Green
$workspaceBreakdown |
Select-Object @{
    Name       = "Date"
    Expression = { $_.Date.ToString("dd MMM yyyy") }
}, Workspace, Credits |
Format-Table -AutoSize

Write-Host "`n=== Daily Usage ===" -ForegroundColor Green
$daily | 
Select-Object @{
    Name       = "Date"
    Expression = { $_.Date.ToString("dd MMM yyyy") }
}, TotalCredits, Budget, Delta, Status |
Format-Table -AutoSize

Write-Host "`n=== Summary ===" -ForegroundColor Green
Write-Host ("Total Credits Used      : {0:N2}" -f $totalCredits)
Write-Host ("Working days this month : $workingDays")
Write-Host ("Elapsed working days    : $elapsedWorkingDays")
Write-Host ("Daily budget            : {0:N2}" -f $DailyBudget)
Write-Host ("Expected spend          : {0:N2}" -f $expectedSpend)
Write-Host ("Actual spend            : {0:N2}" -f $totalCredits)
Write-Host ("Variance                : {0:N2}" -f $variance) -ForegroundColor ($(if ($variance -gt 0) { "Red" } else { "Green" }))

# Optional: CSV export
$exportPath = Join-Path $BasePath "copilot-usage-summary.csv"
$daily |
Select-Object @{
    Name       = "Date"
    Expression = { $_.Date.ToString("yyyy-MM-dd") }
}, TotalCredits, Budget, Delta, Status |
Export-Csv -Path $exportPath -NoTypeInformation

Write-Host "`nExported to: $exportPath" -ForegroundColor Yellow