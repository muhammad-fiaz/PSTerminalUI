# Public testing, buffer, event simulation, and focus management cmdlets

function New-PSTerminalUITestBackend {
    <#
    .SYNOPSIS
        Creates an in-memory PsterminalUiTestBackend for deterministic testing without a real terminal.
    .DESCRIPTION
        Provides an isolated terminal backend recording cell updates, ANSI output, cursor moves,
        and simulated input/resize events.
    .PARAMETER Width
        Initial screen width in columns.
    .PARAMETER Height
        Initial screen height in rows.
    .PARAMETER Capabilities
        Optional custom PsterminalUiTerminalCapabilities instance.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiTestBackend
    .EXAMPLE
        $backend = New-PSTerminalUITestBackend -Width 40 -Height 12
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTestBackend])]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0, 2000)]
        [int]$Width = 80,

        [Parameter(Position = 1)]
        [ValidateRange(0, 2000)]
        [int]$Height = 24,

        [Parameter()]
        [PsterminalUiTerminalCapabilities]$Capabilities
    )

    if ($null -ne $Capabilities) {
        return [PsterminalUiTestBackend]::new($Width, $Height, $Capabilities)
    }
    return [PsterminalUiTestBackend]::new($Width, $Height)
}

function New-PSTerminalUIBuffer {
    <#
    .SYNOPSIS
        Creates an off-screen PsterminalUiBuffer for unit testing or direct cell rendering.
    .DESCRIPTION
        Constructs a cell buffer for the given area or from an array of initial text lines.
    .PARAMETER Area
        Buffer bounds rectangle.
    .PARAMETER Lines
        Optional string lines used to populate and size the buffer.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiBuffer
    .EXAMPLE
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 5)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Area')]
    [OutputType([PsterminalUiBuffer])]
    param(
        [Parameter(ParameterSetName = 'Area', Position = 0)]
        [PsterminalUiRect]$Area,

        [Parameter(Mandatory, ParameterSetName = 'Lines')]
        [string[]]$Lines
    )

    if ($PSCmdlet.ParameterSetName -eq 'Lines') {
        return [PsterminalUiBuffer]::WithLines($Lines)
    }
    $target = if ($null -ne $Area) { $Area } else { [PsterminalUiRect]::new(0, 0, 80, 24) }
    return [PsterminalUiBuffer]::Empty($target)
}

function New-PSTerminalUIKeyEvent {
    <#
    .SYNOPSIS
        Creates a PsterminalUiKeyEvent for simulating keyboard input in tests or components.
    .DESCRIPTION
        Constructs a key event from a PsterminalUiKey enum value, optional character, and key modifiers.
    .PARAMETER Key
        Key code (defaults to Character when Character is provided).
    .PARAMETER Character
        Character value for character keys.
    .PARAMETER Modifiers
        Modifier flags (Shift, Alt, Control).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiKeyEvent
    .EXAMPLE
        New-PSTerminalUIKeyEvent -Key Enter
    .EXAMPLE
        New-PSTerminalUIKeyEvent -Character 'q'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiKeyEvent])]
    param(
        [Parameter(Position = 0)]
        [PsterminalUiKey]$Key = [PsterminalUiKey]::None,

        [Parameter()]
        [string]$Character = '',

        [Parameter()]
        [PsterminalUiKeyModifiers]$Modifiers = [PsterminalUiKeyModifiers]::None
    )

    $resolvedKey = $Key
    if ($resolvedKey -eq [PsterminalUiKey]::None -and (-not [string]::IsNullOrEmpty($Character))) {
        if ($Character -eq ' ') { $resolvedKey = [PsterminalUiKey]::Space }
        else { $resolvedKey = [PsterminalUiKey]::Character }
    }
    return [PsterminalUiKeyEvent]::new($resolvedKey, $Character, $Modifiers)
}

function New-PSTerminalUIMouseEvent {
    <#
    .SYNOPSIS
        Creates a PsterminalUiMouseEvent for testing mouse interactions.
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
        PsterminalUiMouseEvent
    .EXAMPLE
        New-PSTerminalUIMouseEvent -Action Down -Button Left -X 5 -Y 2
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiMouseEvent])]
    param(
        [Parameter(Mandatory)]
        [PsterminalUiMouseAction]$Action,

        [Parameter()]
        [PsterminalUiMouseButton]$Button = [PsterminalUiMouseButton]::Left,

        [Parameter(Mandatory)]
        [ValidateRange(0, 65535)]
        [int]$X,

        [Parameter(Mandatory)]
        [ValidateRange(0, 65535)]
        [int]$Y,

        [Parameter()]
        [PsterminalUiKeyModifiers]$Modifiers = [PsterminalUiKeyModifiers]::None
    )

    return [PsterminalUiMouseEvent]::new($Action, $Button, $X, $Y, $Modifiers)
}

function New-PSTerminalUIFocusManager {
    <#
    .SYNOPSIS
        Creates a PsterminalUiFocusManager for managing Tab/Shift+Tab focus cycling and modal focus traps.
    .DESCRIPTION
        Initializes a focus manager optionally pre-populated with focusable widget IDs.
    .PARAMETER FocusOrder
        Ordered array of focusable widget IDs.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiFocusManager
    .EXAMPLE
        $focus = New-PSTerminalUIFocusManager -FocusOrder @('nameInput', 'emailInput', 'submitBtn')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiFocusManager])]
    param(
        [Parameter(Position = 0)]
        [string[]]$FocusOrder
    )

    $fm = [PsterminalUiFocusManager]::new()
    if ($null -ne $FocusOrder) {
        $fm.SetFocusOrder($FocusOrder)
    }
    return $fm
}

function Export-PSTerminalUIBufferText {
    <#
    .SYNOPSIS
        Exports a PsterminalUiBuffer or PsterminalUiTestBackend screen content as plain text lines or a single string.
    .DESCRIPTION
        Converts cell buffer contents into human-readable lines or joined text for assertions and snapshots.
    .PARAMETER Source
        PsterminalUiBuffer, PsterminalUiTestBackend, or PsterminalUiCompletedFrame to export.
    .PARAMETER AsLines
        Returns an array of strings (one per row) instead of a single newline-joined string.
    .INPUTS
        Object (Source)
    .OUTPUTS
        System.String or System.String[]
    .EXAMPLE
        Export-PSTerminalUIBufferText -Source $backend -AsLines
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/testing
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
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
        $buf = if ($Source -is [PsterminalUiBuffer]) {
            $Source
        }
        elseif ($Source -is [PsterminalUiTestBackend]) {
            $Source.Buffer
        }
        elseif ($Source -is [PsterminalUiCompletedFrame]) {
            $Source.Buffer
        }
        else {
            throw [System.ArgumentException]::new("Expected PsterminalUiBuffer, PsterminalUiTestBackend, or PsterminalUiCompletedFrame.")
        }

        if ($AsLines) {
            return $buf.ExportLines()
        }
        return $buf.ToString()
    }
}
