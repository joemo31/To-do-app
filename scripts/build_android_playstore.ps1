param(
  [Parameter(Mandatory = $true)]
  [string]$SupabaseUrl,

  [Parameter(Mandatory = $true)]
  [string]$SupabaseAnonKey,

  [string]$BuildName = "1.0.0",
  [int]$BuildNumber = 1
)

$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$keyPropertiesPath = Join-Path $repoRoot "android/key.properties"

if (-not (Test-Path $keyPropertiesPath)) {
  throw "Missing android/key.properties. Run scripts/create_android_upload_keystore.ps1 first, then fill in the passwords."
}

Push-Location $repoRoot
try {
  flutter build appbundle --release `
    --build-name=$BuildName `
    --build-number=$BuildNumber `
    --dart-define=SUPABASE_URL=$SupabaseUrl `
    --dart-define=SUPABASE_ANON_KEY=$SupabaseAnonKey
} finally {
  Pop-Location
}

Write-Host "Play Store bundle: build/app/outputs/bundle/release/app-release.aab"
