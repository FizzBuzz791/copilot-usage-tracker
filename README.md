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

=== Workspace Breakdown ===

Date         Workspace                        Credits
----         ---------                        -------
02 June 2026 cc4651cff7298bc8bd4df9a4dfc9f943   12.70
03 June 2026 a1a5dbf64a8f4dc4c2ca69c6505ca2c3  115.60
04 June 2026 73dbbc0b56beeb1f9f5e96c3f9444a0a   11.80
04 June 2026 a1a5dbf64a8f4dc4c2ca69c6505ca2c3   91.20
04 June 2026 ac48a5d60f530bcdf09eda5fcd3d5a26   54.90


=== Daily Usage ===

Date         TotalCredits Budget   Delta Status
----         ------------ ------   ----- ------
02 June 2026        12.70 142.86 -130.16 OK
03 June 2026       115.60 142.86  -27.26 OK
04 June 2026       157.90 142.86   15.04 Over


=== Summary ===
Total Credits Used      : 286.20
Working days this month : 21
Elapsed working days    : 3
Daily budget            : 142.86
Expected spend          : 428.58
Actual spend            : 286.20
Variance                : -142.38

Exported to: C:\Users\<user>\AppData\Roaming\Code\User\workspaceStorage\copilot-usage-summary.csv
```

## Requirements

- VS Code
- PowerShell 5+
