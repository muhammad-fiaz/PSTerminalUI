# Public cmdlets for Layout Widgets: Container, Panel, Row, Column, Grid, Flex, Stack

function New-PSTerminalUIContainer {
    <#
    .SYNOPSIS
        Creates a PsterminalUiContainer wrapper supporting margin, padding, alignment, max dimensions, and an optional Block.
    .DESCRIPTION
        Wraps a single child widget with layout constraints, spacing, and alignment rules.
    .PARAMETER Child
        Child widget or renderable text object.
    .PARAMETER Block
        Optional framing PsterminalUiBlock.
    .PARAMETER Margin
        Outer margin around the container.
    .PARAMETER Padding
        Inner padding inside the container.
    .PARAMETER MaxWidth
        Maximum width constraint (0 for unconstrained).
    .PARAMETER MaxHeight
        Maximum height constraint (0 for unconstrained).
    .PARAMETER HorizontalAlignment
        Horizontal alignment when constrained by MaxWidth.
    .PARAMETER VerticalAlignment
        Vertical alignment when constrained by MaxHeight.
    .PARAMETER Style
        Base container style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiContainer
    .EXAMPLE
        New-PSTerminalUIContainer -Child $para -Padding (New-PSTerminalUIPadding -Uniform 1)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiContainer])]
    param(
        [Parameter(Position = 0)]
        [object]$Child,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiMargin]$Margin,

        [Parameter()]
        [PsterminalUiPadding]$Padding,

        [Parameter()]
        [ValidateRange(0, 65535)]
        [int]$MaxWidth = 0,

        [Parameter()]
        [ValidateRange(0, 65535)]
        [int]$MaxHeight = 0,

        [Parameter()]
        [PsterminalUiAlignment]$HorizontalAlignment = [PsterminalUiAlignment]::Left,

        [Parameter()]
        [PsterminalUiVerticalAlignment]$VerticalAlignment = [PsterminalUiVerticalAlignment]::Top,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $c = [PsterminalUiContainer]::new()
    $c.Child = $Child
    $c.Block = $Block
    if ($null -ne $Margin) { $c.Margin = $Margin }
    if ($null -ne $Padding) { $c.Padding = $Padding }
    $c.MaxWidth = $MaxWidth
    $c.MaxHeight = $MaxHeight
    $c.HorizontalAlignment = $HorizontalAlignment
    $c.VerticalAlignment = $VerticalAlignment
    if ($null -ne $Style) { $c.Style = $Style }
    return $c
}

function New-PSTerminalUIPanel {
    <#
    .SYNOPSIS
        Creates a titled bordered Panel wrapping a child widget.
    .DESCRIPTION
        Convenience container preconfigured with a rounded bordered Block and optional padding.
    .PARAMETER Title
        Panel title displayed in the top border.
    .PARAMETER Child
        Child widget rendered inside the panel.
    .PARAMETER BorderType
        Border style preset (defaults to Rounded).
    .PARAMETER Padding
        Inner padding inside the panel borders.
    .PARAMETER Style
        Base panel style.
    .PARAMETER BorderStyle
        Border style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiPanel
    .EXAMPLE
        New-PSTerminalUIPanel -Title 'Metrics' -Child $chart
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiPanel])]
    param(
        [Parameter(Position = 0)]
        [string]$Title = '',

        [Parameter(Position = 1)]
        [object]$Child,

        [Parameter()]
        [PsterminalUiBorderType]$BorderType = [PsterminalUiBorderType]::Rounded,

        [Parameter()]
        [PsterminalUiPadding]$Padding,

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [PsterminalUiStyle]$BorderStyle
    )

    $p = [PsterminalUiPanel]::new($Title, $Child)
    $p.Block.BorderType = $BorderType
    if ($null -ne $Padding) { $p.Padding = $Padding }
    if ($null -ne $Style) { $p.Style = $Style }
    if ($null -ne $BorderStyle) { $p.Block.BorderStyle = $BorderStyle }
    return $p
}

