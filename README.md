# Copilot Usage Tracker

Tracks AI credit usage from VS Code Copilot Chat logs.

## Usage

### Run the script from Powershell

```powershell
.\copilot-usage.ps1
```

## Parameters

| Parameter | Description | Default |
| --- | --- | --- |
| `-BasePath` | Path to VS Code `workspaceStorage` directory | %APPDATA%\Code\User\workspaceStorage |
| `-MonthlyBudget` | Monthly AI credit budget (AIC) | `3000` |

## Examples

### Run with defaults

```powershell
.\copilot-usage.ps1
```

### Override monthly budget

```powershell
.\copilot-usage.ps1 -MonthlyBudget 4000
```

### Use a custom VS Code data path

```powershell
.\copilot-usage.ps1 -BasePath "D:\VSCode\Data\User\workspaceStorage"
```

### Override both

```powershell
.\copilot-usage.ps1 -MonthlyBudget 4000 -BasePath "D:\VSCode\Data\User\workspaceStorage"
```

### Check help

```powershell
Get-Help .\copilot-usage.ps1 -Full
```

## Finding your BasePath

| Environment | Path |
| --- | --- |
| VS Code | %APPDATA%\Code\User\workspaceStorage |
| VS Code - Insiders | %APPDATA%\Code - Insiders\User\workspaceStorage |
| VSCodium | %APPDATA%\VSCodium\User\workspaceStorage |
| Cursor | %APPDATA%\Cursor\User\workspaceStorage |
| Portable install | \<VS Code folder>\data\User\workspaceStorage |

### Checking directory

If none of the above work;

- Open VS Code
- Open Process Explorer
- Look for the `--user-data-dir` argument
- Your `BasePath` is `<that path>\User\workspaceStorage`

## Output

![Copilot Usage Tracker example output](docs/example-output.png)

```text
Scanning Copilot chat sessions...

=== Daily Usage ===

Date         Workspace                        TotalCredits Budget   Delta Status
----         ---------                        ------------ ------   ----- ------
02 June 2026 fad73f8cc0e0f838fa2a6ff675f9df4a        12.70 142.86 -130.16 OK


=== Summary ===
Total Credits Used      : 12.70
Working days this month : 21
Elapsed working days    : 1
Daily budget            : 142.86
Expected spend          : 142.86
Actual spend            : 12.70
Variance                : -130.16

Exported to: C:\Users\<user>\AppData\Roaming\Code\User\workspaceStorage\copilot-usage-summary.csv
```

## Requirements

- VS Code
- PowerShell 5+
