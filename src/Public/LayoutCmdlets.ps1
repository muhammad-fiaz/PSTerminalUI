# Public geometry and layout cmdlets

function New-PSTUIRect {
    <#
    .SYNOPSIS
        Creates a PstuiRect rectangle in terminal cell coordinates.
    .DESCRIPTION
        Constructs a rectangle defined by top-left (X, Y) coordinates and (Width, Height) dimensions.
    .PARAMETER X
        Left column coordinate (0-based).
    .PARAMETER Y
        Top row coordinate (0-based).
    .PARAMETER Width
        Rectangle width in terminal columns.
    .PARAMETER Height
        Rectangle height in terminal rows.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiRect
    .EXAMPLE
        New-PSTUIRect -X 0 -Y 0 -Width 80 -Height 24
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiRect])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 65535)]
        [int]$X = 0,

        [Parameter(Position = 1)]
        [ValidateRange(0, 65535)]
        [int]$Y = 0,

        [Parameter(Position = 2)]
        [ValidateRange(0, 65535)]
        [int]$Width = 0,

        [Parameter(Position = 3)]
        [ValidateRange(0, 65535)]
        [int]$Height = 0
    )

    return [PstuiRect]::new($X, $Y, $Width, $Height)
}

function New-PSTUIPadding {
    <#
    .SYNOPSIS
        Creates a PstuiPadding object for inner widget spacing.
    .DESCRIPTION
        Defines left, right, top, and bottom padding in terminal cells.
    .PARAMETER Uniform
        Sets equal padding on all four sides.
    .PARAMETER Horizontal
        Sets left and right padding.
    .PARAMETER Vertical
        Sets top and bottom padding.
    .PARAMETER Left
        Sets left padding.
    .PARAMETER Right
        Sets right padding.
    .PARAMETER Top
        Sets top padding.
    .PARAMETER Bottom
        Sets bottom padding.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiPadding
    .EXAMPLE
        New-PSTUIPadding -Horizontal 2 -Vertical 1
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Sides')]
    [OutputType([PstuiPadding])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Uniform')]
        [ValidateRange(0, 1000)]
        [int]$Uniform,

        [Parameter(ParameterSetName = 'Symmetric')]
        [ValidateRange(0, 1000)]
        [int]$Horizontal = 0,

        [Parameter(ParameterSetName = 'Symmetric')]
        [ValidateRange(0, 1000)]
        [int]$Vertical = 0,

        [Parameter(ParameterSetName = 'Sides')]
        [ValidateRange(0, 1000)]
        [int]$Left = 0,

        [Parameter(ParameterSetName = 'Sides')]
        [ValidateRange(0, 1000)]
        [int]$Right = 0,

        [Parameter(ParameterSetName = 'Sides')]
        [ValidateRange(0, 1000)]
        [int]$Top = 0,

        [Parameter(ParameterSetName = 'Sides')]
        [ValidateRange(0, 1000)]
        [int]$Bottom = 0
    )

    switch ($PSCmdlet.ParameterSetName) {
        'Uniform' { return [PstuiPadding]::Uniform($Uniform) }
        'Symmetric' { return [PstuiPadding]::Symmetric($Horizontal, $Vertical) }
        default { return [PstuiPadding]::new($Left, $Right, $Top, $Bottom) }
    }
    return [PstuiPadding]::new()
}

function New-PSTUIMargin {
    <#
    .SYNOPSIS
        Creates a PstuiMargin object for outer layout spacing.
    .DESCRIPTION
        Defines horizontal and vertical margins around a layout area.
    .PARAMETER Uniform
        Sets both horizontal and vertical margin to the same cell count.
    .PARAMETER Horizontal
        Horizontal margin on left and right edges.
    .PARAMETER Vertical
        Vertical margin on top and bottom edges.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiMargin
    .EXAMPLE
        New-PSTUIMargin -Horizontal 2 -Vertical 1
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Axes')]
    [OutputType([PstuiMargin])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Uniform')]
        [ValidateRange(0, 1000)]
        [int]$Uniform,

        [Parameter(Position = 0, ParameterSetName = 'Axes')]
        [ValidateRange(0, 1000)]
        [int]$Horizontal = 0,

        [Parameter(Position = 1, ParameterSetName = 'Axes')]
        [ValidateRange(0, 1000)]
        [int]$Vertical = 0
    )

    if ($PSCmdlet.ParameterSetName -eq 'Uniform') {
        return [PstuiMargin]::Uniform($Uniform)
    }
    return [PstuiMargin]::new($Horizontal, $Vertical)
}