function New-PSTerminalUIRow {
    <#
    .SYNOPSIS
        Creates a horizontal Row layout container.
    .DESCRIPTION
        Arranges child widgets horizontally according to constraints, gap spacing, and flex distribution.
    .PARAMETER Children
        Array of child widgets.
    .PARAMETER Constraints
        Optional constraints matching Children (defaults to equal Fill(1)).
    .PARAMETER Spacing
        Gap between child segments.
    .PARAMETER Flex
        Flex justification mode.
    .PARAMETER Margin
        Outer margin.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiRow
    .EXAMPLE
        New-PSTerminalUIRow -Children @($left, $right) -Spacing 1
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiRow])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PsterminalUiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PsterminalUiFlex]$Flex = [PsterminalUiFlex]::Start,

        [Parameter()]
        [PsterminalUiMargin]$Margin,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $row = [PsterminalUiRow]::new()
    $row.Spacing = $Spacing
    $row.Flex = $Flex
    if ($null -ne $Margin) { $row.Margin = $Margin }
    $row.Block = $Block
    if ($null -ne $Style) { $row.Style = $Style }

    for ($i = 0; $i -lt $Children.Length; $i++) {
        $con = if ($null -ne $Constraints -and $i -lt $Constraints.Length) { $Constraints[$i] } else { $null }
        $row.AddChild($Children[$i], $con)
    }
    return $row
}

function New-PSTerminalUIColumn {
    <#
    .SYNOPSIS
        Creates a vertical Column layout container.
    .DESCRIPTION
        Arranges child widgets vertically according to constraints, gap spacing, and flex distribution.
    .PARAMETER Children
        Array of child widgets.
    .PARAMETER Constraints
        Optional constraints matching Children.
    .PARAMETER Spacing
        Gap between child segments.
    .PARAMETER Flex
        Flex justification mode.
    .PARAMETER Margin
        Outer margin.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiColumn
    .EXAMPLE
        New-PSTerminalUIColumn -Children @($header, $body, $footer)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiColumn])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PsterminalUiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PsterminalUiFlex]$Flex = [PsterminalUiFlex]::Start,

        [Parameter()]
        [PsterminalUiMargin]$Margin,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $col = [PsterminalUiColumn]::new()
    $col.Spacing = $Spacing
    $col.Flex = $Flex
    if ($null -ne $Margin) { $col.Margin = $Margin }
    $col.Block = $Block
    if ($null -ne $Style) { $col.Style = $Style }

    for ($i = 0; $i -lt $Children.Length; $i++) {
        $con = if ($null -ne $Constraints -and $i -lt $Constraints.Length) { $Constraints[$i] } else { $null }
        $col.AddChild($Children[$i], $con)
    }
    return $col
}

function New-PSTerminalUIFlex {
    <#
    .SYNOPSIS
        Creates a flexible directional layout container.
    .DESCRIPTION
        Arranges child widgets horizontally or vertically using constraint-based flex positioning.
    .PARAMETER Direction
        Layout direction (Horizontal or Vertical).
    .PARAMETER Children
        Child widgets.
    .PARAMETER Constraints
        Optional child constraints.
    .PARAMETER Spacing
        Gap between items.
    .PARAMETER Flex
        Flex justification mode (Start, Center, End, SpaceBetween, SpaceAround, SpaceEvenly, Legacy).
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiFlexContainer
    .EXAMPLE
        New-PSTerminalUIFlex -Direction Horizontal -Flex SpaceBetween -Children @($btnOk, $btnCancel)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiFlexContainer])]
    param(
        [Parameter()]
        [PsterminalUiDirection]$Direction = [PsterminalUiDirection]::Horizontal,

        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PsterminalUiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PsterminalUiFlex]$Flex = [PsterminalUiFlex]::SpaceBetween,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $fc = [PsterminalUiFlexContainer]::new($Direction)
    $fc.Spacing = $Spacing
    $fc.Flex = $Flex
    if ($null -ne $Style) { $fc.Style = $Style }

    for ($i = 0; $i -lt $Children.Length; $i++) {
        $con = if ($null -ne $Constraints -and $i -lt $Constraints.Length) { $Constraints[$i] } else { $null }
        $fc.AddChild($Children[$i], $con)
    }
    return $fc
}

