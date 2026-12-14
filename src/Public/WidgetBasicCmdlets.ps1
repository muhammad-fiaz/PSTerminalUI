# Public cmdlets for Basic Widgets: Block, TextWidget, Paragraph, Spacer, Separator, Clear

function New-PSTUIBlock {
    <#
    .SYNOPSIS
        Creates a PstuiBlock container widget with optional borders, titles, padding, and shadow.
    .DESCRIPTION
        A Block draws borders, titles, background styles, and internal padding around a region
        and computes the available inner rectangle via .Inner($area).
    .PARAMETER Title
        Optional top title (string or PstuiLine).
    .PARAMETER BottomTitle
        Optional bottom title (string or PstuiLine).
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
        Internal PstuiPadding inside the borders.
    .PARAMETER MergeStrategy
        Box-drawing character merge strategy (Replace, Exact, Fuzzy).
    .PARAMETER Shadow
        Draws a dimmed drop shadow behind the block.
    .PARAMETER Ascii
        Uses ASCII border glyphs instead of Unicode box-drawing glyphs.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiBlock
    .EXAMPLE
        New-PSTUIBlock -Title 'Dashboard' -Borders All -BorderType Rounded
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiBlock])]
    param(
        [Parameter(Position = 0)]
        [object]$Title,

        [Parameter()]
        [object]$BottomTitle,

        [Parameter()]
        [PstuiBorders]$Borders = [PstuiBorders]::All,

        [Parameter()]
        [PstuiBorderType]$BorderType = [PstuiBorderType]::Plain,

        [Parameter()]
        [PstuiStyle]$BorderStyle,

        [Parameter()]
        [PstuiStyle]$TitleStyle,

        [Parameter()]
        [PstuiAlignment]$TitleAlignment = [PstuiAlignment]::Left,

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [PstuiPadding]$Padding,

        [Parameter()]
        [PstuiMergeStrategy]$MergeStrategy = [PstuiMergeStrategy]::Replace,

        [Parameter()]
        [switch]$Shadow,

        [Parameter()]
        [switch]$Ascii
    )

    $b = [PstuiBlock]::new()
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
    if ($null -ne $Title) { $b.AddTitle($Title, [PstuiTitlePosition]::Top, $null) }
    if ($null -ne $BottomTitle) { $b.AddTitle($BottomTitle, [PstuiTitlePosition]::Bottom, $null) }
    return $b
}

function New-PSTUITextWidget {
    <#
    .SYNOPSIS
        Creates a lightweight Text display widget.
    .DESCRIPTION
        Renders single or multi-line PstuiText with optional alignment and style.
    .PARAMETER Text
        Text content (string, PstuiLine, or PstuiText).
    .PARAMETER Alignment
        Horizontal alignment.
    .PARAMETER Style
        Base text style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTextWidget
    .EXAMPLE
        New-PSTUITextWidget -Text 'Ready' -Alignment Center
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTextWidget])]
    param(
        [Parameter(Position = 0)]
        [object]$Text = '',

        [Parameter()]
        [PstuiAlignment]$Alignment = [PstuiAlignment]::Left,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $w = [PstuiTextWidget]::new($Text)
    $w.Alignment = $Alignment
    if ($null -ne $Style) { $w.Style = $Style }
    return $w
}

function New-PSTUIParagraph {
    <#
    .SYNOPSIS
        Creates a Paragraph widget with optional word wrapping, alignment, scrolling, and Block frame.
    .DESCRIPTION
        Displays rich text across multiple lines with optional word-boundary reflow, trimming,
        horizontal/vertical scrolling, and a framing PstuiBlock.
    .PARAMETER Text
        Paragraph text (string, PstuiLine, or PstuiText).
    .PARAMETER Block
        Optional PstuiBlock surrounding the paragraph.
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
        PstuiParagraph
    .EXAMPLE
        New-PSTUIParagraph -Text 'Hello world' -Wrap -Block (New-PSTUIBlock -Title 'Info')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiParagraph])]
    param(
        [Parameter(Position = 0)]
        [object]$Text = '',

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [switch]$Wrap,

        [Parameter()]
        [switch]$NoTrim,

        [Parameter()]
        [PstuiAlignment]$Alignment = [PstuiAlignment]::Left,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ScrollY = 0,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ScrollX = 0,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $p = [PstuiParagraph]::new($Text)
    $p.Block = $Block
    $p.Wrap = [bool]$Wrap
    $p.Trim = -not [bool]$NoTrim
    $p.Alignment = $Alignment
    $p.ScrollY = $ScrollY
    $p.ScrollX = $ScrollX
    if ($null -ne $Style) { $p.Style = $Style }
    return $p
}

function New-PSTUISpacer {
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
        PstuiSpacer
    .EXAMPLE
        New-PSTUISpacer -Size 2
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiSpacer])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 65535)]
        [int]$Size = 1,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $s = [PstuiSpacer]::new($Size)
    if ($null -ne $Style) { $s.Style = $Style }
    return $s
}

function New-PSTUISeparator {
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
        PstuiSeparator
    .EXAMPLE
        New-PSTUISeparator -Label 'Section'
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiSeparator])]
    param(
        [Parameter()]
        [PstuiOrientation]$Orientation = [PstuiOrientation]::Horizontal,

        [Parameter(Position = 0)]
        [string]$Label = '',

        [Parameter()]
        [PstuiAlignment]$LabelAlignment = [PstuiAlignment]::Center,

        [Parameter()]
        [string]$Symbol = '',

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [PstuiStyle]$LabelStyle,

        [Parameter()]
        [switch]$Ascii
    )

    $sep = [PstuiSeparator]::new()
    $sep.Orientation = $Orientation
    $sep.Label = $Label
    $sep.LabelAlignment = $LabelAlignment
    $sep.Symbol = $Symbol
    $sep.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $sep.Style = $Style }
    if ($null -ne $LabelStyle) { $sep.LabelStyle = $LabelStyle }
    return $sep
}

function New-PSTUIClear {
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
        PstuiClear
    .EXAMPLE
        New-PSTUIClear
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiClear])]
    param(
        [Parameter()]
        [string]$FillSymbol = ' ',

        [Parameter()]
        [PstuiStyle]$Style
    )

    $c = [PstuiClear]::new()
    $c.FillSymbol = $FillSymbol
    if ($null -ne $Style) { $c.Style = $Style }
    return $c
}
