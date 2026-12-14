# Public cmdlets for Display Widgets: ProgressBar, Gauge, Sparkline, BarChart, Chart, Spinner, Status, Badge, Breadcrumb

function New-PSTerminalUIProgressBar {
    <#
    .SYNOPSIS
        Creates a linear ProgressBar widget.
    .DESCRIPTION
        Renders a horizontal progress bar with percentage display, optional label, and Unicode fractional blocks.
    .PARAMETER Percent
        Progress percentage from 0 to 100.
    .PARAMETER Ratio
        Progress ratio from 0.0 to 1.0 (overrides Percent when specified).
    .PARAMETER Label
        Optional text label beside the progress bar.
    .PARAMETER HidePercentage
        Hides the percentage suffix.
    .PARAMETER Ascii
        Uses ASCII '#' and '-' characters instead of Unicode blocks.
    .PARAMETER BarStyle
        Style for the filled bar segment.
    .PARAMETER TrackStyle
        Style for the unfilled track segment.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiProgressBar
    .EXAMPLE
        New-PSTerminalUIProgressBar -Percent 65 -Label 'Downloading'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiProgressBar])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 100)]
        [double]$Percent = 0,

        [Parameter()]
        [ValidateRange(0.0, 1.0)]
        [Nullable[double]]$Ratio,

        [Parameter()]
        [string]$Label = '',

        [Parameter()]
        [switch]$HidePercentage,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiStyle]$BarStyle,

        [Parameter()]
        [PsterminalUiStyle]$TrackStyle,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $pb = [PsterminalUiProgressBar]::new()
    if ($null -ne $Ratio) { $pb.Ratio = [double]$Ratio } else { $pb.SetPercent($Percent) }
    $pb.Label = $Label
    $pb.ShowPercentage = -not [bool]$HidePercentage
    $pb.UseUnicode = -not [bool]$Ascii
    if ($null -ne $BarStyle) { $pb.BarStyle = $BarStyle }
    if ($null -ne $TrackStyle) { $pb.TrackStyle = $TrackStyle }
    if ($null -ne $Style) { $pb.Style = $Style }
    return $pb
}

function New-PSTerminalUIGauge {
    <#
    .SYNOPSIS
        Creates a proportional Gauge widget with optional Block framing and centered label.
    .DESCRIPTION
        Displays a full-area progress gauge supporting percentage/ratio, 1/8th Unicode precision blocks,
        centered labels with contrast inversion, and optional Block borders.
    .PARAMETER Percent
        Completion percentage (0-100).
    .PARAMETER Ratio
        Completion ratio (0.0-1.0).
    .PARAMETER Label
        Custom centered label (defaults to '{percent}%').
    .PARAMETER UseUnicode
        Enables 1/8th cell fractional Unicode blocks.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER GaugeStyle
        Style applied to the gauge bar.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiGauge
    .EXAMPLE
        New-PSTerminalUIGauge -Percent 72 -UseUnicode -Block (New-PSTerminalUIBlock -Title 'CPU')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiGauge])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 100)]
        [double]$Percent = 0,

        [Parameter()]
        [ValidateRange(0.0, 1.0)]
        [Nullable[double]]$Ratio,

        [Parameter()]
        [string]$Label = '',

        [Parameter()]
        [switch]$UseUnicode,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$GaugeStyle,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $g = [PsterminalUiGauge]::new()
    if ($null -ne $Ratio) { $g.Ratio = [double]$Ratio } else { $g.SetPercent($Percent) }
    $g.Label = $Label
    $g.UseUnicode = [bool]$UseUnicode
    $g.Block = $Block
    if ($null -ne $GaugeStyle) { $g.GaugeStyle = $GaugeStyle }
    if ($null -ne $Style) { $g.Style = $Style }
    return $g
}

function New-PSTerminalUISparkline {
    <#
    .SYNOPSIS
        Creates a Sparkline chart widget using 9-level vertical block glyphs.
    .DESCRIPTION
        Plots numeric time-series data across one or more terminal rows.
    .PARAMETER Data
        Numeric series values.
    .PARAMETER Max
        Optional upper scale bound (defaults to max of Data).
    .PARAMETER RightToLeft
        Renders newest values from right to left.
    .PARAMETER Ascii
        Uses ASCII approximations instead of Unicode block glyphs.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Bar color and style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiSparkline
    .EXAMPLE
        New-PSTerminalUISparkline -Data @(1, 4, 2, 8, 5, 7) -Block (New-PSTerminalUIBlock -Title 'Traffic')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSparkline])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [double[]]$Data,

        [Parameter()]
        [Nullable[double]]$Max,

        [Parameter()]
        [switch]$RightToLeft,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $sp = [PsterminalUiSparkline]::new()
    $sp.Data = $Data
    $sp.Max = $Max
    $sp.RightToLeft = [bool]$RightToLeft
    $sp.UseUnicode = -not [bool]$Ascii
    $sp.Block = $Block
    if ($null -ne $Style) { $sp.Style = $Style }
    return $sp
}

