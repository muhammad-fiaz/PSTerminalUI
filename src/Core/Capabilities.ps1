# Cross-platform operating system and terminal capability detection

class PsterminalUiTerminalCapabilities {
    [string]$OperatingSystem
    [string]$TerminalProgram
    [string]$Term
    [bool]$IsWindows
    [bool]$IsLinux
    [bool]$IsMacOS
    [bool]$IsInteractive
    [bool]$IsInputRedirected
    [bool]$IsOutputRedirected
    [bool]$SupportsAnsiVt
    [bool]$SupportsUnicode
    [bool]$SupportsAlternateScreen
    [bool]$SupportsMouse
    [bool]$SupportsBracketedPaste
    [bool]$SupportsSynchronizedOutput
    [bool]$NoColor
    [PsterminalUiColorDepth]$ColorDepth
    [PsterminalUiSize]$DetectedSize

    PsterminalUiTerminalCapabilities() {
        $this.OperatingSystem = 'Unknown'
        $this.TerminalProgram = ''
        $this.Term = ''
        $this.ColorDepth = [PsterminalUiColorDepth]::Ansi16
        $this.DetectedSize = [PsterminalUiSize]::new(80, 24)
    }

    [bool] HasTrueColor() {
        return $this.ColorDepth -eq [PsterminalUiColorDepth]::TrueColor
    }

    [bool] Has256Colors() {
        return [int]$this.ColorDepth -ge [int][PsterminalUiColorDepth]::Ansi256
    }

    [bool] HasColor() {
        return $this.ColorDepth -ne [PsterminalUiColorDepth]::None
    }
}

function Get-PSTerminalUISafeConsoleSize {
    [CmdletBinding()]
    [OutputType([PsterminalUiSize])]
    param(
        [Parameter()]
        [int]$FallbackWidth = 80,

        [Parameter()]
        [int]$FallbackHeight = 24
    )

    try {
        if (-not [System.Console]::IsOutputRedirected) {
            $w = [System.Console]::WindowWidth
            $h = [System.Console]::WindowHeight
            if ($w -gt 0 -and $h -gt 0) {
                return [PsterminalUiSize]::new($w, $h)
            }
        }
    }
    catch {
        Write-PSTerminalUIDiagnosticInternal -Category 'Capabilities' -Message 'Console WindowWidth/WindowHeight query failed; using fallback dimensions.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
    }

    $envCols = 0
    $envLines = 0
    if ([int]::TryParse($env:COLUMNS, [ref]$envCols) -and [int]::TryParse($env:LINES, [ref]$envLines)) {
        if ($envCols -gt 0 -and $envLines -gt 0) {
            return [PsterminalUiSize]::new($envCols, $envLines)
        }
    }

    return [PsterminalUiSize]::new($FallbackWidth, $FallbackHeight)
}

