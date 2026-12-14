# Public application lifecycle, rendering, capability, and diagnostic cmdlets

function New-PSTUIApplication {
    <#
    .SYNOPSIS
        Creates a new PSTUI application instance.
    .DESCRIPTION
        Constructs a configurable PstuiApplication with view/update callbacks, initial state,
        viewport mode, theme, and terminal backend options.
    .PARAMETER Title
        Window title set on supported terminals.
    .PARAMETER State
        Initial application state object or hashtable passed to View, Update, and OnEvent callbacks.
    .PARAMETER View
        Render callback receiving ($Frame, $State, $Application).
    .PARAMETER Update
        Optional TEA-style update callback receiving ($State, $Event, $Application). Return 'Quit' to stop.
    .PARAMETER OnEvent
        Optional event callback receiving ($Event, $State, $Application).
    .PARAMETER OnStart
        Optional lifecycle hook invoked once before the first render pass.
    .PARAMETER OnStop
        Optional lifecycle hook invoked during shutdown before terminal restoration.
    .PARAMETER Backend
        Optional backend instance (defaults to PstuiConsoleBackend when Start-PSTUIApplication runs).
    .PARAMETER Theme
        Theme applied to the application frame.
    .PARAMETER ViewportMode
        Rendering viewport mode: Fullscreen, Inline, or Fixed.
    .PARAMETER InlineHeight
        Height in terminal rows when ViewportMode is Inline.
    .PARAMETER FixedArea
        Target rectangle when ViewportMode is Fixed.
    .PARAMETER TickRateMs
        Idle tick interval in milliseconds (minimum 5ms).
    .PARAMETER MaxFrames
        Optional maximum frame cap (0 for unlimited), useful for headless test runs.
    .PARAMETER EnableMouse
        Enables VT SGR mouse reporting when supported.
    .PARAMETER DisableAlternateScreen
        Disables alternate screen switching in Fullscreen mode.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiApplication
    .EXAMPLE
        $app = New-PSTUIApplication -Title 'Hello' -View { param($f) $f.RenderWidget('Hello, PSTUI!', $f.Area) }
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiApplication])]
    param(
        [Parameter()]
        [string]$Title = 'PSTUI Application',

        [Parameter()]
        [object]$State = @{},

        [Parameter()]
        [scriptblock]$View,

        [Parameter()]
        [scriptblock]$Update,

        [Parameter()]
        [scriptblock]$OnEvent,

        [Parameter()]
        [scriptblock]$OnStart,

        [Parameter()]
        [scriptblock]$OnStop,

        [Parameter()]
        [PstuiBackend]$Backend,

        [Parameter()]
        [PstuiTheme]$Theme,

        [Parameter()]
        [PstuiViewportMode]$ViewportMode = [PstuiViewportMode]::Fullscreen,

        [Parameter()]
        [ValidateRange(1, 500)]
        [int]$InlineHeight = 10,

        [Parameter()]
        [PstuiRect]$FixedArea,

        [Parameter()]
        [ValidateRange(5, 60000)]
        [int]$TickRateMs = 50,

        [Parameter()]
        [ValidateRange(0, 1000000)]
        [int]$MaxFrames = 0,

        [Parameter()]
        [switch]$EnableMouse,

        [Parameter()]
        [switch]$DisableAlternateScreen
    )

    $app = [PstuiApplication]::new()
    $app.Title = $Title
    $app.State = if ($null -ne $State) { $State } else { @{} }
    $app.View = $View
    $app.Update = $Update
    $app.OnEvent = $OnEvent
    $app.OnStart = $OnStart
    $app.OnStop = $OnStop
    $app.Backend = $Backend
    if ($null -ne $Theme) { $app.Theme = $Theme }
    $app.ViewportMode = $ViewportMode
    $app.InlineHeight = $InlineHeight
    if ($null -ne $FixedArea) { $app.FixedArea = $FixedArea }
    $app.TickRateMs = $TickRateMs
    $app.MaxFrames = $MaxFrames
    $app.EnableMouse = [bool]$EnableMouse
    $app.AlternateScreen = -not [bool]$DisableAlternateScreen
    return $app
}

function Start-PSTUIApplication {
    <#
    .SYNOPSIS
        Starts a PSTUI application event loop and restores terminal state on exit.
    .DESCRIPTION
        Initializes the configured terminal backend, executes the render/event loop until stopped,
        and guarantees terminal state restoration in a finally block.
    .PARAMETER Application
        The PstuiApplication instance to run.
    .INPUTS
        Object (Application)
    .OUTPUTS
        None
    .EXAMPLE
        Start-PSTUIApplication -Application $app
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [PstuiApplication]$Application
    )

    process {
        if ($PSCmdlet.ShouldProcess($Application.Title, 'Run PSTUI application')) {
            $Application.Run()
        }
    }
}

function Stop-PSTUIApplication {
    <#
    .SYNOPSIS
        Signals a running PSTUI application to stop cleanly.
    .DESCRIPTION
        Sets IsRunning to false on the application instance so the main loop terminates after the current pass.
    .PARAMETER Application
        The running PstuiApplication instance.
    .INPUTS
        Object (Application)
    .OUTPUTS
        None
    .EXAMPLE
        Stop-PSTUIApplication -Application $app
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [PstuiApplication]$Application
    )

    process {
        if ($PSCmdlet.ShouldProcess($Application.Title, 'Stop PSTUI application')) {
            $Application.Stop()
        }
    }
}

