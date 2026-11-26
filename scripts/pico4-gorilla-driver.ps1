# Select the built-in Pico game driver for this fork's Gorilla Tag package.
[CmdletBinding()]
param(
    [ValidateSet('Status', 'Enable', 'Undo')]
    [string]$Action = 'Status',
    [string]$Adb = 'adb',
    [string]$Serial
)
$ErrorActionPreference = 'Stop'
$target = 'com.gameportpicogt.g1533390'
$setting = 'game_driver_opt_in_apps'
$deviceArgs = @()
if ($Serial) { $deviceArgs = @('-s', $Serial) }
function Read-Device([string[]]$Command) {
    $result = & $Adb @deviceArgs @Command
    if ($LASTEXITCODE -ne 0) { throw "ADB failed while running $($Command[0..1] -join ' ')." }
    return ($result -join "`n").Trim()
}
if ((Read-Device @('shell','getprop','ro.product.model')) -ne 'A8110') {
    throw 'Connect the original Pico 4 (A8110) and allow USB debugging.'
}
$raw = Read-Device @('shell','settings','get','global',$setting)
if ($raw -ne 'null' -and $raw -notmatch '^[A-Za-z0-9._,]*$') { throw 'Unexpected driver list format.' }
$apps = @()
if ($raw -and $raw -ne 'null') { $apps = @($raw.Split(',') | Where-Object { $_ }) }
$selected = $apps -ccontains $target
if ($Action -eq 'Status') { Write-Output "Driver opt-in for $target is $selected."; return }
if ($Action -eq 'Enable') {
    if ((Read-Device @('shell','getprop','ro.gfx.driver.0')) -ne 'com.pico.gpudrivers.a650') {
        throw 'The expected Pico game driver is unavailable.'
    }
    if ((Read-Device @('shell','dumpsys','package','com.pico.gpudrivers.a650')) -notmatch '\bversionCode=767\b') {
        throw 'This preview has only been tested with Pico driver v767.'
    }
    if ((Read-Device @('shell','pm','path',$target)) -notmatch '^package:') {
        throw 'Install Gorilla Tag through GamePort Pico GT first.'
    }
    if ($selected) { Write-Output 'Already enabled.'; return }
    $apps += $target
} else {
    if (!$selected) { Write-Output 'Already disabled.'; return }
    $apps = @($apps | Where-Object { $_ -cne $target })
}
$expected = 'null'
if ($apps.Count) {
    $expected = $apps -join ','
    $null = Read-Device @('shell','settings','put','global',$setting,$expected)
} else {
    $null = Read-Device @('shell','settings','delete','global',$setting)
}
if ((Read-Device @('shell','settings','get','global',$setting)) -cne $expected) {
    throw 'The headset did not retain the expected driver list.'
}
Write-Output 'Driver selection saved. Fully close and reopen Gorilla Tag.'
