param(
  [string]$Alias = "lifeos",
  [string]$KeystorePath = "android/app/upload-keystore.jks"
)

$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$absoluteKeystorePath = Join-Path $repoRoot $KeystorePath
$keyPropertiesPath = Join-Path $repoRoot "android/key.properties"

if (Test-Path $absoluteKeystorePath) {
  Write-Host "Keystore already exists: $absoluteKeystorePath"
} else {
  $keystoreDirectory = Split-Path $absoluteKeystorePath -Parent
  New-Item -ItemType Directory -Force $keystoreDirectory | Out-Null

  keytool -genkey -v `
    -keystore $absoluteKeystorePath `
    -storetype JKS `
    -keyalg RSA `
    -keysize 2048 `
    -validity 10000 `
    -alias $Alias
}

if (-not (Test-Path $keyPropertiesPath)) {
  Copy-Item (Join-Path $repoRoot "android/key.properties.example") $keyPropertiesPath
  Write-Host "Created android/key.properties from template."
  Write-Host "Edit android/key.properties and replace both passwords with the values you used in keytool."
} else {
  Write-Host "android/key.properties already exists."
}