function Invoke-PSTUIRender {
    <#
    .SYNOPSIS
        Renders a widget into a PstuiFrame or PstuiBuffer.
    .DESCRIPTION
        Immediate-mode helper for rendering widgets (or strings/lines/text) into a frame or buffer area.
    .PARAMETER Frame
        Target PstuiFrame during a draw callback.
    .PARAMETER Buffer
        Target PstuiBuffer when rendering directly outside a Frame.
    .PARAMETER Widget
        Widget instance, string, PstuiLine, or PstuiText to render.
    .PARAMETER Area
        Target PstuiRect area. Defaults to Frame.Area or Buffer.Area when omitted.
    .PARAMETER State
        Optional state object for stateful widgets such as List, Table, TextInput, or Scrollbar.
    .INPUTS
        Object (Widget)
    .OUTPUTS
        None
    .EXAMPLE
        Invoke-PSTUIRender -Frame $frame -Widget $block -Area $frame.Area
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Frame')]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Frame')]
        [ValidateNotNull()]
        [PstuiFrame]$Frame,

        [Parameter(Mandatory, ParameterSetName = 'Buffer')]
        [ValidateNotNull()]
        [PstuiBuffer]$Buffer,

        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object]$Widget,

        [Parameter()]
        [PstuiRect]$Area,

        [Parameter()]
        [object]$State
    )

    process {
        if ($PSCmdlet.ParameterSetName -eq 'Frame') {
            $targetArea = if ($null -ne $Area) { $Area } else { $Frame.Area }
            if ($null -ne $State) {
                $Frame.RenderStatefulWidget($Widget, $targetArea, $State)
            }
            else {
                $Frame.RenderWidget($Widget, $targetArea)
            }
        }
        else {
            $targetArea = if ($null -ne $Area) { $Area } else { $Buffer.Area }
            if ($null -ne $State -and ($Widget.PSObject.Methods.Name -contains 'RenderStateful')) {
                $Widget.RenderStateful($targetArea, $Buffer, $State)
            }
            else {
                [PstuiWidgetHelper]::RenderChild($Widget, $targetArea, $Buffer, $null)
            }
        }
    }
}

function Get-PSTUICapability {
    <#
    .SYNOPSIS
        Detects and returns current operating system and terminal capabilities.
    .DESCRIPTION
        Probes OS platform, stream redirection, ANSI/VT support, color depth (TrueColor/256/16/None),
        Unicode support, mouse support, and safe console dimensions.
    .PARAMETER Environment
        Optional hashtable overriding environment variables for simulation or testing.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTerminalCapabilities
    .EXAMPLE
        Get-PSTUICapability
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTerminalCapabilities])]
    param(
        [Parameter()]
        [hashtable]$Environment
    )

    return Resolve-PSTUITerminalCapability -EnvironmentOverride $Environment
}

function Test-PSTUICapability {
    <#
    .SYNOPSIS
        Tests whether a specific terminal capability is supported in the current environment.
    .DESCRIPTION
        Evaluates capability flags such as AnsiVt, TrueColor, Color256, Unicode, Mouse,
        AlternateScreen, SynchronizedOutput, or Interactive.
    .PARAMETER Capability
        Capability name to test.
    .PARAMETER Environment
        Optional environment variable overrides for testing.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        System.Boolean
    .EXAMPLE
        Test-PSTUICapability -Capability TrueColor
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateSet('AnsiVt', 'TrueColor', 'Color256', 'Color', 'Unicode', 'Mouse', 'AlternateScreen', 'BracketedPaste', 'SynchronizedOutput', 'Interactive')]
        [string]$Capability,

        [Parameter()]
        [hashtable]$Environment
    )

    $caps = Resolve-PSTUITerminalCapability -EnvironmentOverride $Environment
    switch ($Capability) {
        'AnsiVt' { return $caps.SupportsAnsiVt }
        'TrueColor' { return $caps.HasTrueColor() }
        'Color256' { return $caps.Has256Colors() }
        'Color' { return $caps.HasColor() }
        'Unicode' { return $caps.SupportsUnicode }
        'Mouse' { return $caps.SupportsMouse }
        'AlternateScreen' { return $caps.SupportsAlternateScreen }
        'BracketedPaste' { return $caps.SupportsBracketedPaste }
        'SynchronizedOutput' { return $caps.SupportsSynchronizedOutput }
        'Interactive' { return $caps.IsInteractive }
    }
    return $false
}

function Get-PSTUIDiagnostic {
    <#
    .SYNOPSIS
        Retrieves diagnostic log entries recorded by PSTUI subsystems.
    .DESCRIPTION
        Returns diagnostic entries from the bounded internal PSTUI ring buffer filtered by minimum level.
    .PARAMETER Level
        Optional minimum diagnostic level filter.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PSCustomObject[]
    .EXAMPLE
        Get-PSTUIDiagnostic -Level Warning
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [Parameter()]
        [PstuiDiagnosticLevel]$Level = [PstuiDiagnosticLevel]::Trace
    )

    [System.Threading.Monitor]::Enter($script:PSTUIDiagnosticLock)
    try {
        $items = @($script:PSTUIDiagnosticQueue.ToArray() | Where-Object { $_.Level -ge $Level })
        return $items
    }
    finally {
        [System.Threading.Monitor]::Exit($script:PSTUIDiagnosticLock)
    }
}

function Clear-PSTUIDiagnostic {
    <#
    .SYNOPSIS
        Clears buffered PSTUI diagnostic entries.
    .DESCRIPTION
        Empties the internal PSTUI diagnostic queue.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        None
    .EXAMPLE
        Clear-PSTUIDiagnostic
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param()

    if ($PSCmdlet.ShouldProcess('PSTUI Diagnostics Queue', 'Clear entries')) {
        [System.Threading.Monitor]::Enter($script:PSTUIDiagnosticLock)
        try {
            $script:PSTUIDiagnosticQueue.Clear()
        }
        finally {
            [System.Threading.Monitor]::Exit($script:PSTUIDiagnosticLock)
        }
    }
}

