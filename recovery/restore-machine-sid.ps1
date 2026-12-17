$ErrorActionPreference = 'Stop'
$bak = 'C:\ProgramData\FeloniousSpoofer\msid.bak'
$ProfileKey = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList'
 
function Fail([string]$m) { Write-Host "FAILURE: $m" -ForegroundColor Red; exit 1 }
 
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
Write-Host "Executed as : $($id.Name)"
if ($id.Name -ne 'NT AUTHORITY\SYSTEM') { Fail "run as SYSTEM only." }
 
$rootSid = $null
Get-ChildItem $ProfileKey -ErrorAction Stop | ForEach-Object {
    $img = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).ProfileImagePath
    if ($img) {
        $img = [Environment]::ExpandEnvironmentVariables([string]$img)
        if ($img -ieq 'C:\Users\Root') { $rootSid = $_.PSChildName }
    }
}
if (-not $rootSid) { Fail "ProfileList entry for C:\Users\Root not found" }
Write-Host "Root profile : $rootSid"
$rootMachine = $rootSid -replace '-\d+$', ''
Write-Host "Machine SID  : $rootMachine"
 
if (-not (Test-Path $bak)) { Fail "not found: $bak" }
$b = [IO.File]::ReadAllBytes($bak)
Write-Host "msid.bak     : $($b.Length) bytes"
if ($b.Length -lt 24) { Fail "file too short" }
 
$magic = [BitConverter]::ToUInt32($b, 0)
if ($magic -ne 0x4B424453) { Fail ("magic 0x{0:X8} (expected 0x4B424453)" -f $magic) }
 
$size  = [BitConverter]::ToUInt32($b, 8)
$cksum = [BitConverter]::ToUInt32($b, 12)
if ($size -ne ($b.Length - 16)) { Fail ("header size=$size, expected $($b.Length - 16)" -f $size) }
 
[byte[]]$p = New-Object byte[] $size
[Array]::Copy($b, 16, $p, 0, $size)
 
$h = [uint64]2166136261
$M = [uint64]16777619
$F = [uint64]4294967295
foreach ($x in $p) { $h = (($h -bxor [uint64]$x) * $M) -band $F }
$h32 = [uint32]$h
if ($h32 -ne $cksum) { Fail ("checksum $h32 != expected $cksum" -f $h32, $cksum) }
Write-Host "payload      : $($p.Length) bytes - checksum OK"
 
$pat = [byte[]](1,4,0,0,0,0,0,5,21,0,0,0)
$off = -1
for ($i = 0; $i -le ($p.Length - 24); $i++) {
    $ok = $true
    for ($j = 0; $j -lt 12; $j++) { if ($p[$i + $j] -ne $pat[$j]) { $ok = $false; break } }
    if ($ok) { $off = $i }
}
if ($off -lt 0) { Fail "domain SID not found in payload" }
$sa = [BitConverter]::ToUInt32($p, $off + 12)
$sb = [BitConverter]::ToUInt32($p, $off + 16)
$sc = [BitConverter]::ToUInt32($p, $off + 20)
$sidText = "S-1-5-21-$sa-$sb-$sc"
Write-Host "Payload SID  : $sidText"
if ($sidText -ne $rootMachine) {
    Fail "backup SID ($sidText) does not match Root profile ($rootMachine)"
}
Write-Host "confirmation : backup SID = Root profile SID"
 
try {
    $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SAM\SAM\Domains\Account', $true)
    if ($null -eq $k) { Fail "opening SAM for write denied" }
    $k.SetValue('V', $p, [Microsoft.Win32.RegistryValueKind]::Binary)
    $k.Close()
} catch { Fail ("SAM write: " + $_.Exception.Message) }
Write-Host "write        : done"
 
$k2 = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SAM\SAM\Domains\Account', $false)
[byte[]]$n = $k2.GetValue('V')
$k2.Close()
if ($n.Length -ne $p.Length) { Fail "re-read size $($n.Length) != $($p.Length)" }
for ($i = 0; $i -lt $p.Length; $i++) {
    if ($n[$i] -ne $p[$i]) { Fail "byte $i differs on re-read" }
}
Write-Host "verification : identical byte for byte"
 
$um    = 'C:\Windows\System32\utilman.exe'
$umBak = 'C:\Windows\System32\utilman.exe.bak'
if ((Test-Path $umBak) -and (Test-Path $um)) {
    try {
        Remove-Item $um -Force
        Rename-Item $umBak 'utilman.exe' -Force
        Write-Host "utilman      : restored"
    } catch { Write-Host "utilman      : must be restored manually" -ForegroundColor Yellow }
}
 
Write-Host ""
Write-Host "SUCCESS - original machine SID restored, SAM verified." -ForegroundColor Green
Write-Host "Now run:  shutdown /r /t 0"