function Resolve-PSTerminalUITerminalCapability {
    [CmdletBinding()]
    [OutputType([PsterminalUiTerminalCapabilities])]
    param(
        [Parameter()]
        [hashtable]$EnvironmentOverride,

        [Parameter()]
        [Nullable[bool]]$InteractiveOverride,

        [Parameter()]
        [Nullable[bool]]$InputRedirectedOverride,

        [Parameter()]
        [Nullable[bool]]$OutputRedirectedOverride
    )

    $getEnv = {
        param([string]$name)
        if ($null -ne $EnvironmentOverride) {
            if ($EnvironmentOverride.ContainsKey($name)) {
                return [string]$EnvironmentOverride[$name]
            }
            return ''
        }
        return [System.Environment]::GetEnvironmentVariable($name)
    }

    $caps = [PsterminalUiTerminalCapabilities]::new()
    $caps.IsWindows = [System.OperatingSystem]::IsWindows()
    $caps.IsLinux = [System.OperatingSystem]::IsLinux()
    $caps.IsMacOS = [System.OperatingSystem]::IsMacOS()

    if ($caps.IsWindows) { $caps.OperatingSystem = 'Windows' }
    elseif ($caps.IsLinux) { $caps.OperatingSystem = 'Linux' }
    elseif ($caps.IsMacOS) { $caps.OperatingSystem = 'macOS' }

    $inRedir = if ($null -ne $InputRedirectedOverride) { [bool]$InputRedirectedOverride } else { [System.Console]::IsInputRedirected }
    $outRedir = if ($null -ne $OutputRedirectedOverride) { [bool]$OutputRedirectedOverride } else { [System.Console]::IsOutputRedirected }
    $caps.IsInputRedirected = $inRedir
    $caps.IsOutputRedirected = $outRedir
    $caps.IsInteractive = if ($null -ne $InteractiveOverride) {
        [bool]$InteractiveOverride
    }
    else {
        (-not $inRedir) -and (-not $outRedir)
    }

    $term = (& $getEnv 'TERM')
    $termProgram = (& $getEnv 'TERM_PROGRAM')
    $colorTerm = (& $getEnv 'COLORTERM')
    $wtSession = (& $getEnv 'WT_SESSION')
    $noColor = (& $getEnv 'NO_COLOR')
    $conEmuAnsi = (& $getEnv 'ConEmuANSI')
    $lang = (& $getEnv 'LANG')
    $lcAll = (& $getEnv 'LC_ALL')
    $lcCtype = (& $getEnv 'LC_CTYPE')
    $kittyId = (& $getEnv 'KITTY_WINDOW_ID')
    $weztermPane = (& $getEnv 'WEZTERM_PANE')

    $caps.Term = if ($null -ne $term) { $term } else { '' }
    $caps.TerminalProgram = if (-not [string]::IsNullOrWhiteSpace($termProgram)) {
        $termProgram
    }
    elseif (-not [string]::IsNullOrWhiteSpace($wtSession)) {
        'WindowsTerminal'
    }
    elseif (-not [string]::IsNullOrWhiteSpace($kittyId)) {
        'kitty'
    }
    elseif (-not [string]::IsNullOrWhiteSpace($weztermPane)) {
        'WezTerm'
    }
    else {
        ''
    }

    $caps.NoColor = -not [string]::IsNullOrEmpty($noColor)

    $isDumbTerm = $caps.Term.Equals('dumb', [System.StringComparison]::OrdinalIgnoreCase)

    # Determine ANSI/VT capability
    if ($isDumbTerm) {
        $caps.SupportsAnsiVt = $false
    }
    elseif ($caps.IsLinux -or $caps.IsMacOS) {
        $caps.SupportsAnsiVt = $true
    }
    elseif ($caps.IsWindows) {
        # PowerShell 7+ on Windows 10/11 enables VT processing on modern terminals (Windows Terminal, ConPTY, VS Code, ConEmu).
        $osVer = [System.Environment]::OSVersion.Version
        $hasModernWin = $osVer.Major -ge 10
        $hasAnsiHint = (-not [string]::IsNullOrWhiteSpace($wtSession)) -or
            ($conEmuAnsi -eq 'ON') -or
            ($caps.TerminalProgram -match 'vscode|WezTerm|Alacritty|mintty') -or
            (-not [string]::IsNullOrWhiteSpace($caps.Term))
        $caps.SupportsAnsiVt = $hasModernWin -or $hasAnsiHint
    }

    # Check PowerShell $PSStyle.OutputRendering if present
    $psStyleVar = Get-Variable -Name PSStyle -ErrorAction SilentlyContinue
    if ($null -ne $psStyleVar -and $null -ne $psStyleVar.Value) {
        if ($psStyleVar.Value.OutputRendering -eq 'PlainText') {
            $caps.NoColor = $true
        }
    }

    # Determine color depth
    if ($caps.NoColor -or $isDumbTerm -or (-not $caps.SupportsAnsiVt)) {
        $caps.ColorDepth = [PsterminalUiColorDepth]::None
    }
    elseif ($caps.TerminalProgram -eq 'Apple_Terminal') {
        # macOS Terminal.app does not reliably render 24-bit TrueColor; 256-color is the safe upper bound.
        $caps.ColorDepth = [PsterminalUiColorDepth]::Ansi256
    }
    elseif ($colorTerm -match '^(truecolor|24bit)$' -or
        (-not [string]::IsNullOrWhiteSpace($wtSession)) -or
        (-not [string]::IsNullOrWhiteSpace($kittyId)) -or
        (-not [string]::IsNullOrWhiteSpace($weztermPane)) -or
        ($caps.TerminalProgram -match '^(iTerm\.app|WezTerm|vscode|Alacritty|ghostty|rio|WarpTerminal)$') -or
        ($caps.Term -match '(direct|truecolor)')) {
        $caps.ColorDepth = [PsterminalUiColorDepth]::TrueColor
    }
    elseif ($caps.Term -match '256color') {
        $caps.ColorDepth = [PsterminalUiColorDepth]::Ansi256
    }
    elseif ($caps.IsWindows -and $caps.SupportsAnsiVt) {
        # Windows 10 1703+ ConPTY supports 24-bit RGB; default to TrueColor if modern Windows console and not disabled.
        if ([System.Environment]::OSVersion.Version.Major -ge 10) {
            $caps.ColorDepth = [PsterminalUiColorDepth]::TrueColor
        }
        else {
            $caps.ColorDepth = [PsterminalUiColorDepth]::Ansi16
        }
    }
    else {
        $caps.ColorDepth = [PsterminalUiColorDepth]::Ansi16
    }

    # Unicode support detection
    $encodingName = ''
    try {
        $encodingName = [System.Console]::OutputEncoding.WebName
    }
    catch {
        $encodingName = ''
    }
    $localeStr = "$lcAll $lcCtype $lang"
    $caps.SupportsUnicode = ($encodingName -match 'utf') -or
        ($localeStr -match 'UTF-?8') -or
        (-not [string]::IsNullOrWhiteSpace($wtSession)) -or
        $caps.IsMacOS

    # Interactive terminal features
    $caps.SupportsAlternateScreen = $caps.SupportsAnsiVt -and (-not $isDumbTerm)
    $caps.SupportsMouse = $caps.SupportsAnsiVt -and (-not $isDumbTerm)
    $caps.SupportsBracketedPaste = $caps.SupportsAnsiVt -and (-not $isDumbTerm)
    $caps.SupportsSynchronizedOutput = $caps.SupportsAnsiVt -and (
        (-not [string]::IsNullOrWhiteSpace($wtSession)) -or
        (-not [string]::IsNullOrWhiteSpace($kittyId)) -or
        (-not [string]::IsNullOrWhiteSpace($weztermPane)) -or
        ($caps.TerminalProgram -match 'iTerm\.app|WezTerm|Alacritty|ghostty|vscode')
    )

    $caps.DetectedSize = Get-PSTerminalUISafeConsoleSize
    return $caps
}

