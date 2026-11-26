# Hidden elevated queue runner, take 2. Commands' output goes to a temp file and
# is then appended to the log, so a process holding the log open cannot prevent
# the command from running. Queue: mem\queue3.txt  Log: mem\agent3.out
$m   = "C:\Users\Vung\AppData\Local\MSHack\mem"
$exe = "C:\Users\Vung\Documents\scriptsauto\mabinogi\mshacks\tools\MemoryProbe.exe"
$log = Join-Path $m "agent3.out"
$q   = Join-Path $m "queue3.txt"
$tmp = Join-Path $env:TEMP "mshack_cmd.txt"

Add-Content $log ("agent3 started " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
while ($true) {
    if (Test-Path $q) {
        $lines = @(Get-Content $q -ErrorAction SilentlyContinue)
        Remove-Item $q -Force -ErrorAction SilentlyContinue
        Add-Content $log ("===== " + (Get-Date -Format "HH:mm:ss") + " queue =====")
        foreach ($l in $lines) {
            if ($l.Trim() -eq "") { continue }
            Add-Content $log ("--- " + $l)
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
