[CmdletBinding()]
param()

# Runs every test suite: the .NET tests, the browser-module JS tests and the desktop app tests.
# Every suite runs even if an earlier one fails; the script exits non-zero if any of them failed.

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$results = [System.Collections.Generic.List[object]]::new()

function Invoke-Suite {
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [scriptblock] $Command
    )

    Write-Host ""
    Write-Host "[Iridium] $Name" -ForegroundColor Cyan
    $status = "passed"
    try {
        & $Command
        if ($LASTEXITCODE -ne 0) { $status = "FAILED (exit code $LASTEXITCODE)" }
    }
    catch {
        Write-Host $_ -ForegroundColor Red
        $status = "FAILED ($($_.Exception.Message))"
    }
    $results.Add([pscustomobject]@{ Suite = $Name; Result = $status })
}

function Add-SkippedSuite {
    param([Parameter(Mandatory)] [string] $Name, [Parameter(Mandatory)] [string] $Reason)

    Write-Host ""
    Write-Host "[Iridium] $Name skipped: $Reason" -ForegroundColor Yellow
    $results.Add([pscustomobject]@{ Suite = $Name; Result = "skipped ($Reason)" })
}

Push-Location $repositoryRoot
try {
    # Some tests read build output that Iridium.Tests does not build itself: MediaBuildVersionTests checks
    # Iridium.Web's Debug output, and AccountSwitchingTests starts the server with
    # `dotnet run --no-build --configuration Release`.
    Invoke-Suite ".NET tests (Iridium.Tests)" {
        dotnet build Iridium.sln
        if ($LASTEXITCODE -ne 0) { return }
        dotnet build Iridium.Server/Iridium.Server.csproj -c Release
        if ($LASTEXITCODE -ne 0) { return }
        dotnet test Iridium.Tests/Iridium.Tests.csproj --no-build
    }

    $javaScriptTests = @(Get-ChildItem -LiteralPath (Join-Path $repositoryRoot "Iridium.Tests/JavaScript") -Filter "*.mjs" |
        Sort-Object Name | ForEach-Object { $_.FullName })
    Invoke-Suite "JavaScript tests (Iridium.Tests/JavaScript, $($javaScriptTests.Count) files)" {
        if ($javaScriptTests.Count -eq 0) { throw "No JavaScript test files were found." }
        node --test @javaScriptTests
    }

    $desktopRoot = Join-Path $repositoryRoot "Iridium.Desktop"
    if (Test-Path -LiteralPath (Join-Path $desktopRoot "node_modules")) {
        Invoke-Suite "Desktop app tests (Iridium.Desktop)" {
            Push-Location $desktopRoot
            try { npm test }
            finally { Pop-Location }
        }
    }
    else {
        Add-SkippedSuite "Desktop app tests (Iridium.Desktop)" "run 'npm ci' in Iridium.Desktop first"
    }
}
finally { Pop-Location }

Write-Host ""
Write-Host "[Iridium] Summary"
$results | Format-Table -AutoSize | Out-String | Write-Host

$failed = @($results | Where-Object { $_.Result -like "FAILED*" })
if ($failed.Count -gt 0) {
    Write-Host "[Iridium] $($failed.Count) suite(s) failed." -ForegroundColor Red
    exit 1
}
Write-Host "[Iridium] All suites passed." -ForegroundColor Green
exit 0
