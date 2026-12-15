$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter SDK not found on PATH. Install Flutter >= 3.47 and run flutter doctor."
}

$temp = Join-Path ([System.IO.Path]::GetTempPath()) ("mon-bootstrap-" + [guid]::NewGuid().ToString("N"))
try {
    # Generate only into a temporary directory; never overwrite MON source.
    & flutter create --no-pub --platforms=android,ios --project-name mon --org app.momentsmine (Join-Path $temp "mon")
    if ($LASTEXITCODE -ne 0) { throw "flutter create failed" }
    foreach ($name in @("android", "ios", ".metadata")) {
        $destination = Join-Path $root $name
        if (-not (Test-Path -LiteralPath $destination)) {
            Copy-Item -LiteralPath (Join-Path (Join-Path $temp "mon") $name) -Destination $destination -Recurse
        } else {
            Write-Host "Preserved existing $name"
        }
    }
    Push-Location $root
    try {
        & flutter pub get
        if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }
    } finally { Pop-Location }
    Write-Host "Native bootstrap complete. Run flutter analyze and flutter test from the project root."
} finally {
    if (Test-Path -LiteralPath $temp) {
        Remove-Item -LiteralPath $temp -Recurse -Force
    }
}

