# Public testing, buffer, event simulation, and focus management cmdlets

function New-PSTUITestBackend {
    <#
    .SYNOPSIS
        Creates an in-memory PstuiTestBackend for deterministic testing without a real terminal.
    .DESCRIPTION
        Provides an isolated terminal backend recording cell updates, ANSI output, cursor moves,
        and simulated input/resize events.
    .PARAMETER Width
        Initial screen width in columns.
    .PARAMETER Height
        Initial screen height in rows.
    .PARAMETER Capabilities
        Optional custom PstuiTerminalCapabilities instance.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTestBackend
    .EXAMPLE
        $backend = New-PSTUITestBackend -Width 40 -Height 12
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTestBackend])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 2000)]
        [int]$Width = 80,

        [Parameter(Position = 1)]
        [ValidateRange(0, 2000)]
        [int]$Height = 24,

        [Parameter()]
        [PstuiTerminalCapabilities]$Capabilities
    )

    if ($null -ne $Capabilities) {
        return [PstuiTestBackend]::new($Width, $Height, $Capabilities)
    }
    return [PstuiTestBackend]::new($Width, $Height)
}

function New-PSTUIBuffer {
    <#
    .SYNOPSIS
        Creates an off-screen PstuiBuffer for unit testing or direct cell rendering.
    .DESCRIPTION
        Constructs a cell buffer for the given area or from an array of initial text lines.
    .PARAMETER Area
        Buffer bounds rectangle.
    .PARAMETER Lines
        Optional string lines used to populate and size the buffer.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiBuffer
    .EXAMPLE
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 5)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Area')]
    [OutputType([PstuiBuffer])]
    param(
        [Parameter(ParameterSetName = 'Area', Position = 0)]
        [PstuiRect]$Area,

        [Parameter(Mandatory, ParameterSetName = 'Lines')]
        [string[]]$Lines
    )

    if ($PSCmdlet.ParameterSetName -eq 'Lines') {
        return [PstuiBuffer]::WithLines($Lines)
    }
    $target = if ($null -ne $Area) { $Area } else { [PstuiRect]::new(0, 0, 80, 24) }
    return [PstuiBuffer]::Empty($target)
}

function New-PSTUIKeyEvent {
    <#
    .SYNOPSIS
        Creates a PstuiKeyEvent for simulating keyboard input in tests or components.
    .DESCRIPTION
        Constructs a key event from a PstuiKey enum value, optional character, and key modifiers.
    .PARAMETER Key
        Key code (defaults to Character when Character is provided).
    .PARAMETER Character
        Character value for character keys.
    .PARAMETER Modifiers
        Modifier flags (Shift, Alt, Control).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiKeyEvent
    .EXAMPLE
        New-PSTUIKeyEvent -Key Enter
    .EXAMPLE
        New-PSTUIKeyEvent -Character 'q'
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiKeyEvent])]
    param(
        [Parameter(Position = 0)]
        [PstuiKey]$Key = [PstuiKey]::None,

        [Parameter()]
        [string]$Character = '',

        [Parameter()]
        [PstuiKeyModifiers]$Modifiers = [PstuiKeyModifiers]::None
    )

    $resolvedKey = $Key
    if ($resolvedKey -eq [PstuiKey]::None -and (-not [string]::IsNullOrEmpty($Character))) {
        if ($Character -eq ' ') { $resolvedKey = [PstuiKey]::Space }
        else { $resolvedKey = [PstuiKey]::Character }
    }
    return [PstuiKeyEvent]::new($resolvedKey, $Character, $Modifiers)
}

function New-PSTUIMouseEvent {
    <#
    .SYNOPSIS
        Creates a PstuiMouseEvent for testing mouse interactions.
    .DESCRIPTION
        Constructs a mouse event with action, button, 0-based (X, Y) coordinates, and modifiers.
    .PARAMETER Action
        Mouse action (Down, Up, Drag, Move, ScrollUp, ScrollDown, ScrollLeft, ScrollRight).
    .PARAMETER Button
        Mouse button (None, Left, Middle, Right).
    .PARAMETER X
        0-based column coordinate.
    .PARAMETER Y
        0-based row coordinate.
    .PARAMETER Modifiers
        Optional keyboard modifiers held during the mouse event.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiMouseEvent
    .EXAMPLE
        New-PSTUIMouseEvent -Action Down -Button Left -X 5 -Y 2
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiMouseEvent])]
    param(
        [Parameter(Mandatory)]
        [PstuiMouseAction]$Action,

        [Parameter()]
        [PstuiMouseButton]$Button = [PstuiMouseButton]::Left,

        [Parameter(Mandatory)]
        [ValidateRange(0, 65535)]
        [int]$X,

        [Parameter(Mandatory)]
        [ValidateRange(0, 65535)]
        [int]$Y,

        [Parameter()]
        [PstuiKeyModifiers]$Modifiers = [PstuiKeyModifiers]::None
    )

    return [PstuiMouseEvent]::new($Action, $Button, $X, $Y, $Modifiers)
}

function New-PSTUIFocusManager {
    <#
    .SYNOPSIS
        Creates a PstuiFocusManager for managing Tab/Shift+Tab focus cycling and modal focus traps.
    .DESCRIPTION
        Initializes a focus manager optionally pre-populated with focusable widget IDs.
    .PARAMETER FocusOrder
        Ordered array of focusable widget IDs.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiFocusManager
    .EXAMPLE
        $focus = New-PSTUIFocusManager -FocusOrder @('nameInput', 'emailInput', 'submitBtn')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiFocusManager])]
    param(
        [Parameter(Position = 0)]
        [string[]]$FocusOrder
    )

    $fm = [PstuiFocusManager]::new()
    if ($null -ne $FocusOrder) {
        $fm.SetFocusOrder($FocusOrder)
    }
    return $fm
}

function Export-PSTUIBufferText {
    <#
    .SYNOPSIS
        Exports a PstuiBuffer or PstuiTestBackend screen content as plain text lines or a single string.
    .DESCRIPTION
        Converts cell buffer contents into human-readable lines or joined text for assertions and snapshots.
    .PARAMETER Source
        PstuiBuffer, PstuiTestBackend, or PstuiCompletedFrame to export.
    .PARAMETER AsLines
        Returns an array of strings (one per row) instead of a single newline-joined string.
    .INPUTS
        Object (Source)
    .OUTPUTS
        System.String or System.String[]
    .EXAMPLE
        Export-PSTUIBufferText -Source $backend -AsLines
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([string], [string[]])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNull()]
        [object]$Source,

        [Parameter()]
        [switch]$AsLines
    )

    process {
        $buf = if ($Source -is [PstuiBuffer]) {
            $Source
        }
        elseif ($Source -is [PstuiTestBackend]) {
            $Source.Buffer
        }
        elseif ($Source -is [PstuiCompletedFrame]) {
            $Source.Buffer
        }
        else {
            throw [System.ArgumentException]::new("Expected PstuiBuffer, PstuiTestBackend, or PstuiCompletedFrame.")
        }

        if ($AsLines) {
            return $buf.ExportLines()
        }
        return $buf.ToString()
    }
}
