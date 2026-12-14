# Public cmdlets for Basic Widgets: Block, TextWidget, Paragraph, Spacer, Separator, Clear

function New-PSTerminalUIBlock {
    <#
    .SYNOPSIS
        Creates a PsterminalUiBlock container widget with optional borders, titles, padding, and shadow.
    .DESCRIPTION
        A Block draws borders, titles, background styles, and internal padding around a region
        and computes the available inner rectangle via .Inner($area).
    .PARAMETER Title
        Optional top title (string or PsterminalUiLine).
    .PARAMETER BottomTitle
        Optional bottom title (string or PsterminalUiLine).
    .PARAMETER Borders
        Visible border sides (None, Top, Right, Bottom, Left, All).
    .PARAMETER BorderType
        Border symbol set (Plain, Rounded, Double, Thick, Dashed, Quadrant, Ascii).
    .PARAMETER BorderStyle
        Style applied to border symbols.
    .PARAMETER TitleStyle
        Style applied to titles.
    .PARAMETER TitleAlignment
        Default alignment for titles (Left, Center, Right).
    .PARAMETER Style
        Base style of the block area.
    .PARAMETER Padding
        Internal PsterminalUiPadding inside the borders.
    .PARAMETER MergeStrategy
        Box-drawing character merge strategy (Replace, Exact, Fuzzy).
    .PARAMETER Shadow
        Draws a dimmed drop shadow behind the block.
    .PARAMETER Ascii
        Uses ASCII border glyphs instead of Unicode box-drawing glyphs.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiBlock
    .EXAMPLE
        New-PSTerminalUIBlock -Title 'Dashboard' -Borders All -BorderType Rounded
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiBlock])]
    param(
        [Parameter(Position = 0)]
        [object]$Title,

        [Parameter()]
        [object]$BottomTitle,

        [Parameter()]
        [PsterminalUiBorders]$Borders = [PsterminalUiBorders]::All,

        [Parameter()]
        [PsterminalUiBorderType]$BorderType = [PsterminalUiBorderType]::Plain,

        [Parameter()]
        [PsterminalUiStyle]$BorderStyle,

        [Parameter()]
        [PsterminalUiStyle]$TitleStyle,

        [Parameter()]
        [PsterminalUiAlignment]$TitleAlignment = [PsterminalUiAlignment]::Left,

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [PsterminalUiPadding]$Padding,

        [Parameter()]
        [PsterminalUiMergeStrategy]$MergeStrategy = [PsterminalUiMergeStrategy]::Replace,

        [Parameter()]
        [switch]$Shadow,

        [Parameter()]
        [switch]$Ascii
    )

    $b = [PsterminalUiBlock]::new()
    $b.Borders = $Borders
    $b.BorderType = $BorderType
    $b.TitleAlignment = $TitleAlignment
    $b.MergeStrategy = $MergeStrategy
    $b.Shadow = [bool]$Shadow
    $b.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $b.Style = $Style }
    if ($null -ne $BorderStyle) { $b.BorderStyle = $BorderStyle }
    if ($null -ne $TitleStyle) { $b.TitleStyle = $TitleStyle }
    if ($null -ne $Padding) { $b.Padding = $Padding }
    if ($null -ne $Title) { $b.AddTitle($Title, [PsterminalUiTitlePosition]::Top, $null) }
    if ($null -ne $BottomTitle) { $b.AddTitle($BottomTitle, [PsterminalUiTitlePosition]::Bottom, $null) }
    return $b
}

function New-PSTerminalUITextWidget {
    <#
    .SYNOPSIS
        Creates a lightweight Text display widget.
    .DESCRIPTION
        Renders single or multi-line PsterminalUiText with optional alignment and style.
    .PARAMETER Text
        Text content (string, PsterminalUiLine, or PsterminalUiText).
    .PARAMETER Alignment
        Horizontal alignment.
    .PARAMETER Style
        Base text style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiTextWidget
    .EXAMPLE
        New-PSTerminalUITextWidget -Text 'Ready' -Alignment Center
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTextWidget])]
    param(
        [Parameter(Position = 0)]
        [object]$Text = '',

        [Parameter()]
        [PsterminalUiAlignment]$Alignment = [PsterminalUiAlignment]::Left,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $w = [PsterminalUiTextWidget]::new($Text)
    $w.Alignment = $Alignment
    if ($null -ne $Style) { $w.Style = $Style }
    return $w
}

