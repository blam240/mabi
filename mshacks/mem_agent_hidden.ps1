# Hidden elevated queue runner for MemoryProbe. Reads mem\queue2.txt, appends
# output to mem\agent2.out. Runs without a console window, so it cannot be
# paused by QuickEdit selection like mem_agent.cmd.
$m   = "C:\Users\Vung\AppData\Local\MSHack\mem"
$exe = "C:\Users\Vung\Documents\scriptsauto\mabinogi\mshacks\tools\MemoryProbe.exe"
$log = Join-Path $m "agent2.out"
$q   = Join-Path $m "queue2.txt"

Add-Content $log ("agent2 started " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
while ($true) {
    if (Test-Path $q) {
        $lines = @(Get-Content $q -ErrorAction SilentlyContinue)
        Remove-Item $q -Force -ErrorAction SilentlyContinue
        Add-Content $log ("===== " + (Get-Date -Format "HH:mm:ss") + " queue =====")
        foreach ($l in $lines) {
            if ($l.Trim() -eq "") { continue }
            Add-Content $log ("--- " + $l)
            cmd /c "`"$exe`" $l >> `"$log`" 2>&1"
            Add-Content $log ("--- end " + $l)
        }
    }
    Start-Sleep -Milliseconds 250
}
