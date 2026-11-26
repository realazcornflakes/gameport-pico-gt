$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$launcher = 'app.gameport.picogt'
$game = 'com.gameportpicogt.g1533390'
$apk = Join-Path $PSScriptRoot 'GamePort-Pico-GT-preview1.apk'
$driverScript = Join-Path $PSScriptRoot 'pico4-gorilla-driver.ps1'
$work = Join-Path ([IO.Path]::GetTempPath()) ('GamePort-Pico-GT-' + [guid]::NewGuid())
try {
    Write-Host 'GamePort Pico GT setup for the original Pico 4'
    if ((Get-FileHash -LiteralPath $apk).Hash -ne '017CC6EFA76AB0BBA5216141BDC1E34B8B4F909B6CDBEC25CA67570459E1AA46') {
        throw 'The launcher file is incomplete. Download and extract the setup ZIP again.'
    }
    Write-Host 'Downloading the USB connection tool from Google...'
    $null = New-Item -ItemType Directory -Path $work
    $zip = Join-Path $work 'tools.zip'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing -Uri 'https://dl.google.com/android/repository/platform-tools_r37.0.3-win.zip' -OutFile $zip
    if ((Get-FileHash -LiteralPath $zip).Hash -ne '89D108360A3BF2924D3BEA837239EDACCC22FD6FF5BEFD3787C4348A9FE4F09D') {
        throw 'The USB tool download failed verification. Run setup again.'
    }
    Expand-Archive -LiteralPath $zip -DestinationPath $work
    $adb = Join-Path $work 'platform-tools\adb.exe'
    Write-Host 'Connect your Pico with a USB data cable. On the headset, allow USB debugging.'
    do {
        $rows = @(& $adb devices | Where-Object { $_ -match '^\S+\s+(device|unauthorized|offline)\s*$' })
        if ($LASTEXITCODE -ne 0) { throw 'Windows could not start the USB tool.' }
        if ($rows.Count -eq 1 -and $rows[0] -match '^(\S+)\s+device\s*$') { $serial = $Matches[1]; break }
        if ($rows.Count -gt 1) { Write-Host 'Unplug other Android devices so only your Pico is connected.' }
        else { Write-Host 'On Pico, open Settings > General > About and tap Software Version repeatedly to show Developer. Turn on USB debugging and accept the prompt.' }
        $null = Read-Host 'Press Enter to check the connection again'
    } while ($true)
    if ((& $adb -s $serial shell getprop ro.product.model) -ne 'A8110') { throw 'This setup is for the original Pico 4 (A8110).' }
    Write-Host 'Installing GamePort Pico GT on your headset...'
    & $adb -s $serial install -r $apk
    if ($LASTEXITCODE -ne 0) { throw 'Launcher install failed. Read the message above and retry.' }
    & $adb -s $serial shell am start -n "$launcher/app.gameport.MainActivity" | Out-Host
    Write-Host 'On your headset, open GamePort Pico GT, sign in to Steam, install Gorilla Tag and accept the patch prompt.'
    Write-Host 'Keep this window open. Setup will finish automatically when the patched game is installed.'
    do {
        if ((& $adb -s $serial get-state 2>$null) -ne 'device') { throw 'The headset disconnected. Reconnect it and open START HERE again.' }
        $installed = & $adb -s $serial shell pm path $game
        if ($installed -match '^package:') { break }
        Start-Sleep -Seconds 2
    } while ($true)
    & $driverScript -Action Enable -Adb $adb -Serial $serial
    Write-Host 'Ready! Unplug the cable. Open Gorilla Tag from GamePort Pico GT. If the game was open, close and reopen it.'
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    exit 1
} finally {
    # The running ADB server may hold its executable until it exits. Leave shared ADB sessions alone.
    if (Test-Path -LiteralPath $work) {
        $tempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
        $full = [IO.Path]::GetFullPath($work)
        if ([IO.Path]::GetDirectoryName($full) -eq $tempParent -and [IO.Path]::GetFileName($full) -match '^GamePort-Pico-GT-[0-9a-f-]{36}$') {
            Remove-Item -LiteralPath $full -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
