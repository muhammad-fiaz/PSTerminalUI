# Public cmdlets for Layout Widgets: Container, Panel, Row, Column, Grid, Flex, Stack

function New-PSTUIContainer {
    <#
    .SYNOPSIS
        Creates a PstuiContainer wrapper supporting margin, padding, alignment, max dimensions, and an optional Block.
    .DESCRIPTION
        Wraps a single child widget with layout constraints, spacing, and alignment rules.
    .PARAMETER Child
        Child widget or renderable text object.
    .PARAMETER Block
        Optional framing PstuiBlock.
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
        PstuiContainer
    .EXAMPLE
        New-PSTUIContainer -Child $para -Padding (New-PSTUIPadding -Uniform 1)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiContainer])]
    param(
        [Parameter(Position = 0)]
        [object]$Child,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiMargin]$Margin,

        [Parameter()]
        [PstuiPadding]$Padding,

        [Parameter()]
        [ValidateRange(0, 65535)]
        [int]$MaxWidth = 0,

        [Parameter()]
        [ValidateRange(0, 65535)]
        [int]$MaxHeight = 0,

        [Parameter()]
        [PstuiAlignment]$HorizontalAlignment = [PstuiAlignment]::Left,

        [Parameter()]
        [PstuiVerticalAlignment]$VerticalAlignment = [PstuiVerticalAlignment]::Top,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $c = [PstuiContainer]::new()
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

function New-PSTUIPanel {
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
        PstuiPanel
    .EXAMPLE
        New-PSTUIPanel -Title 'Metrics' -Child $chart
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiPanel])]
    param(
        [Parameter(Position = 0)]
        [string]$Title = '',

        [Parameter(Position = 1)]
        [object]$Child,

        [Parameter()]
        [PstuiBorderType]$BorderType = [PstuiBorderType]::Rounded,

        [Parameter()]
        [PstuiPadding]$Padding,

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [PstuiStyle]$BorderStyle
    )

    $p = [PstuiPanel]::new($Title, $Child)
    $p.Block.BorderType = $BorderType
    if ($null -ne $Padding) { $p.Padding = $Padding }
    if ($null -ne $Style) { $p.Style = $Style }
    if ($null -ne $BorderStyle) { $p.Block.BorderStyle = $BorderStyle }
    return $p
}

function New-PSTUIRow {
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
        PstuiRow
    .EXAMPLE
        New-PSTUIRow -Children @($left, $right) -Spacing 1
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiRow])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PstuiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PstuiFlex]$Flex = [PstuiFlex]::Start,

        [Parameter()]
        [PstuiMargin]$Margin,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $row = [PstuiRow]::new()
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

function New-PSTUIColumn {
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
        PstuiColumn
    .EXAMPLE
        New-PSTUIColumn -Children @($header, $body, $footer)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiColumn])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PstuiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PstuiFlex]$Flex = [PstuiFlex]::Start,

        [Parameter()]
        [PstuiMargin]$Margin,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $col = [PstuiColumn]::new()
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

function New-PSTUIFlex {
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
        PstuiFlexContainer
    .EXAMPLE
        New-PSTUIFlex -Direction Horizontal -Flex SpaceBetween -Children @($btnOk, $btnCancel)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiFlexContainer])]
    param(
        [Parameter()]
        [PstuiDirection]$Direction = [PstuiDirection]::Horizontal,

        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PstuiConstraint[]]$Constraints,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PstuiFlex]$Flex = [PstuiFlex]::SpaceBetween,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $fc = [PstuiFlexContainer]::new($Direction)
    $fc.Spacing = $Spacing
    $fc.Flex = $Flex
    if ($null -ne $Style) { $fc.Style = $Style }

    for ($i = 0; $i -lt $Children.Length; $i++) {
        $con = if ($null -ne $Constraints -and $i -lt $Constraints.Length) { $Constraints[$i] } else { $null }
        $fc.AddChild($Children[$i], $con)
    }
    return $fc
}

function New-PSTUIGrid {
    <#
    .SYNOPSIS
        Creates a 2D PstuiGrid layout widget.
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
        Optional hashtables or PstuiGridItem objects with Widget, Row, Column, RowSpan, ColumnSpan.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiGrid
    .EXAMPLE
        New-PSTUIGrid -Rows @(New-PSTUIConstraint -Fill 1; New-PSTUIConstraint -Fill 1) -Columns @(New-PSTUIConstraint -Fill 1; New-PSTUIConstraint -Fill 1)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiGrid])]
    param(
        [Parameter()]
        [PstuiConstraint[]]$Rows = @([PstuiConstraint]::Fill(1)),

        [Parameter()]
        [PstuiConstraint[]]$Columns = @([PstuiConstraint]::Fill(1)),

        [Parameter()]
        [ValidateRange(0, 100)]
        [int]$RowGap = 0,

        [Parameter()]
        [ValidateRange(0, 100)]
        [int]$ColumnGap = 0,

        [Parameter()]
        [object[]]$Items = @(),

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $g = [PstuiGrid]::new()
    $g.Rows = $Rows
    $g.Columns = $Columns
    $g.RowGap = $RowGap
    $g.ColumnGap = $ColumnGap
    $g.Block = $Block
    if ($null -ne $Style) { $g.Style = $Style }

    foreach ($it in $Items) {
        if ($it -is [PstuiGridItem]) {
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

function New-PSTUIStack {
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
        PstuiStack
    .EXAMPLE
        New-PSTUIStack -Children @($mainLayout, $dialogOverlay)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiStack])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Children = @(),

        [Parameter()]
        [PstuiPadding]$Padding
    )

    $s = [PstuiStack]::new()
    if ($null -ne $Padding) { $s.Padding = $Padding }
    foreach ($c in $Children) {
        if ($null -ne $c) { $s.Children.Add($c) }
    }
    return $s
}