function New-PSTerminalUIParagraph {
    <#
    .SYNOPSIS
        Creates a Paragraph widget with optional word wrapping, alignment, scrolling, and Block frame.
    .DESCRIPTION
        Displays rich text across multiple lines with optional word-boundary reflow, trimming,
        horizontal/vertical scrolling, and a framing PsterminalUiBlock.
    .PARAMETER Text
        Paragraph text (string, PsterminalUiLine, or PsterminalUiText).
    .PARAMETER Block
        Optional PsterminalUiBlock surrounding the paragraph.
    .PARAMETER Wrap
        Enables word wrapping within the inner width.
    .PARAMETER NoTrim
        Preserves leading whitespace on wrapped lines when Wrap is enabled.
    .PARAMETER Alignment
        Horizontal text alignment.
    .PARAMETER ScrollY
        Vertical line scroll offset.
    .PARAMETER ScrollX
        Horizontal column scroll offset (when Wrap is disabled).
    .PARAMETER Style
        Base widget style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiParagraph
    .EXAMPLE
        New-PSTerminalUIParagraph -Text 'Hello world' -Wrap -Block (New-PSTerminalUIBlock -Title 'Info')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiParagraph])]
    param(
        [Parameter(Position = 0)]
        [object]$Text = '',

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [switch]$Wrap,

        [Parameter()]
        [switch]$NoTrim,

        [Parameter()]
        [PsterminalUiAlignment]$Alignment = [PsterminalUiAlignment]::Left,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ScrollY = 0,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ScrollX = 0,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $p = [PsterminalUiParagraph]::new($Text)
    $p.Block = $Block
    $p.Wrap = [bool]$Wrap
    $p.Trim = -not [bool]$NoTrim
    $p.Alignment = $Alignment
    $p.ScrollY = $ScrollY
    $p.ScrollX = $ScrollX
    if ($null -ne $Style) { $p.Style = $Style }
    return $p
}

function New-PSTerminalUISpacer {
    <#
    .SYNOPSIS
        Creates a Spacer widget for reserving empty space inside layouts.
    .DESCRIPTION
        A Spacer occupies space in Row/Column containers and optionally fills background style.
    .PARAMETER Size
        Preferred spacer length in terminal cells.
    .PARAMETER Style
        Optional background style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiSpacer
    .EXAMPLE
        New-PSTerminalUISpacer -Size 2
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSpacer])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 65535)]
        [int]$Size = 1,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $s = [PsterminalUiSpacer]::new($Size)
    if ($null -ne $Style) { $s.Style = $Style }
    return $s
}

function New-PSTerminalUISeparator {
    <#
    .SYNOPSIS
        Creates a horizontal or vertical Separator divider line.
    .DESCRIPTION
        Draws a dividing rule with an optional centered/aligned label.
    .PARAMETER Orientation
        Horizontal or Vertical rule orientation.
    .PARAMETER Label
        Optional text label embedded in a horizontal separator.
    .PARAMETER LabelAlignment
        Horizontal alignment of the label.
    .PARAMETER Symbol
        Custom divider glyph.
    .PARAMETER Style
        Line style.
    .PARAMETER LabelStyle
        Label text style.
    .PARAMETER Ascii
        Uses ASCII '-' / '|' characters instead of Unicode box drawing.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiSeparator
    .EXAMPLE
        New-PSTerminalUISeparator -Label 'Section'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSeparator])]
    param(
        [Parameter()]
        [PsterminalUiOrientation]$Orientation = [PsterminalUiOrientation]::Horizontal,

        [Parameter(Position = 0)]
        [string]$Label = '',

        [Parameter()]
        [PsterminalUiAlignment]$LabelAlignment = [PsterminalUiAlignment]::Center,

        [Parameter()]
        [string]$Symbol = '',

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [PsterminalUiStyle]$LabelStyle,

        [Parameter()]
        [switch]$Ascii
    )

    $sep = [PsterminalUiSeparator]::new()
    $sep.Orientation = $Orientation
    $sep.Label = $Label
    $sep.LabelAlignment = $LabelAlignment
    $sep.Symbol = $Symbol
    $sep.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $sep.Style = $Style }
    if ($null -ne $LabelStyle) { $sep.LabelStyle = $LabelStyle }
    return $sep
}

function New-PSTerminalUIClear {
    <#
    .SYNOPSIS
        Creates a Clear widget to reset or fill a region before rendering overlays.
    .DESCRIPTION
        Clears previously drawn cells inside the target rectangle, commonly used before rendering
        popups, modals, or tooltips.
    .PARAMETER FillSymbol
        Optional character to fill cleared cells (defaults to space).
    .PARAMETER Style
        Optional style applied to cleared cells.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiClear
    .EXAMPLE
        New-PSTerminalUIClear
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiClear])]
    param(
        [Parameter()]
        [string]$FillSymbol = ' ',

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $c = [PsterminalUiClear]::new()
    $c.FillSymbol = $FillSymbol
    if ($null -ne $Style) { $c.Style = $Style }
    return $c
}
