# --- Step 1: Revert registry values ---
$autoDiscoverRegPath = "HKCU:\SOFTWARE\Microsoft\Office\16.0\Outlook\AutoDiscover"
$autoDiscoverValues = @(
    "ExcludeHttpsRootDomain",
    "PreferLocalXML",
    "ExcludeHttpRedirect",
    "ExcludeHttpsAutodiscoverDomain",
    "ExcludeScpLookup",
    "ExcludeSrvRecord",
    "ExcludeExplicitO365Endpoint"
)

if (Test-Path $autoDiscoverRegPath) {
    foreach ($val in $autoDiscoverValues) {
        try {
            Remove-ItemProperty -Path $autoDiscoverRegPath -Name $val -ErrorAction SilentlyContinue
        } catch {Write-Output "error while deleting regkeys"}
    }
}

# --- Step 2: Delete Autodiscover.xml files ---
$autodiscoverPath = Join-Path $env:LOCALAPPDATA "Microsoft\Outlook"
if (Test-Path $autodiscoverPath) {
    Get-ChildItem -Path $autodiscoverPath -Filter "*Autodiscover.xml*" -ErrorAction SilentlyContinue |
        ForEach-Object {
            try {
                Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
            } catch {Write-Output "error while deleting autodiscover.xml"}
        }
}

# --- Step 3: Delete all Outlook profiles ---
$officeRoot = "HKCU:\Software\Microsoft\Office"
if (Test-Path $officeRoot) {
    Get-ChildItem -Path $officeRoot -ErrorAction SilentlyContinue |
        ForEach-Object {
            $profilePath = Join-Path $_.PSPath "Outlook\Profiles"
            if (Test-Path $profilePath) {
                try {
                    Remove-Item -Path $profilePath -Recurse -Force -ErrorAction SilentlyContinue
                } catch {Write-Output "error while deleting profiles"}
            }
        }
}

# --- Step 4: Restart Outlook ---
Get-Process outlook -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
Start-Process "outlook.exe"


##made with drops of distilled hatred but mostly love by Jeremy