function New-PSTerminalUIGrid {
    <#
    .SYNOPSIS
        Creates a 2D PsterminalUiGrid layout widget.
    .DESCRIPTION
        Divides space into rows and columns via constraints and places grid items by row/column coordinates and spans.
    .PARAMETER Rows
        Row constraints.
    .PARAMETER Columns
        Column constraints.
    .PARAMETER RowGap
        Vertical gap between rows.
    .PARAMETER ColumnGap
        Horizontal gap between columns.
    .PARAMETER Items
        Optional hashtables or PsterminalUiGridItem objects with Widget, Row, Column, RowSpan, ColumnSpan.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiGrid
    .EXAMPLE
        New-PSTerminalUIGrid -Rows @(New-PSTerminalUIConstraint -Fill 1; New-PSTerminalUIConstraint -Fill 1) -Columns @(New-PSTerminalUIConstraint -Fill 1; New-PSTerminalUIConstraint -Fill 1)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiGrid])]
    param(
        [Parameter()]
        [PsterminalUiConstraint[]]$Rows = @([PsterminalUiConstraint]::Fill(1)),

        [Parameter()]
        [PsterminalUiConstraint[]]$Columns = @([PsterminalUiConstraint]::Fill(1)),

        [Parameter()]
        [ValidateRange(0, 100)]
        [int]$RowGap = 0,

        [Parameter()]
        [ValidateRange(0, 100)]
        [int]$ColumnGap = 0,

        [Parameter()]
        [object[]]$Items = @(),

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $g = [PsterminalUiGrid]::new()
    $g.Rows = $Rows
    $g.Columns = $Columns
    $g.RowGap = $RowGap
    $g.ColumnGap = $ColumnGap
    $g.Block = $Block
    if ($null -ne $Style) { $g.Style = $Style }

    foreach ($it in $Items) {
        if ($it -is [PsterminalUiGridItem]) {
            $g.Items.Add($it)
        }
        elseif ($it -is [hashtable]) {
            $wObj = if ($it.ContainsKey('Widget')) { $it['Widget'] } else { $null }
            $rIdx = if ($it.ContainsKey('Row')) { [int]$it['Row'] } else { 0 }
            $cIdx = if ($it.ContainsKey('Column')) { [int]$it['Column'] } else { 0 }
            $rSpan = if ($it.ContainsKey('RowSpan')) { [int]$it['RowSpan'] } else { 1 }
            $cSpan = if ($it.ContainsKey('ColumnSpan')) { [int]$it['ColumnSpan'] } else { 1 }
            $g.AddItem($wObj, $rIdx, $cIdx, $rSpan, $cSpan)
        }
    }
    return $g
}

function New-PSTerminalUIStack {
    <#
    .SYNOPSIS
        Creates a Z-layered Stack widget rendering children back-to-front over the same area.
    .DESCRIPTION
        Composes overlapping layers such as a main dashboard view with a modal or toast overlay on top.
    .PARAMETER Children
        Array of child widgets ordered bottom-to-top.
    .PARAMETER Padding
        Optional inner padding.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiStack
    .EXAMPLE
        New-PSTerminalUIStack -Children @($mainLayout, $dialogOverlay)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiStack])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PsterminalUiPadding]$Padding
    )

    $s = [PsterminalUiStack]::new()
    if ($null -ne $Padding) { $s.Padding = $Padding }
    foreach ($c in $Children) {
        if ($null -ne $c) { $s.Children.Add($c) }
    }
    return $s
}

