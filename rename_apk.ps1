$source = "build\app\outputs\flutter-apk\app-release.apk"
$dest = "build\app\outputs\flutter-apk\MRWclientes.apk"
if (Test-Path $source) {
    Rename-Item -Path $source -NewName "MRWclientes.apk" -Force
    Write-Host "APK renombrado a MRWclientes.apk"
} else {
    Write-Host "No se encontró app-release.apk. ¿Ya ejecutaste 'flutter build apk'?"
} 