# Public cmdlets for Overlay and Navigation Widgets: Dialog, Modal, Popup, Tooltip, Notification, Scrollbar, Viewport

function New-PSTUIPopup {
    <#
    .SYNOPSIS
        Creates a centered floating Popup overlay widget.
    .DESCRIPTION
        Clears the underlying area, draws a shadowed rounded block, and renders the child widget inside.
    .PARAMETER Title
        Optional popup title.
    .PARAMETER Child
        Child widget displayed inside the popup.
    .PARAMETER WidthPercent
        Width percentage relative to parent area.
    .PARAMETER HeightPercent
        Height percentage relative to parent area.
    .PARAMETER FixedWidth
        Optional explicit width in cells (overrides WidthPercent).
    .PARAMETER FixedHeight
        Optional explicit height in cells (overrides HeightPercent).
    .PARAMETER Style
        Base popup style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiPopup
    .EXAMPLE
        New-PSTUIPopup -Title 'Preview' -Child (New-PSTUIParagraph 'Popup body' -Wrap)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiPopup])]
    param(
        [Parameter(Position = 0)]
        [string]$Title = '',

        [Parameter(Position = 1)]
        [object]$Child,

        [Parameter()]
        [ValidateRange(5, 100)]
        [int]$WidthPercent = 60,

        [Parameter()]
        [ValidateRange(5, 100)]
        [int]$HeightPercent = 40,

        [Parameter()]
        [ValidateRange(0, 1000)]
        [int]$FixedWidth = 0,

        [Parameter()]
        [ValidateRange(0, 1000)]
        [int]$FixedHeight = 0,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $p = [PstuiPopup]::new()
    if (-not [string]::IsNullOrEmpty($Title)) { $p.Block.AddTitle($Title, $null, $null) }
    $p.Child = $Child
    $p.WidthPercent = $WidthPercent
    $p.HeightPercent = $HeightPercent
    $p.FixedWidth = $FixedWidth
    $p.FixedHeight = $FixedHeight
    if ($null -ne $Style) { $p.Style = $Style }
    return $p
}

function New-PSTUIModal {
    <#
    .SYNOPSIS
        Creates a Modal overlay widget that dims the backdrop and traps events while open.
    .DESCRIPTION
        Wraps a centered overlay with backdrop dimming and Escape-key dismissal support.
    .PARAMETER Title
        Modal title.
    .PARAMETER Child
        Child widget inside the modal.
    .PARAMETER WidthPercent
        Modal width percentage.
    .PARAMETER HeightPercent
        Modal height percentage.
    .PARAMETER NoBackdropDim
        Disables dimming of the background area.
    .PARAMETER Style
        Base modal style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiModal
    .EXAMPLE
        New-PSTUIModal -Title 'Settings' -Child $settingsForm
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiModal])]
    param(
        [Parameter(Position = 0)]
        [string]$Title = '',

        [Parameter(Position = 1)]
        [object]$Child,

        [Parameter()]
        [ValidateRange(5, 100)]
        [int]$WidthPercent = 60,

        [Parameter()]
        [ValidateRange(5, 100)]
        [int]$HeightPercent = 45,

        [Parameter()]
        [switch]$NoBackdropDim,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $m = [PstuiModal]::new()
    if (-not [string]::IsNullOrEmpty($Title)) { $m.Block.AddTitle($Title, $null, $null) }
    $m.Child = $Child
    $m.WidthPercent = $WidthPercent
    $m.HeightPercent = $HeightPercent
    $m.DimBackdrop = -not [bool]$NoBackdropDim
    if ($null -ne $Style) { $m.Style = $Style }
    return $m
}

function New-PSTUIDialog {
    <#
    .SYNOPSIS
        Creates an interactive confirmation or alert Dialog modal with buttons.
    .DESCRIPTION
        Displays a centered modal dialog with a title, wrapped message text, action buttons,
        keyboard focus cycling (Left/Right/Tab), Escape cancellation, and OnResult callback.
    .PARAMETER Title
        Dialog title.
    .PARAMETER Message
        Dialog body message.
    .PARAMETER Buttons
        Button labels (defaults to @('OK', 'Cancel')).
    .PARAMETER OnResult
        Callback invoked with ($selectedLabel, $dialog, $context).
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiDialog
    .EXAMPLE
        New-PSTUIDialog -Title 'Confirm Delete' -Message 'Delete selected item?' -Buttons @('Yes', 'No')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiDialog])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Title,

        [Parameter(Mandatory, Position = 1)]
        [string]$Message,

        [Parameter()]
        [string[]]$Buttons = @('OK', 'Cancel'),

        [Parameter()]
        [scriptblock]$OnResult,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $d = [PstuiDialog]::new($Title, $Message)
    foreach ($btn in $Buttons) { $d.AddButton($btn) }
    $d.OnResult = $OnResult
    if ($null -ne $Style) { $d.Style = $Style }
    return $d
}

function New-PSTUITooltip {
    <#
    .SYNOPSIS
        Creates a contextual Tooltip overlay anchored to a rectangle.
    .DESCRIPTION
        Automatically positions a compact bordered or borderless callout next to the target anchor
        without overflowing the screen bounds.
    .PARAMETER Text
        Tooltip message text.
    .PARAMETER Anchor
        Target PstuiRect to anchor near.
    .PARAMETER Placement
        Preferred placement (Auto, Top, Bottom, Left, Right).
    .PARAMETER Borderless
        Renders without a border frame.
    .PARAMETER Style
        Tooltip style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTooltip
    .EXAMPLE
        New-PSTUITooltip -Text 'Press Enter to edit' -Anchor (New-PSTUIRect 10 4 12 1)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTooltip])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Text,

        [Parameter(Mandatory, Position = 1)]
        [PstuiRect]$Anchor,

        [Parameter()]
        [PstuiTooltipPlacement]$Placement = [PstuiTooltipPlacement]::Auto,

        [Parameter()]
        [switch]$Borderless,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $tt = [PstuiTooltip]::new($Text, $Anchor)
    $tt.Placement = $Placement
    $tt.Bordered = -not [bool]$Borderless
    if ($null -ne $Style) { $tt.Style = $Style }
    return $tt
}

