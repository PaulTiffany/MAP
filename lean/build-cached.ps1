param([Parameter(Mandatory)][string]$Packages)

$ErrorActionPreference = 'Stop'
$packageRoot = (Resolve-Path -LiteralPath $Packages).Path
$previousLeanPath = $env:LEAN_PATH
Push-Location -LiteralPath $PSScriptRoot
try {
    $manifest = Get-Content lake-manifest.json -Raw | ConvertFrom-Json
    $libraryPaths = foreach ($package in $manifest.packages) {
        $checkout = Join-Path $packageRoot $package.name
        $revision = git -C $checkout rev-parse HEAD
        if ($LASTEXITCODE -ne 0 -or $revision -ne $package.rev) {
            throw "Unexpected revision for $($package.name). Expected $($package.rev)."
        }
        $changes = git -C $checkout status --porcelain --untracked-files=no
        if ($LASTEXITCODE -ne 0 -or $changes) {
            throw "Dependency checkout has tracked changes: $($package.name)."
        }
        $library = Join-Path $checkout '.lake/build/lib/lean'
        if (Test-Path -LiteralPath $library) { $library }
    }
    $output = New-Item -ItemType Directory -Force '.lake/cache-build'
    $env:LEAN_PATH = (@($output.FullName) + $libraryPaths) -join [IO.Path]::PathSeparator
    $modules = @('ForcingKernel/Site', 'ForcingKernel/Forcing', 'ForcingKernel/Schema')
    $modules += Get-Content MAP.lean | ForEach-Object {
        ($_ -replace '^import ', '').Replace('.', '/')
    }
    $modules += 'MAP'
    foreach ($module in $modules) {
        $artifact = Join-Path $output.FullName "$module.olean"
        New-Item -ItemType Directory -Force (Split-Path $artifact) | Out-Null
        Write-Output "Checking $module"
        lean -o $artifact "$module.lean"
        if ($LASTEXITCODE -ne 0) { throw "Lean failed for $module." }
    }
    lean Audit.lean
    if ($LASTEXITCODE -ne 0) { throw 'Axiom audit failed.' }
} finally {
    $env:LEAN_PATH = $previousLeanPath
    Pop-Location
}
