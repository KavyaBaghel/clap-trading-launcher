$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetPath = Join-Path $ProjectDir "run_clap_trader.bat"
$ShortcutPath = Join-Path ([Environment]::GetFolderPath("Desktop")) "Clap Trader.lnk"

if (-not (Test-Path $TargetPath)) {
    Write-Host "Could not find target file:"
    Write-Host $TargetPath
    exit 1
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($ShortcutPath)
$shortcut.TargetPath = $TargetPath
$shortcut.WorkingDirectory = $ProjectDir
$shortcut.Description = "Start the clap-controlled trading launcher"
$shortcut.IconLocation = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe,0"
$shortcut.Save()

Write-Host "Created desktop shortcut:"
Write-Host $ShortcutPath
