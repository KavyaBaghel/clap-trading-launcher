$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetPath = Join-Path $ProjectDir "Controller.bat"
$ShortcutPath = Join-Path ([Environment]::GetFolderPath("Desktop")) "Controller.lnk"

if (-not (Test-Path $TargetPath)) {
    Write-Host "Could not find target file:"
    Write-Host $TargetPath
    exit 1
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($ShortcutPath)
$shortcut.TargetPath = $TargetPath
$shortcut.WorkingDirectory = $ProjectDir
$shortcut.Description = "Start the clap-controlled trading controller as Administrator"
$shortcut.IconLocation = "$env:SystemRoot\System32\imageres.dll,109"
$shortcut.Save()

Write-Host "Created controller desktop shortcut:"
Write-Host $ShortcutPath
