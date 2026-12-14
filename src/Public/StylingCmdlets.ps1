# Public Color, Style, and Theme cmdlets

function New-PSTUIColor {
    <#
    .SYNOPSIS
        Creates a PstuiColor from a named color, hex string, RGB components, or 256-color index.
    .DESCRIPTION
        Produces a PstuiColor object supporting named 16 colors, 8-bit indexed colors, 24-bit RGB,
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
        PstuiColor
    .EXAMPLE
        New-PSTUIColor -Hex '#38BDF8'
    .EXAMPLE
        New-PSTUIColor -Name 'LightCyan'
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    [OutputType([PstuiColor])]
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
        'Rgb' { return [PstuiColor]::Rgb($R, $G, $B) }
        'Indexed' { return [PstuiColor]::Indexed($Index) }
        'Hex' { return [PstuiColor]::FromHex($Hex) }
        default { return [PstuiColor]::Parse($Name) }
    }
    return [PstuiColor]::Reset()
}

function New-PSTUIStyle {
    <#
    .SYNOPSIS
        Creates a PstuiStyle combining foreground, background, underline colors, and text modifiers.
    .DESCRIPTION
        Builds an incremental PstuiStyle supporting foreground/background colors (strings, hex, or PstuiColor)
        plus text modifiers (Bold, Dim, Italic, Underlined, Reversed, CrossedOut, etc.).
    .PARAMETER Foreground
        Foreground color (PstuiColor or color string).
    .PARAMETER Background
        Background color (PstuiColor or color string).
    .PARAMETER UnderlineColor
        Underline color (PstuiColor or color string).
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
        Explicit PstuiModifier bitmask to add.
    .PARAMETER RemoveModifier
        Explicit PstuiModifier bitmask to subtract when patching.
    .PARAMETER Reset
        Creates a reset style clearing colors and modifiers.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiStyle
    .EXAMPLE
        New-PSTUIStyle -Foreground Cyan -Background '#0F172A' -Bold
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiStyle])]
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
        [PstuiModifier]$Modifier = [PstuiModifier]::None,

        [Parameter()]
        [PstuiModifier]$RemoveModifier = [PstuiModifier]::None,

        [Parameter()]
        [switch]$Reset
    )

    if ($Reset) {
        return [PstuiStyle]::Reset()
    }

    $resolveColor = {
        param([object]$val)
        if ($val -is [PstuiColor]) { return $val }
        return [PstuiColor]::Parse([string]$val)
    }

    $style = [PstuiStyle]::Default()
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
    if ($Bold) { $addBits = $addBits -bor [int][PstuiModifier]::Bold }
    if ($Dim) { $addBits = $addBits -bor [int][PstuiModifier]::Dim }
    if ($Italic) { $addBits = $addBits -bor [int][PstuiModifier]::Italic }
    if ($Underlined) { $addBits = $addBits -bor [int][PstuiModifier]::Underlined }
    if ($Reversed) { $addBits = $addBits -bor [int][PstuiModifier]::Reversed }
    if ($CrossedOut) { $addBits = $addBits -bor [int][PstuiModifier]::CrossedOut }

    if ($addBits -ne 0) {
        $style = $style.WithModifier([PstuiModifier]$addBits)
    }
    if ($RemoveModifier -ne [PstuiModifier]::None) {
        $style = $style.WithoutModifier($RemoveModifier)
    }
    return $style
}

function New-PSTUITheme {
    <#
    .SYNOPSIS
        Creates a custom PstuiTheme cloned from a base preset with optional token overrides.
    .DESCRIPTION
        Builds a reusable theme with semantic style tokens (Primary, Border, Title, Selection,
        Input, Button, Info, Success, Warning, Error, etc.) and registers it if named.
    .PARAMETER Name
        Theme name.
    .PARAMETER BasePreset
        Base theme preset to clone ('Default', 'Dark', 'Light', 'HighContrast').
    .PARAMETER Tokens
        Hashtable mapping PstuiTheme property names (or custom token keys) to PstuiStyle values.
    .PARAMETER Register
        Registers the theme in the module theme catalog.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTheme
    .EXAMPLE
        $theme = New-PSTUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{ Primary = (New-PSTUIStyle -Foreground '#22D3EE' -Bold) } -Register
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTheme])]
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
        'Dark' { [PstuiTheme]::CreateDark() }
        'Light' { [PstuiTheme]::CreateLight() }
        'HighContrast' { [PstuiTheme]::CreateHighContrast() }
        default { [PstuiTheme]::new() }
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
        $script:PSTUIThemes[$Name] = $theme
    }
    return $theme
}

function Get-PSTUITheme {
    <#
    .SYNOPSIS
        Retrieves the active PSTUI theme or a named preset/registered theme.
    .DESCRIPTION
        Returns the current global default theme or looks up a theme by name from the theme registry.
    .PARAMETER Name
        Optional theme name ('Default', 'Dark', 'Light', 'HighContrast', or custom registered name).
    .PARAMETER ListAvailable
        Returns all registered theme names and objects.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTheme
    .EXAMPLE
        Get-PSTUITheme -Name Dark
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTheme])]
    param(
        [Parameter(Position = 0)]
        [string]$Name,

        [Parameter()]
        [switch]$ListAvailable
    )

    if ($ListAvailable) {
        return @($script:PSTUIThemes.Values)
    }
    if ([string]::IsNullOrWhiteSpace($Name)) {
        return $script:PSTUICurrentTheme
    }
    if ($script:PSTUIThemes.ContainsKey($Name)) {
        return $script:PSTUIThemes[$Name]
    }
    throw (New-PSTUIErrorRecord -Message "Theme '$Name' was not found." -ErrorId 'PSTUI.ThemeNotFound' -Category ObjectNotFound -TargetObject $Name)
}

function Set-PSTUITheme {
    <#
    .SYNOPSIS
        Sets the active default PSTUI theme.
    .DESCRIPTION
        Selects an existing theme by name or sets a custom PstuiTheme object as the active theme.
    .PARAMETER Theme
        A PstuiTheme instance or registered theme name.
    .INPUTS
        Object (Theme)
    .OUTPUTS
        PstuiTheme
    .EXAMPLE
        Set-PSTUITheme -Theme 'Dark'
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/styling
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([PstuiTheme])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNull()]
        [object]$Theme
    )

    process {
        $resolved = if ($Theme -is [PstuiTheme]) {
            $Theme
        }
        elseif ($script:PSTUIThemes.ContainsKey([string]$Theme)) {
            $script:PSTUIThemes[[string]$Theme]
        }
        else {
            throw (New-PSTUIErrorRecord -Message "Theme '$Theme' was not found." -ErrorId 'PSTUI.ThemeNotFound' -Category ObjectNotFound -TargetObject $Theme)
        }

        if ($PSCmdlet.ShouldProcess($resolved.Name, 'Set active PSTUI theme')) {
            $script:PSTUICurrentTheme = $resolved
            return $resolved
        }
    }
}
