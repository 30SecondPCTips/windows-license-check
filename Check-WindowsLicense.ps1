<#
.SYNOPSIS
    Shows your Windows edition, activation status and license type
    (Retail, OEM or Volume) in plain English.

.DESCRIPTION
    Check-WindowsLicense reads the same licensing information that
    "slmgr /dli" shows and explains what it means.

    It is read-only: it changes nothing on your PC, needs no administrator
    rights and sends nothing over the internet.

.PARAMETER AsObject
    Return the result as an object instead of printing it
    (useful in your own scripts).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Check-WindowsLicense.ps1

.NOTES
    Made by 30 Second PC Tips. MIT License.
    Microsoft and Windows are trademarks of Microsoft. Not affiliated with Microsoft.
#>

[CmdletBinding()]
param(
    [switch]$AsObject
)

$ErrorActionPreference = 'Stop'

# The application ID Windows uses for its own license (same for Windows 10 and 11).
$windowsAppId = '55c92734-d682-4d71-983e-d6ec3f16059f'

$statusText = @{
    0 = 'No - not activated'
    1 = 'Yes'
    2 = 'No - initial grace period'
    3 = 'No - grace period after a hardware change'
    4 = 'No - non-genuine grace period'
    5 = 'No - notification mode'
    6 = 'No - extended grace period'
}

$meaningText = @{
    'Retail'  = 'You can move this license to another PC (one PC at a time).'
    'OEM'     = 'This license is tied to the first PC it was activated on. It usually does not move to a new PC or survive a motherboard change.'
    'Volume'  = 'This is a volume license made for businesses, schools and organizations. A home buyer should not normally get one, and it may stop activating.'
    'Unknown' = 'Windows did not report a clear license type. Run "slmgr /dli" and read the Description line.'
}

function Get-LicenseType {
    param(
        [string]$Channel,
        [string]$Description
    )
    $text = ("$Channel $Description").ToUpperInvariant()
    if ($text -match 'RETAIL') { return 'Retail' }
    if ($text -match 'OEM') { return 'OEM' }
    if ($text -match 'VOLUME|KMS|MAK|GVLK') { return 'Volume' }
    return 'Unknown'
}

try {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $products = @(Get-CimInstance -ClassName SoftwareLicensingProduct `
            -Filter "ApplicationID='$windowsAppId' AND PartialProductKey IS NOT NULL")
    $service = Get-CimInstance -ClassName SoftwareLicensingService
}
catch {
    Write-Host ''
    Write-Host 'Could not read the Windows license information on this PC.' -ForegroundColor Red
    Write-Host 'Try this instead: open Command Prompt and run   slmgr /dli'
    Write-Host ''
    exit 1
}

if ($products.Count -eq 0) {
    Write-Host ''
    Write-Host 'No Windows product key is installed on this PC.' -ForegroundColor Yellow
    Write-Host 'Open Settings > System > Activation to see the activation status.'
    Write-Host ''
    exit 0
}

# If there is more than one entry, prefer the one that is activated.
$product = $products | Where-Object { $_.LicenseStatus -eq 1 } | Select-Object -First 1
if (-not $product) { $product = $products[0] }

$channel = $product.ProductKeyChannel   # Newer Windows versions only; empty on older ones.
$licenseType = Get-LicenseType -Channel $channel -Description $product.Description

$status = [int]$product.LicenseStatus
if ($statusText.ContainsKey($status)) { $activated = $statusText[$status] } else { $activated = "Unknown (status $status)" }

# Only the description of a key stored in the PC's firmware is read, never the key itself.
$firmwareKey = [string]$service.OA3xOriginalProductKeyDescription

$result = [pscustomobject]@{
    Edition            = ($os.Caption -replace '^Microsoft\s+', '')
    Activated          = $activated
    LicenseType        = $licenseType
    Meaning            = $meaningText[$licenseType]
    KeyEndsWith        = $product.PartialProductKey
    WindowsDescription = $product.Description
    FirmwareKey        = $(if ($firmwareKey) { $firmwareKey } else { 'None found' })
}

if ($AsObject) {
    return $result
}

$typeColor = @{ 'Retail' = 'Green'; 'OEM' = 'Yellow'; 'Volume' = 'Red'; 'Unknown' = 'Gray' }[$licenseType]
$activeColor = $(if ($status -eq 1) { 'Green' } else { 'Yellow' })

Write-Host ''
Write-Host 'Windows license check' -ForegroundColor Cyan
Write-Host '---------------------' -ForegroundColor Cyan
Write-Host ('Windows edition : ' + $result.Edition)
Write-Host 'Activated       : ' -NoNewline
Write-Host $result.Activated -ForegroundColor $activeColor
Write-Host 'License type    : ' -NoNewline
Write-Host $licenseType.ToUpperInvariant() -ForegroundColor $typeColor
Write-Host ('What it means   : ' + $result.Meaning)
Write-Host ('Key ends with   : ' + $result.KeyEndsWith)
Write-Host ('Windows says    : ' + $result.WindowsDescription)
Write-Host ('Firmware key    : ' + $result.FirmwareKey)
Write-Host ''
Write-Host 'Tip: run this right after you activate with the key you bought.' -ForegroundColor DarkGray
Write-Host 'If Windows was activated another way in between, the result may describe a different license.' -ForegroundColor DarkGray
Write-Host ''
