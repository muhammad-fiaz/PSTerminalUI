# Public Color, Style, and Theme cmdlets

function New-PSTerminalUIColor {
    <#
    .SYNOPSIS
        Creates a PsterminalUiColor from a named color, hex string, RGB components, or 256-color index.
    .DESCRIPTION
        Produces a PsterminalUiColor object supporting named 16 colors, 8-bit indexed colors, 24-bit RGB,
        hex codes (#RGB / #RRGGBB), and automatic terminal capability downsampling.
    .PARAMETER Name
        Named or string color specification (e.g. 'Cyan', 'bright red', '#38BDF8', 'rgb(10,20,30)').
    .PARAMETER R
        Red channel (0-255).
    .PARAMETER G
        Green channel (0-255).
    .PARAMETER B
        Blue channel (0-255).
    .PARAMETER Index
        8-bit xterm-256 palette index (0-255).
    .PARAMETER Hex
        Hexadecimal color string (#RGB or #RRGGBB).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiColor
    .EXAMPLE
        New-PSTerminalUIColor -Hex '#38BDF8'
    .EXAMPLE
        New-PSTerminalUIColor -Name 'LightCyan'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    [OutputType([PsterminalUiColor])]
    param(
        [Parameter(Position = 0, ParameterSetName = 'Name')]
        [string]$Name = 'Reset',

        [Parameter(Mandatory, ParameterSetName = 'Rgb')]
        [ValidateRange(0, 255)]
        [byte]$R,

        [Parameter(Mandatory, ParameterSetName = 'Rgb')]
        [ValidateRange(0, 255)]
        [byte]$G,

        [Parameter(Mandatory, ParameterSetName = 'Rgb')]
        [ValidateRange(0, 255)]
        [byte]$B,

        [Parameter(Mandatory, ParameterSetName = 'Indexed')]
        [ValidateRange(0, 255)]
        [byte]$Index,

        [Parameter(Mandatory, ParameterSetName = 'Hex')]
        [ValidateNotNullOrEmpty()]
        [string]$Hex
    )

    switch ($PSCmdlet.ParameterSetName) {
        'Rgb' { return [PsterminalUiColor]::Rgb($R, $G, $B) }
        'Indexed' { return [PsterminalUiColor]::Indexed($Index) }
        'Hex' { return [PsterminalUiColor]::FromHex($Hex) }
        default { return [PsterminalUiColor]::Parse($Name) }
    }
    return [PsterminalUiColor]::Reset()
}

function New-PSTerminalUIStyle {
    <#
    .SYNOPSIS
        Creates a PsterminalUiStyle combining foreground, background, underline colors, and text modifiers.
    .DESCRIPTION
        Builds an incremental PsterminalUiStyle supporting foreground/background colors (strings, hex, or PsterminalUiColor)
        plus text modifiers (Bold, Dim, Italic, Underlined, Reversed, CrossedOut, etc.).
    .PARAMETER Foreground
        Foreground color (PsterminalUiColor or color string).
    .PARAMETER Background
        Background color (PsterminalUiColor or color string).
    .PARAMETER UnderlineColor
        Underline color (PsterminalUiColor or color string).
    .PARAMETER Bold
        Enables bold text modifier.
    .PARAMETER Dim
        Enables dim text modifier.
    .PARAMETER Italic
        Enables italic text modifier.
    .PARAMETER Underlined
        Enables underlined text modifier.
    .PARAMETER Reversed
        Enables reversed foreground/background colors.
    .PARAMETER CrossedOut
        Enables strikethrough text modifier.
    .PARAMETER Modifier
        Explicit PsterminalUiModifier bitmask to add.
    .PARAMETER RemoveModifier
        Explicit PsterminalUiModifier bitmask to subtract when patching.
    .PARAMETER Reset
        Creates a reset style clearing colors and modifiers.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiStyle
    .EXAMPLE
        New-PSTerminalUIStyle -Foreground Cyan -Background '#0F172A' -Bold
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiStyle])]
    param(
        [Parameter()]
        [object]$Foreground,

        [Parameter()]
        [object]$Background,

        [Parameter()]
        [object]$UnderlineColor,

        [Parameter()]
        [switch]$Bold,

        [Parameter()]
        [switch]$Dim,

        [Parameter()]
        [switch]$Italic,

        [Parameter()]
        [switch]$Underlined,

        [Parameter()]
        [switch]$Reversed,

        [Parameter()]
        [switch]$CrossedOut,

        [Parameter()]
        [PsterminalUiModifier]$Modifier = [PsterminalUiModifier]::None,

        [Parameter()]
        [PsterminalUiModifier]$RemoveModifier = [PsterminalUiModifier]::None,

        [Parameter()]
        [switch]$Reset
    )

    if ($Reset) {
        return [PsterminalUiStyle]::Reset()
    }

    $resolveColor = {
        param([object]$val)
        if ($val -is [PsterminalUiColor]) { return $val }
        return [PsterminalUiColor]::Parse([string]$val)
    }

    $style = [PsterminalUiStyle]::Default()
    if ($null -ne $Foreground) {
        $style = $style.WithFg((& $resolveColor $Foreground))
    }
    if ($null -ne $Background) {
        $style = $style.WithBg((& $resolveColor $Background))
    }
    if ($null -ne $UnderlineColor) {
        $style = $style.WithUnderlineColor((& $resolveColor $UnderlineColor))
    }

    $addBits = [int]$Modifier
    if ($Bold) { $addBits = $addBits -bor [int][PsterminalUiModifier]::Bold }
    if ($Dim) { $addBits = $addBits -bor [int][PsterminalUiModifier]::Dim }
    if ($Italic) { $addBits = $addBits -bor [int][PsterminalUiModifier]::Italic }
    if ($Underlined) { $addBits = $addBits -bor [int][PsterminalUiModifier]::Underlined }
    if ($Reversed) { $addBits = $addBits -bor [int][PsterminalUiModifier]::Reversed }
    if ($CrossedOut) { $addBits = $addBits -bor [int][PsterminalUiModifier]::CrossedOut }

    if ($addBits -ne 0) {
        $style = $style.WithModifier([PsterminalUiModifier]$addBits)
    }
    if ($RemoveModifier -ne [PsterminalUiModifier]::None) {
        $style = $style.WithoutModifier($RemoveModifier)
    }
    return $style
}

