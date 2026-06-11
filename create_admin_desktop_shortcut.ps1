$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetPath = Join-Path $ProjectDir "run_clap_trader_admin.bat"
$ShortcutPath = Join-Path ([Environment]::GetFolderPath("Desktop")) "Clap Trader Admin.lnk"

if (-not (Test-Path $TargetPath)) {
    Write-Host "Could not find target file:"
    Write-Host $TargetPath
    exit 1
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($ShortcutPath)
$shortcut.TargetPath = $TargetPath
$shortcut.WorkingDirectory = $ProjectDir
$shortcut.Description = "Start the clap-controlled launcher as Administrator"
$shortcut.IconLocation = "$env:SystemRoot\System32\imageres.dll,73"
$shortcut.Save()

Write-Host "Created admin desktop shortcut:"
Write-Host $ShortcutPath
