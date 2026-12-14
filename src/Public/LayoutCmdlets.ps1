# Public geometry and layout cmdlets

function New-PSTerminalUIRect {
    <#
    .SYNOPSIS
        Creates a PsterminalUiRect rectangle in terminal cell coordinates.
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
        PsterminalUiRect
    .EXAMPLE
        New-PSTerminalUIRect -X 0 -Y 0 -Width 80 -Height 24
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiRect])]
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

    return [PsterminalUiRect]::new($X, $Y, $Width, $Height)
}

function New-PSTerminalUIPadding {
    <#
    .SYNOPSIS
        Creates a PsterminalUiPadding object for inner widget spacing.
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
        PsterminalUiPadding
    .EXAMPLE
        New-PSTerminalUIPadding -Horizontal 2 -Vertical 1
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Sides')]
    [OutputType([PsterminalUiPadding])]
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
        'Uniform' { return [PsterminalUiPadding]::Uniform($Uniform) }
        'Symmetric' { return [PsterminalUiPadding]::Symmetric($Horizontal, $Vertical) }
        default { return [PsterminalUiPadding]::new($Left, $Right, $Top, $Bottom) }
    }
    return [PsterminalUiPadding]::new()
}

function New-PSTerminalUIMargin {
    <#
    .SYNOPSIS
        Creates a PsterminalUiMargin object for outer layout spacing.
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
        PsterminalUiMargin
    .EXAMPLE
        New-PSTerminalUIMargin -Horizontal 2 -Vertical 1
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Axes')]
    [OutputType([PsterminalUiMargin])]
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
        return [PsterminalUiMargin]::Uniform($Uniform)
    }
    return [PsterminalUiMargin]::new($Horizontal, $Vertical)
}

function New-PSTerminalUIConstraint {
    <#
    .SYNOPSIS
        Creates a PsterminalUiConstraint for dividing layout space.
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
        PsterminalUiConstraint
    .EXAMPLE
        New-PSTerminalUIConstraint -Fill 1
    .EXAMPLE
        New-PSTerminalUIConstraint -Numerator 1 -Denominator 3
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Fill')]
    [OutputType([PsterminalUiConstraint])]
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
        'Length' { return [PsterminalUiConstraint]::Length($Length) }
        'Percentage' { return [PsterminalUiConstraint]::Percentage($Percentage) }
        'Min' { return [PsterminalUiConstraint]::Min($Min) }
        'Max' { return [PsterminalUiConstraint]::Max($Max) }
        'Ratio' { return [PsterminalUiConstraint]::Ratio($Numerator, $Denominator) }
        default { return [PsterminalUiConstraint]::Fill($Fill) }
    }
    return [PsterminalUiConstraint]::Fill(1)
}

function New-PSTerminalUILayout {
    <#
    .SYNOPSIS
        Creates a configured PsterminalUiLayout solver.
    .DESCRIPTION
        Constructs a horizontal or vertical constraint-based layout with flex distribution,
        spacing/overlap, and margins.
    .PARAMETER Direction
        Layout axis: Vertical or Horizontal.
    .PARAMETER Constraints
        Array of PsterminalUiConstraint objects.
    .PARAMETER Flex
        Space distribution mode when excess space remains.
    .PARAMETER Spacing
        Signed gap (positive) or overlap (negative) between segments.
    .PARAMETER Margin
        Outer margin around the split area.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiLayout
    .EXAMPLE
        New-PSTerminalUILayout -Direction Horizontal -Constraints @(New-PSTerminalUIConstraint -Length 20; New-PSTerminalUIConstraint -Fill 1) -Spacing 1
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiLayout])]
    param(
        [Parameter()]
        [PsterminalUiDirection]$Direction = [PsterminalUiDirection]::Vertical,

        [Parameter(Mandatory)]
        [ValidateNotNull()]
        [PsterminalUiConstraint[]]$Constraints,

        [Parameter()]
        [PsterminalUiFlex]$Flex = [PsterminalUiFlex]::Start,

        [Parameter()]
        [int]$Spacing = 0,

        [Parameter()]
        [PsterminalUiMargin]$Margin
    )

    $layout = [PsterminalUiLayout]::new($Direction, $Constraints).WithFlex($Flex).WithSpacing($Spacing)
    if ($null -ne $Margin) {
        $layout = $layout.WithMargin($Margin.Horizontal, $Margin.Vertical)
    }
    return $layout
}

function Split-PSTerminalUILayout {
    <#
    .SYNOPSIS
        Splits a PsterminalUiRect area using a PsterminalUiLayout or inline constraint parameters.
    .DESCRIPTION
        Computes sub-rectangles for the target area according to direction, constraints, flex, spacing, and margin.
    .PARAMETER Area
        Source PsterminalUiRect to subdivide.
    .PARAMETER Layout
        Pre-built PsterminalUiLayout object.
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
        When specified, returns a PsterminalUiLayoutSolution containing both Areas and Spacers.
    .INPUTS
        Object (Area)
    .OUTPUTS
        PsterminalUiRect[] or PsterminalUiLayoutSolution
    .EXAMPLE
        $top, $main = Split-PSTerminalUILayout -Area $frame.Area -Direction Vertical -Constraints @(
            New-PSTerminalUIConstraint -Length 3
            New-PSTerminalUIConstraint -Fill 1
        )
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/layout
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Inline')]
    [OutputType([PsterminalUiRect[]])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNull()]
        [PsterminalUiRect]$Area,

        [Parameter(Mandatory, ParameterSetName = 'LayoutObject')]
        [ValidateNotNull()]
        [PsterminalUiLayout]$Layout,

        [Parameter(ParameterSetName = 'Inline')]
        [PsterminalUiDirection]$Direction = [PsterminalUiDirection]::Vertical,

        [Parameter(Mandatory, ParameterSetName = 'Inline')]
        [ValidateNotNull()]
        [PsterminalUiConstraint[]]$Constraints,

        [Parameter(ParameterSetName = 'Inline')]
        [PsterminalUiFlex]$Flex = [PsterminalUiFlex]::Start,

        [Parameter(ParameterSetName = 'Inline')]
        [int]$Spacing = 0,

        [Parameter(ParameterSetName = 'Inline')]
        [PsterminalUiMargin]$Margin,

        [Parameter()]
        [switch]$IncludeSpacers
    )

    process {
        $resolvedLayout = if ($PSCmdlet.ParameterSetName -eq 'LayoutObject') {
            $Layout
        }
        else {
            $l = [PsterminalUiLayout]::new($Direction, $Constraints).WithFlex($Flex).WithSpacing($Spacing)
            if ($null -ne $Margin) { $l = $l.WithMargin($Margin.Horizontal, $Margin.Vertical) }
            $l
        }

        if ($IncludeSpacers) {
            return $resolvedLayout.SplitWithSpacers($Area)
        }
        return $resolvedLayout.Split($Area)
    }
}