function New-PSTerminalUITheme {
    <#
    .SYNOPSIS
        Creates a custom PsterminalUiTheme cloned from a base preset with optional token overrides.
    .DESCRIPTION
        Builds a reusable theme with semantic style tokens (Primary, Border, Title, Selection,
        Input, Button, Info, Success, Warning, Error, etc.) and registers it if named.
    .PARAMETER Name
        Theme name.
    .PARAMETER BasePreset
        Base theme preset to clone ('Default', 'Dark', 'Light', 'HighContrast').
    .PARAMETER Tokens
        Hashtable mapping PsterminalUiTheme property names (or custom token keys) to PsterminalUiStyle values.
    .PARAMETER Register
        Registers the theme in the module theme catalog.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiTheme
    .EXAMPLE
        $theme = New-PSTerminalUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{ Primary = (New-PSTerminalUIStyle -Foreground '#22D3EE' -Bold) } -Register
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTheme])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter()]
        [ValidateSet('Default', 'Dark', 'Light', 'HighContrast')]
        [string]$BasePreset = 'Default',

        [Parameter()]
        [hashtable]$Tokens,

        [Parameter()]
        [switch]$Register
    )

    $theme = switch ($BasePreset) {
        'Dark' { [PsterminalUiTheme]::CreateDark() }
        'Light' { [PsterminalUiTheme]::CreateLight() }
        'HighContrast' { [PsterminalUiTheme]::CreateHighContrast() }
        default { [PsterminalUiTheme]::new() }
    }
    $theme.Name = $Name

    if ($null -ne $Tokens) {
        $props = $theme.PSObject.Properties.Name
        foreach ($kvp in $Tokens.GetEnumerator()) {
            if ($props -contains $kvp.Key) {
                $theme.$($kvp.Key) = $kvp.Value
            }
            else {
                $theme.Custom[$kvp.Key] = $kvp.Value
            }
        }
    }

    if ($Register) {
        $script:PSTerminalUIThemes[$Name] = $theme
    }
    return $theme
}

function Get-PSTerminalUITheme {
    <#
    .SYNOPSIS
        Retrieves the active PSTerminalUI theme or a named preset/registered theme.
    .DESCRIPTION
        Returns the current global default theme or looks up a theme by name from the theme registry.
    .PARAMETER Name
        Optional theme name ('Default', 'Dark', 'Light', 'HighContrast', or custom registered name).
    .PARAMETER ListAvailable
        Returns all registered theme names and objects.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiTheme
    .EXAMPLE
        Get-PSTerminalUITheme -Name Dark
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTheme])]
    param(
        [Parameter(Position = 0)]
        [string]$Name,

        [Parameter()]
        [switch]$ListAvailable
    )

    if ($ListAvailable) {
        return @($script:PSTerminalUIThemes.Values)
    }
    if ([string]::IsNullOrWhiteSpace($Name)) {
        return $script:PSTerminalUICurrentTheme
    }
    if ($script:PSTerminalUIThemes.ContainsKey($Name)) {
        return $script:PSTerminalUIThemes[$Name]
    }
    throw (New-PSTerminalUIErrorRecord -Message "Theme '$Name' was not found." -ErrorId 'PSTerminalUI.ThemeNotFound' -Category ObjectNotFound -TargetObject $Name)
}

function Set-PSTerminalUITheme {
    <#
    .SYNOPSIS
        Sets the active default PSTerminalUI theme.
    .DESCRIPTION
        Selects an existing theme by name or sets a custom PsterminalUiTheme object as the active theme.
    .PARAMETER Theme
        A PsterminalUiTheme instance or registered theme name.
    .INPUTS
        Object (Theme)
    .OUTPUTS
        PsterminalUiTheme
    .EXAMPLE
        Set-PSTerminalUITheme -Theme 'Dark'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([PsterminalUiTheme])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNull()]
        [object]$Theme
    )

    process {
        $resolved = if ($Theme -is [PsterminalUiTheme]) {
            $Theme
        }
        elseif ($script:PSTerminalUIThemes.ContainsKey([string]$Theme)) {
            $script:PSTerminalUIThemes[[string]$Theme]
        }
        else {
            throw (New-PSTerminalUIErrorRecord -Message "Theme '$Theme' was not found." -ErrorId 'PSTerminalUI.ThemeNotFound' -Category ObjectNotFound -TargetObject $Theme)
        }

        if ($PSCmdlet.ShouldProcess($resolved.Name, 'Set active PSTerminalUI theme')) {
            $script:PSTerminalUICurrentTheme = $resolved
            return $resolved
        }
    }
}
