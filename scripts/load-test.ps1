param(
    [string]$Url = "http://localhost:8086",
    [int]$Requests = 100,
    [int]$Workers = 4
)

$ErrorActionPreference = "Stop"

Write-Host "===================================="
Write-Host "Study Spot Finder - Load Test"
Write-Host "===================================="
Write-Host "Target URL: $Url"
Write-Host "Total requests: $Requests"
Write-Host "Concurrent workers: $Workers"

$jobs = @()
$totalTimer = [System.Diagnostics.Stopwatch]::StartNew()

for ($worker = 0; $worker -lt $Workers; $worker++) {

    $jobs += Start-Job -ArgumentList $Url, $Requests, $Workers, $worker -ScriptBlock {
        param($Url, $Requests, $Workers, $worker)

        for ($i = $worker; $i -lt $Requests; $i += $Workers) {

            $timer = [System.Diagnostics.Stopwatch]::StartNew()
            $success = $false

            try {
                $response = Invoke-WebRequest `
                    -Uri $Url `
                    -UseBasicParsing `
                    -TimeoutSec 10 `
                    -ErrorAction Stop

                $success = ($response.StatusCode -eq 200)
            }
            catch {
                $success = $false
            }

            $timer.Stop()

            [PSCustomObject]@{
                Request = $i + 1
                Success = $success
                ResponseTimeMs = $timer.Elapsed.TotalMilliseconds
            }
        }
    }
}

$results = @($jobs | Wait-Job | Receive-Job)
$jobs | Remove-Job
$totalTimer.Stop()

$successful = @($results | Where-Object { $_.Success }).Count
$failed = $Requests - $successful

$times = @($results.ResponseTimeMs | Sort-Object)

if ($times.Count -eq 0) {
    Write-Host "ERROR: No test results received."
    exit 1
}

$average = ($times | Measure-Object -Average).Average
$p95Index = [Math]::Ceiling($times.Count * 0.95) - 1
$p95 = $times[$p95Index]
$successRate = ($successful / $Requests) * 100

Write-Host ""
Write-Host "========== LOAD TEST RESULTS =========="
Write-Host "Total requests: $Requests"
Write-Host "Successful requests: $successful"
Write-Host "Failed requests: $failed"
Write-Host "Success rate: $([Math]::Round($successRate, 2))%"
Write-Host "Average response time: $([Math]::Round($average, 2)) ms"
Write-Host "95th percentile: $([Math]::Round($p95, 2)) ms"
Write-Host "Total duration: $([Math]::Round($totalTimer.Elapsed.TotalSeconds, 2)) seconds"
Write-Host "======================================="

$results | Sort-Object Request |
    Export-Csv -Path "load-test-results.csv" -NoTypeInformation

if ($failed -gt 0) {
    Write-Host "LOAD TEST FAILED"
    exit 1
}

Write-Host "LOAD TEST PASSED"
exit 0