function New-PSTerminalUIBarChart {
    <#
    .SYNOPSIS
        Creates a vertical or horizontal BarChart widget.
    .DESCRIPTION
        Plots labeled bars with configurable bar width, gap, value labels, and optional Block frame.
    .PARAMETER Bars
        Hashtables (@{ Label='A'; Value=10 }) or PsterminalUiBarItem objects.
    .PARAMETER Direction
        Vertical or Horizontal bar orientation.
    .PARAMETER BarWidth
        Column width per bar in Vertical mode.
    .PARAMETER BarGap
        Spacing between bars.
    .PARAMETER Max
        Optional explicit maximum scale value.
    .PARAMETER Ascii
        Uses ASCII characters instead of Unicode blocks.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER BarStyle
        Default bar fill style.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiBarChart
    .EXAMPLE
        New-PSTerminalUIBarChart -Bars @(@{ Label='Mon'; Value=12 }, @{ Label='Tue'; Value=19 })
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiBarChart])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object[]]$Bars,

        [Parameter()]
        [PsterminalUiDirection]$Direction = [PsterminalUiDirection]::Vertical,

        [Parameter()]
        [ValidateRange(1, 50)]
        [int]$BarWidth = 3,

        [Parameter()]
        [ValidateRange(0, 20)]
        [int]$BarGap = 1,

        [Parameter()]
        [Nullable[double]]$Max,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$BarStyle,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $bc = [PsterminalUiBarChart]::new()
    $bc.Direction = $Direction
    $bc.BarWidth = $BarWidth
    $bc.BarGap = $BarGap
    $bc.Max = $Max
    $bc.UseUnicode = -not [bool]$Ascii
    $bc.Block = $Block
    if ($null -ne $BarStyle) { $bc.BarStyle = $BarStyle }
    if ($null -ne $Style) { $bc.Style = $Style }

    foreach ($b in $Bars) {
        if ($b -is [PsterminalUiBarItem]) {
            $bc.Bars.Add($b)
        }
        elseif ($b -is [hashtable]) {
            $lbl = if ($b.ContainsKey('Label')) { [string]$b['Label'] } else { '' }
            $val = if ($b.ContainsKey('Value')) { [double]$b['Value'] } else { 0.0 }
            $item = [PsterminalUiBarItem]::new($lbl, $val)
            if ($b.ContainsKey('TextValue')) { $item.TextValue = [string]$b['TextValue'] }
            if ($b.ContainsKey('Style') -and $b['Style'] -is [PsterminalUiStyle]) { $item.Style = $b['Style'] }
            $bc.Bars.Add($item)
        }
    }
    return $bc
}

function New-PSTerminalUIChart {
    <#
    .SYNOPSIS
        Creates a 2D Cartesian Chart widget supporting Braille line/scatter plotting, axes, labels, and legends.
    .DESCRIPTION
        Plots one or more X/Y datasets on labeled axes using high-resolution Braille 2x4 subpixel
        canvas rendering or Dot/Block markers.
    .PARAMETER Datasets
        Hashtables (@{ Name='Series'; Points=@(@(0,1), @(1,5)); GraphType='Line'; Marker='Braille'; Style=$s }) or PsterminalUiChartDataset objects.
    .PARAMETER XBounds
        Two-element numeric array [minX, maxX].
    .PARAMETER YBounds
        Two-element numeric array [minY, maxY].
    .PARAMETER XLabels
        Axis labels along X.
    .PARAMETER YLabels
        Axis labels along Y.
    .PARAMETER HideLegend
        Hides the dataset legend.
    .PARAMETER Ascii
        Uses ASCII markers instead of Unicode Braille.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiChart
    .EXAMPLE
        New-PSTerminalUIChart -Datasets @(@{ Name='Latency'; Points=@(@(0,10), @(50,45), @(100,25)) })
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiChart])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object[]]$Datasets,

        [Parameter()]
        [double[]]$XBounds = @(0.0, 100.0),

        [Parameter()]
        [double[]]$YBounds = @(0.0, 100.0),

        [Parameter()]
        [string[]]$XLabels = @(),

        [Parameter()]
        [string[]]$YLabels = @(),

        [Parameter()]
        [switch]$HideLegend,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $ch = [PsterminalUiChart]::new()
    $ch.XBounds = $XBounds
    $ch.YBounds = $YBounds
    $ch.XLabels = $XLabels
    $ch.YLabels = $YLabels
    $ch.ShowLegend = -not [bool]$HideLegend
    $ch.UseUnicode = -not [bool]$Ascii
    $ch.Block = $Block
    if ($null -ne $Style) { $ch.Style = $Style }

    foreach ($d in $Datasets) {
        if ($d -is [PsterminalUiChartDataset]) {
            $ch.Datasets.Add($d)
        }
        elseif ($d -is [hashtable]) {
            $nm = if ($d.ContainsKey('Name')) { [string]$d['Name'] } else { '' }
            if ($d.ContainsKey('Points') -and $null -ne $d['Points']) { $pts = $d['Points'] }
            else { $pts = [double[][]]::new(0) }
            $ds = [PsterminalUiChartDataset]::new($nm, $pts)
            if ($d.ContainsKey('GraphType')) { $ds.GraphType = [PsterminalUiChartGraphType]$d['GraphType'] }
            if ($d.ContainsKey('Marker')) { $ds.Marker = [PsterminalUiChartMarker]$d['Marker'] }
            if ($d.ContainsKey('Style') -and $d['Style'] -is [PsterminalUiStyle]) { $ds.Style = $d['Style'] }
            $ch.Datasets.Add($ds)
        }
    }
    return $ch
}