function New-PSTUINotification {
    <#
    .SYNOPSIS
        Creates a Notification toast stack widget or single toast entry.
    .DESCRIPTION
        Initializes a PstuiNotificationStack managing timed toast banners positioned in the top-right corner.
    .PARAMETER Title
        Optional initial notification title.
    .PARAMETER Message
        Optional initial notification message.
    .PARAMETER Level
        Semantic severity level (Neutral, Info, Success, Warning, Error).
    .PARAMETER DurationSeconds
        Auto-dismiss lifetime in seconds (0 for persistent).
    .PARAMETER MaxWidth
        Maximum toast width in columns.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiNotificationStack
    .EXAMPLE
        $toasts = New-PSTUINotification -Title 'Saved' -Message 'Config written' -Level Success
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiNotificationStack])]
    param(
        [Parameter(Position = 0)]
        [string]$Title = '',

        [Parameter(Position = 1)]
        [string]$Message = '',

        [Parameter()]
        [PstuiStatusLevel]$Level = [PstuiStatusLevel]::Info,

        [Parameter()]
        [ValidateRange(0.0, 3600.0)]
        [double]$DurationSeconds = 5.0,

        [Parameter()]
        [ValidateRange(12, 120)]
        [int]$MaxWidth = 42
    )

    $stack = [PstuiNotificationStack]::new()
    $stack.MaxWidth = $MaxWidth
    if (-not [string]::IsNullOrEmpty($Title) -or (-not [string]::IsNullOrEmpty($Message))) {
        $stack.Push($Title, $Message, $Level, $DurationSeconds)
    }
    return $stack
}

function New-PSTUIScrollbar {
    <#
    .SYNOPSIS
        Creates a vertical or horizontal Scrollbar widget.
    .DESCRIPTION
        Renders a track, begin/end arrows, and proportional thumb reflecting PstuiScrollbarState.
    .PARAMETER Orientation
        Scrollbar edge orientation (VerticalRight, VerticalLeft, HorizontalBottom, HorizontalTop).
    .PARAMETER ContentLength
        Total scrollable item/line count when State is not provided.
    .PARAMETER Position
        Current scroll position.
    .PARAMETER ViewportLength
        Visible viewport length.
    .PARAMETER State
        External PstuiScrollbarState.
    .PARAMETER ThumbStyle
        Style applied to the thumb indicator.
    .PARAMETER TrackStyle
        Style applied to the track.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiScrollbar
    .EXAMPLE
        New-PSTUIScrollbar -Orientation VerticalRight -ContentLength 100 -Position 20 -ViewportLength 24
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiScrollbar])]
    param(
        [Parameter()]
        [PstuiScrollbarOrientation]$Orientation = [PstuiScrollbarOrientation]::VerticalRight,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ContentLength = 0,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$Position = 0,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$ViewportLength = 0,

        [Parameter()]
        [PstuiScrollbarState]$State,

        [Parameter()]
        [PstuiStyle]$ThumbStyle,

        [Parameter()]
        [PstuiStyle]$TrackStyle
    )

    $sb = [PstuiScrollbar]::new($Orientation)
    if ($null -ne $State) {
        $sb.State = $State
    }
    else {
        $sb.State = [PstuiScrollbarState]::new($ContentLength)
        $sb.State.Position = $Position
        $sb.State.ViewportContentLength = $ViewportLength
    }
    if ($null -ne $ThumbStyle) { $sb.ThumbStyle = $ThumbStyle }
    if ($null -ne $TrackStyle) { $sb.TrackStyle = $TrackStyle }
    return $sb
}

function New-PSTUIViewport {
    <#
    .SYNOPSIS
        Creates a scrollable Viewport container widget.
    .DESCRIPTION
        Renders a child widget into a virtual canvas of (ContentWidth x ContentHeight) and displays
        the scrolled slice with an optional vertical scrollbar and keyboard/mouse scroll support.
    .PARAMETER Child
        Child widget rendered inside the virtual canvas.
    .PARAMETER ContentWidth
        Virtual canvas width in columns.
    .PARAMETER ContentHeight
        Virtual canvas height in rows.
    .PARAMETER State
        External PstuiViewportState.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER HideScrollbar
        Disables the automatic vertical scrollbar.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiViewport
    .EXAMPLE
        New-PSTUIViewport -Child $longParagraph -ContentWidth 80 -ContentHeight 100 -Block (New-PSTUIBlock -Title 'Output')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiViewport])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Child,

        [Parameter()]
        [ValidateRange(1, 5000)]
        [int]$ContentWidth = 80,

        [Parameter()]
        [ValidateRange(1, 50000)]
        [int]$ContentHeight = 40,

        [Parameter()]
        [PstuiViewportState]$State,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [switch]$HideScrollbar,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $vp = [PstuiViewport]::new($Child, $ContentWidth, $ContentHeight)
    if ($null -ne $State) { $vp.State = $State }
    $vp.Block = $Block
    $vp.ShowVerticalScrollbar = -not [bool]$HideScrollbar
    $vp.Focused = [bool]$Focused
    if ($null -ne $Style) { $vp.Style = $Style }
    return $vp
}
