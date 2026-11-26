# Hidden elevated queue runner, take 3. Own queue/log, and a UNIQUE temp file per
# command so no inherited handle can ever block execution again.
# Queue: mem\queue4.txt   Log: mem\agent4.out
$m   = "C:\Users\Vung\AppData\Local\MSHack\mem"
$exe = "C:\Users\Vung\Documents\scriptsauto\mabinogi\mshacks\tools\MemoryProbe.exe"
$log = Join-Path $m "agent4.out"
$q   = Join-Path $m "queue4.txt"

Add-Content $log ("agent4 started " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
while ($true) {
    if (Test-Path $q) {
        $lines = @(Get-Content $q -ErrorAction SilentlyContinue)
        Remove-Item $q -Force -ErrorAction SilentlyContinue
        Add-Content $log ("===== " + (Get-Date -Format "HH:mm:ss") + " queue =====")
        foreach ($l in $lines) {
            if ($l.Trim() -eq "") { continue }
            Add-Content $log ("--- " + $l)
            $tmp = Join-Path $env:TEMP ("mshack_" + [guid]::NewGuid().ToString("N") + ".txt")
            cmd /c "`"$exe`" $l > `"$tmp`" 2>&1"
            if (Test-Path $tmp) {
                $o = @(Get-Content $tmp -ErrorAction SilentlyContinue)
                Add-Content $log $o
                Remove-Item $tmp -Force -ErrorAction SilentlyContinue
            }
            Add-Content $log ("--- end " + $l)
        }
    }
    Start-Sleep -Milliseconds 250
}
