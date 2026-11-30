[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string] $Version,

    # Uploads the installer, its blockmap and latest.yml to the GitHub release v$Version, which must exist.
    [switch] $Upload
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$desktopRoot = Join-Path $repositoryRoot "Iridium.Desktop"
$distRoot = Join-Path $desktopRoot "dist"

function Invoke-Checked {
    param([Parameter(Mandatory)] [string] $FilePath, [Parameter(Mandatory)] [string[]] $Arguments)
    & $FilePath @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Command failed with exit code $LASTEXITCODE`: $FilePath $($Arguments -join ' ')" }
}

Push-Location $desktopRoot
try {
    if (-not (Test-Path (Join-Path $desktopRoot "node_modules"))) {
        Write-Host "[Iridium Desktop] Installing dependencies..."
        Invoke-Checked "npm" @("ci", "--no-fund", "--no-audit")
    }
    Write-Host "[Iridium Desktop] Running tests..."
    Invoke-Checked "npm" @("test", "--silent")
    Write-Host "[Iridium Desktop] Building the per-app audio helper (Native AOT)..."
    # The AOT linker locates MSVC through vswhere, which lives in the Visual Studio Installer folder.
    $vsInstaller = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer"
    if ((Test-Path $vsInstaller) -and ($env:PATH -notlike "*$vsInstaller*")) { $env:PATH = "$env:PATH;$vsInstaller" }
    $helperOutput = Join-Path $desktopRoot "native\bin"
    Invoke-Checked "dotnet" @("publish", (Join-Path $desktopRoot "native\AppAudio\AppAudio.csproj"), "-c", "Release", "-o", $helperOutput)
    if (-not (Test-Path (Join-Path $helperOutput "iridium-app-audio.exe"))) { throw "The per-app audio helper was not built." }
    if (Test-Path $distRoot) { Remove-Item -Recurse -Force $distRoot }
    Write-Host "[Iridium Desktop] Building installer $Version..."
    # The release version is injected here so package.json doesn't need a commit per release.
    Invoke-Checked "npx" @("electron-builder", "--win", "--publish", "never", "-c.extraMetadata.version=$Version")
}
finally { Pop-Location }

$assets = @(
    (Join-Path $distRoot "Iridium-Setup-$Version.exe"),
    (Join-Path $distRoot "Iridium-Setup-$Version.exe.blockmap"),
    (Join-Path $distRoot "latest.yml")
)
$unpackedResources = Join-Path $distRoot "win-unpacked\resources"
$packagedFiles = $assets + @(
    (Join-Path $unpackedResources "LICENSE"),
    (Join-Path $unpackedResources "THIRD_PARTY_NOTICES.md"),
    (Join-Path $unpackedResources "bin\iridium-app-audio.exe")
)
foreach ($file in $packagedFiles) {
    if (-not (Test-Path $file)) { throw "Expected build output is missing: $file" }
}
Write-Host "[Iridium Desktop] Installer ready: $($assets[0])"

if ($Upload) {
    Write-Host "[Iridium Desktop] Uploading to GitHub release v$Version..."
    Invoke-Checked "gh" (@("release", "upload", "v$Version") + $assets + @("--clobber", "-R", "SkyeShade/Iridium"))
}
