# Public application lifecycle, rendering, capability, and diagnostic cmdlets

function New-PSTerminalUIApplication {
    <#
    .SYNOPSIS
        Creates a new PSTerminalUI application instance.
    .DESCRIPTION
        Constructs a configurable PsterminalUiApplication with view/update callbacks, initial state,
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
        Optional backend instance (defaults to PsterminalUiConsoleBackend when Start-PSTerminalUIApplication runs).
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
        PsterminalUiApplication
    .EXAMPLE
        $app = New-PSTerminalUIApplication -Title 'Hello' -View { param($f) $f.RenderWidget('Hello, PSTerminalUI!', $f.Area) }
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiApplication])]
    param(
        [Parameter()]
        [string]$Title = 'PSTerminalUI Application',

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
        [PsterminalUiBackend]$Backend,

        [Parameter()]
        [PsterminalUiTheme]$Theme,

        [Parameter()]
        [PsterminalUiViewportMode]$ViewportMode = [PsterminalUiViewportMode]::Fullscreen,

        [Parameter()]
        [ValidateRange(1, 500)]
        [int]$InlineHeight = 10,

        [Parameter()]
        [PsterminalUiRect]$FixedArea,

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

    $app = [PsterminalUiApplication]::new()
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

function Start-PSTerminalUIApplication {
    <#
    .SYNOPSIS
        Starts a PSTerminalUI application event loop and restores terminal state on exit.
    .DESCRIPTION
        Initializes the configured terminal backend, executes the render/event loop until stopped,
        and guarantees terminal state restoration in a finally block.
    .PARAMETER Application
        The PsterminalUiApplication instance to run.
    .INPUTS
        Object (Application)
    .OUTPUTS
        None
    .EXAMPLE
        Start-PSTerminalUIApplication -Application $app
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [PsterminalUiApplication]$Application
    )

    process {
        if ($PSCmdlet.ShouldProcess($Application.Title, 'Run PSTerminalUI application')) {
            $Application.Run()
        }
    }
}

function Stop-PSTerminalUIApplication {
    <#
    .SYNOPSIS
        Signals a running PSTerminalUI application to stop cleanly.
    .DESCRIPTION
        Sets IsRunning to false on the application instance so the main loop terminates after the current pass.
    .PARAMETER Application
        The running PsterminalUiApplication instance.
    .INPUTS
        Object (Application)
    .OUTPUTS
        None
    .EXAMPLE
        Stop-PSTerminalUIApplication -Application $app
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [PsterminalUiApplication]$Application
    )

    process {
        if ($PSCmdlet.ShouldProcess($Application.Title, 'Stop PSTerminalUI application')) {
            $Application.Stop()
        }
    }
}

function Invoke-PSTerminalUIRender {
    <#
    .SYNOPSIS
        Renders a widget into a PsterminalUiFrame or PsterminalUiBuffer.
    .DESCRIPTION
        Immediate-mode helper for rendering widgets (or strings/lines/text) into a frame or buffer area.
    .PARAMETER Frame
        Target PsterminalUiFrame during a draw callback.
    .PARAMETER Buffer
        Target PsterminalUiBuffer when rendering directly outside a Frame.
    .PARAMETER Widget
        Widget instance, string, PsterminalUiLine, or PsterminalUiText to render.
    .PARAMETER Area
        Target PsterminalUiRect area. Defaults to Frame.Area or Buffer.Area when omitted.
    .PARAMETER State
        Optional state object for stateful widgets such as List, Table, TextInput, or Scrollbar.
    .INPUTS
        Object (Widget)
    .OUTPUTS
        None
    .EXAMPLE
        Invoke-PSTerminalUIRender -Frame $frame -Widget $block -Area $frame.Area
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(DefaultParameterSetName = 'Frame')]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Frame')]
        [ValidateNotNull()]
        [PsterminalUiFrame]$Frame,

        [Parameter(Mandatory, ParameterSetName = 'Buffer')]
        [ValidateNotNull()]
        [PsterminalUiBuffer]$Buffer,

        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object]$Widget,

        [Parameter()]
        [PsterminalUiRect]$Area,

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
                [PsterminalUiWidgetHelper]::RenderChild($Widget, $targetArea, $Buffer, $null)
            }
        }
    }
}

function Get-PSTerminalUICapability {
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
        PsterminalUiTerminalCapabilities
    .EXAMPLE
        Get-PSTerminalUICapability
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTerminalCapabilities])]
    param(
        [Parameter()]
        [hashtable]$Environment
    )

    return Resolve-PSTerminalUITerminalCapability -EnvironmentOverride $Environment
}

function Test-PSTerminalUICapability {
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
        Test-PSTerminalUICapability -Capability TrueColor
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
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

    $caps = Resolve-PSTerminalUITerminalCapability -EnvironmentOverride $Environment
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

function Get-PSTerminalUIDiagnostic {
    <#
    .SYNOPSIS
        Retrieves diagnostic log entries recorded by PSTerminalUI subsystems.
    .DESCRIPTION
        Returns diagnostic entries from the bounded internal PSTerminalUI ring buffer filtered by minimum level.
    .PARAMETER Level
        Optional minimum diagnostic level filter.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PSCustomObject[]
    .EXAMPLE
        Get-PSTerminalUIDiagnostic -Level Warning
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [Parameter()]
        [PsterminalUiDiagnosticLevel]$Level = [PsterminalUiDiagnosticLevel]::Trace
    )

    [System.Threading.Monitor]::Enter($script:PSTerminalUIDiagnosticLock)
    try {
        $items = @($script:PSTerminalUIDiagnosticQueue.ToArray() | Where-Object { $_.Level -ge $Level })
        return $items
    }
    finally {
        [System.Threading.Monitor]::Exit($script:PSTerminalUIDiagnosticLock)
    }
}

function Clear-PSTerminalUIDiagnostic {
    <#
    .SYNOPSIS
        Clears buffered PSTerminalUI diagnostic entries.
    .DESCRIPTION
        Empties the internal PSTerminalUI diagnostic queue.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        None
    .EXAMPLE
        Clear-PSTerminalUIDiagnostic
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/application
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param()

    if ($PSCmdlet.ShouldProcess('PSTerminalUI Diagnostics Queue', 'Clear entries')) {
        [System.Threading.Monitor]::Enter($script:PSTerminalUIDiagnosticLock)
        try {
            $script:PSTerminalUIDiagnosticQueue.Clear()
        }
        finally {
            [System.Threading.Monitor]::Exit($script:PSTerminalUIDiagnosticLock)
        }
    }
}

