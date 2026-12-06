@echo off
setlocal

:: cert-check.cmd <domain> [domain ...] [--warn days]
:: Shows when the SSL/TLS certificate of each site expires, who issued
:: it and whether it is trusted for that name. Yellow under 21 days
:: (or --warn N), red if expired or not trusted.
:: Exit code 1 if anything needs attention - fine for Task Scheduler.
::
::   cert-check example.com
::   cert-check mysite.com api.mysite.com panel.mysite.com:8443 --warn 30

if "%~1"=="" (
    echo usage: %~n0 ^<domain^> [domain ...] [--warn days]
    exit /b 1
)
set "ARGS=%*"
powershell -NoProfile -Command ^
  "$warn = 21; $doms = @(); $a = @($env:ARGS -split '\s+' | Where-Object { $_ });" ^
  "for ($i = 0; $i -lt $a.Count; $i++) { if ($a[$i] -eq '--warn') { $warn = [int]$a[$i+1]; $i++ } else { $doms += $a[$i] } };" ^
  "$cb = [Net.Security.RemoteCertificateValidationCallback]{ param($s, $cert, $chain, $errs) $global:sslErr = $errs; $true };" ^
  "$bad = 0; foreach ($d in $doms) { $h = $d -replace '^https?://','' -replace '/.*$',''; $port = 443; if ($h -match '^(.+):(\d+)$') { $h = $matches[1]; $port = [int]$matches[2] };" ^
  "  try { $tcp = New-Object Net.Sockets.TcpClient; if (-not $tcp.ConnectAsync($h, $port).Wait(5000)) { throw 'no answer on port ' + $port };" ^
  "    $ssl = New-Object Net.Security.SslStream($tcp.GetStream(), $false, $cb); $ssl.AuthenticateAsClient($h);" ^
  "    $c = New-Object Security.Cryptography.X509Certificates.X509Certificate2 $ssl.RemoteCertificate;" ^
  "    $days = [int][math]::Floor(($c.NotAfter - (Get-Date)).TotalDays); $trusted = [string]$global:sslErr -eq 'None';" ^
  "    $issuer = if ($c.Issuer -match 'O=([^,]+)') { $matches[1] } else { $c.Issuer };" ^
  "    $col = if (-not $trusted -or $days -lt 0) { 'Red' } elseif ($days -lt $warn) { 'Yellow' } else { 'Green' }; if ($col -ne 'Green') { $bad++ };" ^
  "    $note = if (-not $trusted) { '   NOT TRUSTED: ' + $global:sslErr } else { '' };" ^
  "    Write-Host ('  {0,-32} {1,5} days   {2:yyyy-MM-dd}   {3}{4}' -f $h, $days, $c.NotAfter, $issuer, $note) -ForegroundColor $col; $ssl.Dispose(); $tcp.Close() }" ^
  "  catch { $bad++; $m = $_.Exception; while ($m.InnerException) { $m = $m.InnerException }; Write-Host ('  {0,-32} error: {1}' -f $h, $m.Message) -ForegroundColor Red } };" ^
  "exit [int]($bad -gt 0)"
exit /b %errorlevel%
