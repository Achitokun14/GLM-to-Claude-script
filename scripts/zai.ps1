# ============================================================================
# Claude-GLM Bridge (zai.ps1)
# A TUI wrapper for launching Claude Code with Z.AI GLM-4.7 API
# https://github.com/Achitokun14/GLM-to-Claude-script
#
# Does NOT interfere with your main Claude Max account
# ============================================================================

$Version = "1.0.0"
$ConfigDir = "$env:USERPROFILE\.claude"
$ConfigFile = "$ConfigDir\zai_config.ps1"

# Colors
function Write-Color {
    param([string]$Text, [ConsoleColor]$Color = "White", [switch]$NoNewline)
    $prev = $Host.UI.RawUI.ForegroundColor
    $Host.UI.RawUI.ForegroundColor = $Color
    if ($NoNewline) { Write-Host $Text -NoNewline }
    else { Write-Host $Text }
    $Host.UI.RawUI.ForegroundColor = $prev
}

function Draw-Box {
    param([string]$Title)
    $width = 52
    $padding = [math]::Floor(($width - $Title.Length - 2) / 2)
    $paddingRight = $width - $Title.Length - 2 - $padding

    Write-Color ""
    Write-Color "+=================================================+" -Color Cyan
    Write-Color ("|" + (" " * $padding) + $Title + (" " * $paddingRight) + "|") -Color Cyan
    Write-Color "+=================================================+" -Color Cyan
    Write-Color ""
}

function Check-ApiKey {
    if (Test-Path $ConfigFile) {
        . $ConfigFile
        if ($global:ZAI_API_KEY) {
            return $true
        }
    }
    return $false
}

function Save-ApiKey {
    param([string]$ApiKey)

    if (-not (Test-Path $ConfigDir)) {
        New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
    }

    $content = "`$global:ZAI_API_KEY = '$ApiKey'"
    Set-Content -Path $ConfigFile -Value $content -Force

    # Restrict permissions
    $acl = Get-Acl $ConfigFile
    $acl.SetAccessRuleProtection($true, $false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        $env:USERNAME, "FullControl", "Allow"
    )
    $acl.AddAccessRule($rule)
    Set-Acl -Path $ConfigFile -AclObject $acl -ErrorAction SilentlyContinue
}

function First-RunSetup {
    Clear-Host
    Draw-Box "Z.AI Setup - First Run"

    Write-Color "Welcome to Claude-GLM Bridge!" -Color Yellow
    Write-Color "Claude Code powered by Z.AI GLM-4.7" -Color DarkGray
    Write-Host ""
    Write-Host "This script will configure Claude Code to use your"
    Write-Host "Z.AI API subscription."
    Write-Host ""
    Write-Color "Note: Your Claude Max account will NOT be affected." -Color Green
    Write-Color "Use 'claude' for Max, 'zai' for Z.AI" -Color DarkGray
    Write-Host ""
    Write-Color "Get your API key at: " -Color DarkGray -NoNewline
    Write-Color "https://z.ai/subscribe" -Color Cyan
    Write-Host ""
    Write-Host "=================================================="
    Write-Host ""

    Write-Color "Enter your Z.AI API key:" -Color White
    Write-Color "(Input is hidden for security)" -Color DarkGray
    Write-Host ""

    $secureKey = Read-Host "API Key" -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
    $apiKey = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)

    if ([string]::IsNullOrWhiteSpace($apiKey)) {
        Write-Color "Error: API key cannot be empty" -Color Red
        exit 1
    }

    Write-Host ""
    Write-Color "Saving configuration... " -Color Yellow -NoNewline

    Save-ApiKey -ApiKey $apiKey

    Write-Color "Done!" -Color Green
    Write-Host ""
    Write-Color "+=================================================+" -Color Green
    Write-Color "|         Configuration saved successfully!       |" -Color Green
    Write-Color "+=================================================+" -Color Green
    Write-Host ""
    Start-Sleep -Seconds 1
}