function New-PSTerminalUISpinner {
    <#
    .SYNOPSIS
        Creates an animated Spinner widget.
    .DESCRIPTION
        Displays an animated activity indicator frame with optional label text. Call .Advance() on ticks.
    .PARAMETER Label
        Optional text rendered beside the spinner.
    .PARAMETER SpinnerStyle
        Animation frame style (Dots, Line, Arc, Box, Arrow, Bounce, Ascii).
    .PARAMETER FrameIndex
        Current animation frame index.
    .PARAMETER Ascii
        Uses ASCII spinner frames.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiSpinner
    .EXAMPLE
        New-PSTerminalUISpinner -Label 'Loading...' -SpinnerStyle Dots
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSpinner])]
    param(
        [Parameter(Position = 0)]
        [string]$Label = '',

        [Parameter()]
        [PsterminalUiSpinnerStyle]$SpinnerStyle = [PsterminalUiSpinnerStyle]::Dots,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$FrameIndex = 0,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $sp = [PsterminalUiSpinner]::new()
    $sp.Label = $Label
    $sp.SpinnerStyle = $SpinnerStyle
    $sp.FrameIndex = $FrameIndex
    $sp.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $sp.Style = $Style }
    return $sp
}

function New-PSTerminalUIStatus {
    <#
    .SYNOPSIS
        Creates a full-width Status bar widget with left, center, and right sections.
    .DESCRIPTION
        Renders a 1-row status bar styled by semantic level (Neutral, Info, Success, Warning, Error).
    .PARAMETER LeftText
        Left-aligned status text.
    .PARAMETER CenterText
        Centered status text.
    .PARAMETER RightText
        Right-aligned status text.
    .PARAMETER Level
        Semantic level determining default status colors.
    .PARAMETER Style
        Optional custom style overrides.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiStatus
    .EXAMPLE
        New-PSTerminalUIStatus -LeftText 'READY' -RightText 'Ctrl+C: Quit' -Level Info
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiStatus])]
    param(
        [Parameter(Position = 0)]
        [string]$LeftText = '',

        [Parameter()]
        [string]$CenterText = '',

        [Parameter()]
        [string]$RightText = '',

        [Parameter()]
        [PsterminalUiStatusLevel]$Level = [PsterminalUiStatusLevel]::Neutral,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $st = [PsterminalUiStatus]::new()
    $st.LeftText = $LeftText
    $st.CenterText = $CenterText
    $st.RightText = $RightText
    $st.Level = $Level
    if ($null -ne $Style) { $st.Style = $Style }
    return $st
}

function New-PSTerminalUIBadge {
    <#
    .SYNOPSIS
        Creates a compact Badge pill indicator widget.
    .DESCRIPTION
        Renders a padded tag/pill label with accent background styling.
    .PARAMETER Text
        Badge text.
    .PARAMETER Style
        Badge style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiBadge
    .EXAMPLE
        New-PSTerminalUIBadge -Text 'v0.1.0'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiBadge])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Text,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $b = [PsterminalUiBadge]::new($Text)
    if ($null -ne $Style) { $b.Style = $Style }
    return $b
}

function New-PSTerminalUIBreadcrumb {
    <#
    .SYNOPSIS
        Creates a Breadcrumb navigation trail widget.
    .DESCRIPTION
        Displays hierarchical path segments separated by a delimiter with highlighted active segment.
    .PARAMETER Segments
        Path segments in order.
    .PARAMETER Separator
        Separator string between segments (defaults to ' / ').
    .PARAMETER Style
        Style for parent segments.
    .PARAMETER ActiveStyle
        Style for the final active segment.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiBreadcrumb
    .EXAMPLE
        New-PSTerminalUIBreadcrumb -Segments @('Home', 'Clusters', 'Node-01')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiBreadcrumb])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Segments,

        [Parameter()]
        [string]$Separator = ' / ',

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [PsterminalUiStyle]$ActiveStyle
    )

    $bc = [PsterminalUiBreadcrumb]::new($Segments)
    $bc.Separator = $Separator
    if ($null -ne $Style) { $bc.Style = $Style }
    if ($null -ne $ActiveStyle) { $bc.ActiveStyle = $ActiveStyle }
    return $bc
}