function New-PSTUIConstraint {
    <#
    .SYNOPSIS
        Creates a PstuiConstraint for dividing layout space.
    .DESCRIPTION
        Supports Fixed Length, Percentage, Ratio (Numerator/Denominator), Min, Max, and proportional Fill constraints.
    .PARAMETER Length
        Exact size in terminal cells.
    .PARAMETER Percentage
        Percentage (0-100+) of available space.
    .PARAMETER Min
        Minimum guaranteed size in cells.
    .PARAMETER Max
        Maximum size in cells.
    .PARAMETER Fill
        Proportional fill weight for remaining space.
    .PARAMETER Numerator
        Ratio numerator.
    .PARAMETER Denominator
        Ratio denominator (defaults to 1).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiConstraint
    .EXAMPLE
        New-PSTUIConstraint -Fill 1
    .EXAMPLE
        New-PSTUIConstraint -Numerator 1 -Denominator 3
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Fill')]
    [OutputType([PstuiConstraint])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Length')]
        [ValidateRange(0, 65535)]
        [int]$Length,

        [Parameter(Mandatory, ParameterSetName = 'Percentage')]
        [ValidateRange(0, 1000)]
        [int]$Percentage,

        [Parameter(Mandatory, ParameterSetName = 'Min')]
        [ValidateRange(0, 65535)]
        [int]$Min,

        [Parameter(Mandatory, ParameterSetName = 'Max')]
        [ValidateRange(0, 65535)]
        [int]$Max,

        [Parameter(ParameterSetName = 'Fill')]
        [ValidateRange(0, 65535)]
        [int]$Fill = 1,

        [Parameter(Mandatory, ParameterSetName = 'Ratio')]
        [ValidateRange(0, 65535)]
        [int]$Numerator,

        [Parameter(Mandatory, ParameterSetName = 'Ratio')]
        [ValidateRange(1, 65535)]
        [int]$Denominator
    )

    switch ($PSCmdlet.ParameterSetName) {
        'Length' { return [PstuiConstraint]::Length($Length) }
        'Percentage' { return [PstuiConstraint]::Percentage($Percentage) }
        'Min' { return [PstuiConstraint]::Min($Min) }
        'Max' { return [PstuiConstraint]::Max($Max) }
        'Ratio' { return [PstuiConstraint]::Ratio($Numerator, $Denominator) }
        default { return [PstuiConstraint]::Fill($Fill) }
    }
    return [PstuiConstraint]::Fill(1)
}

function New-PSTUILayout {
    <#
    .SYNOPSIS
        Creates a configured PstuiLayout solver.
    .DESCRIPTION
        Constructs a horizontal or vertical constraint-based layout with flex distribution,
        spacing/overlap, and margins.
    .PARAMETER Direction
        Layout axis: Vertical or Horizontal.
    .PARAMETER Constraints
        Array of PstuiConstraint objects.
    .PARAMETER Flex
        Space distribution mode when excess space remains.
    .PARAMETER Spacing
        Signed gap (positive) or overlap (negative) between segments.
    .PARAMETER Margin
        Outer margin around the split area.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiLayout
    .EXAMPLE
        New-PSTUILayout -Direction Horizontal -Constraints @(New-PSTUIConstraint -Length 20; New-PSTUIConstraint -Fill 1) -Spacing 1
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiLayout])]
    param(
        [Parameter()]
        [PstuiDirection]$Direction = [PstuiDirection]::Vertical,

        [Parameter(Mandatory)]
        [ValidateNotNull()]
        [PstuiConstraint[]]$Constraints,

        [Parameter()]
        [PstuiFlex]$Flex = [PstuiFlex]::Start,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PstuiMargin]$Margin
    )

    $layout = [PstuiLayout]::new($Direction, $Constraints).WithFlex($Flex).WithSpacing($Spacing)
    if ($null -ne $Margin) {
        $layout = $layout.WithMargin($Margin.Horizontal, $Margin.Vertical)
    }
    return $layout
}

function Split-PSTUILayout {
    <#
    .SYNOPSIS
        Splits a PstuiRect area using a PstuiLayout or inline constraint parameters.
    .DESCRIPTION
        Computes sub-rectangles for the target area according to direction, constraints, flex, spacing, and margin.
    .PARAMETER Area
        Source PstuiRect to subdivide.
    .PARAMETER Layout
        Pre-built PstuiLayout object.
    .PARAMETER Direction
        Layout direction when specifying inline constraints.
    .PARAMETER Constraints
        Constraints array when splitting inline.
    .PARAMETER Flex
        Flex justification mode.
    .PARAMETER Spacing
        Gap or overlap between segments.
    .PARAMETER Margin
        Outer margin around the area.
    .PARAMETER IncludeSpacers
        When specified, returns a PstuiLayoutSolution containing both Areas and Spacers.
    .INPUTS
        Object (Area)
    .OUTPUTS
        PstuiRect[] or PstuiLayoutSolution
    .EXAMPLE
        $top, $main = Split-PSTUILayout -Area $frame.Area -Direction Vertical -Constraints @(
            New-PSTUIConstraint -Length 3
            New-PSTUIConstraint -Fill 1
        )
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Inline')]
    [OutputType([PstuiRect[]])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNull()]
        [PstuiRect]$Area,

        [Parameter(Mandatory, ParameterSetName = 'LayoutObject')]
        [ValidateNotNull()]
        [PstuiLayout]$Layout,

        [Parameter(ParameterSetName = 'Inline')]
        [PstuiDirection]$Direction = [PstuiDirection]::Vertical,

        [Parameter(Mandatory, ParameterSetName = 'Inline')]
        [ValidateNotNull()]
        [PstuiConstraint[]]$Constraints,

        [Parameter(ParameterSetName = 'Inline')]
        [PstuiFlex]$Flex = [PstuiFlex]::Start,

        [Parameter(ParameterSetName = 'Inline')]
        [int]$Spacing = 0,

        [Parameter(ParameterSetName = 'Inline')]
        [PstuiMargin]$Margin,

        [Parameter()]
        [switch]$IncludeSpacers
    )

    process {
        $resolvedLayout = if ($PSCmdlet.ParameterSetName -eq 'LayoutObject') {
            $Layout
        }
        else {
            $l = [PstuiLayout]::new($Direction, $Constraints).WithFlex($Flex).WithSpacing($Spacing)
            if ($null -ne $Margin) { $l = $l.WithMargin($Margin.Horizontal, $Margin.Vertical) }
            $l
        }

        if ($IncludeSpacers) {
            return $resolvedLayout.SplitWithSpacers($Area)
        }
        return $resolvedLayout.Split($Area)
    }
}