function Show-Menu {
    Clear-Host
    Draw-Box "Claude-GLM Bridge v$Version"

    Write-Color "Z.AI Status: " -Color DarkGray -NoNewline
    Write-Color "[OK]" -Color Green -NoNewline
    Write-Color " Ready" -Color DarkGray

    Write-Color "Claude Max:  " -Color DarkGray -NoNewline
    Write-Color "[--]" -Color Cyan -NoNewline
    Write-Color " Unaffected (use 'claude')" -Color DarkGray
    Write-Host ""
    Write-Host "=================================================="
    Write-Host ""
    Write-Host "  [1] Launch Claude Code (Z.AI)"
    Write-Host "  [2] Reconfigure API key"
    Write-Host "  [3] Show current config"
    Write-Host "  [q] Quit"
    Write-Host ""
    Write-Host "=================================================="
    Write-Host ""

    $choice = Read-Host "Select option"

    switch ($choice) {
        "1" { Launch-Claude }
        "2" { First-RunSetup; Show-Menu }
        "3" { Show-Config }
        "q" { Write-Color "Goodbye!" -Color Cyan; exit 0 }
        "Q" { Write-Color "Goodbye!" -Color Cyan; exit 0 }
        default { Show-Menu }
    }
}

function Show-Config {
    Clear-Host
    Draw-Box "Current Configuration"

    if (Test-Path $ConfigFile) {
        . $ConfigFile
        if ($global:ZAI_API_KEY) {
            $keyLen = $global:ZAI_API_KEY.Length
            if ($keyLen -gt 12) {
                $maskedKey = $global:ZAI_API_KEY.Substring(0, 8) + "..." + $global:ZAI_API_KEY.Substring($keyLen - 4)
            } else {
                $maskedKey = "****"
            }
            Write-Host "API Key: $maskedKey"
        }
    } else {
        Write-Color "No configuration found" -Color Red
    }

    Write-Host ""
    Write-Host "Base URL: https://api.z.ai/api/anthropic"
    Write-Host "Config:   $ConfigFile"
    Write-Host ""
    Write-Color "Your ~/.claude/settings.json is NOT modified." -Color DarkGray
    Write-Color "Environment variables are set inline at launch." -Color DarkGray
    Write-Host ""
    Read-Host "Press Enter to continue"
    Show-Menu
}

function Launch-Claude {
    param([string[]]$Arguments)

    Clear-Host
    Draw-Box "Launching Claude Code"

    Write-Color "Starting Claude Code with Z.AI backend..." -Color Cyan
    Write-Color "(Your Claude Max config remains untouched)" -Color DarkGray
    Write-Host ""

    if (-not (Check-ApiKey)) {
        Write-Color "Error: No API key configured" -Color Red
        exit 1
    }

    . $ConfigFile

    # Set environment variables for this session only
    $env:ANTHROPIC_AUTH_TOKEN = $global:ZAI_API_KEY
    $env:ANTHROPIC_BASE_URL = "https://api.z.ai/api/anthropic"
    $env:API_TIMEOUT_MS = "3000000"

    # Launch Claude
    if ($Arguments) {
        & claude @Arguments
    } else {
        & claude
    }
}

# Parse command line arguments
if ($args -contains "--version" -or $args -contains "-v") {
    Write-Host "Claude-GLM Bridge v$Version"
    exit 0
}

if ($args -contains "--reset") {
    if (Test-Path $ConfigFile) {
        Remove-Item $ConfigFile -Force
    }
    Write-Color "Z.AI configuration reset. Run 'zai' to reconfigure." -Color Green
    Write-Color "Your Claude Max settings are unaffected." -Color DarkGray
    exit 0
}

if ($args -contains "--help" -or $args -contains "-h") {
    Write-Host "Claude-GLM Bridge v$Version"
    Write-Host "Launch Claude Code with Z.AI GLM-4.7 API"
    Write-Host ""
    Write-Host "Usage: zai [options]"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  --direct       Skip menu and launch Claude directly"
    Write-Host "  --reset        Reset Z.AI API key configuration"
    Write-Host "  -v, --version  Show version"
    Write-Host "  -h, --help     Show this help message"
    Write-Host ""
    Write-Host "Note: This does NOT interfere with your Claude Max account."
    Write-Host "      Use 'claude' for Max, 'zai' for Z.AI."
    Write-Host ""
    Write-Host "Repository: https://github.com/Achitokun14/GLM-to-Claude-script"
    exit 0
}

# Main execution
if (-not (Check-ApiKey)) {
    First-RunSetup
}

if ($args -contains "--direct") {
    $filteredArgs = $args | Where-Object { $_ -ne "--direct" }
    Launch-Claude -Arguments $filteredArgs
} else {
    Show-Menu
}
