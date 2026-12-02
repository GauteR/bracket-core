#Requires -Version 5.1
<#
.SYNOPSIS
  PowerShell wrapper for scripts/new-segment.sh (runs it through Git Bash).

.EXAMPLE
  .\scripts\new-segment.ps1 20 24
#>
$bash = Get-Command bash -ErrorAction SilentlyContinue
$gitBash = Join-Path ${env:ProgramFiles} "Git\bin\bash.exe"
if (Test-Path $gitBash) { $bashExe = $gitBash }
elseif ($bash) { $bashExe = $bash.Source }
else { Write-Error "Git Bash not found. Install Git for Windows." }

$script = (Join-Path $PSScriptRoot "new-segment.sh") -replace '\\', '/'
& $bashExe $script @args
exit $LASTEXITCODE
