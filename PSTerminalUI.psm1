Set-StrictMode -Version Latest

$script:PSTerminalUIModuleRoot = $PSScriptRoot
$script:PSTerminalUIActiveBackends = [System.Collections.Generic.List[object]]::new()

# Ordered loading ensures PowerShell class dependencies resolve cleanly at parse time.
$script:PSTerminalUISourceFiles = @(
    # Core primitives & capability detection
    'src/Core/Enums.ps1',
    'src/Core/Geometry.ps1',
    'src/Core/Diagnostics.ps1',
    'src/Core/Capabilities.ps1',

    # Styling & symbols
    'src/Styling/Color.ps1',
    'src/Styling/Style.ps1',
    'src/Styling/Symbols.ps1',
    'src/Styling/Theme.ps1',

    # Unicode & rich text
    'src/Text/Unicode.ps1',
    'src/Text/RichText.ps1',

    # Cell buffer, diff engine, and frame
    'src/Rendering/Cell.ps1',
    'src/Rendering/Buffer.ps1',
    'src/Rendering/Frame.ps1',

    # Layout engine
    'src/Layout/Constraint.ps1',
    'src/Layout/LayoutEngine.ps1',

    # Input & focus
    'src/Input/Events.ps1',
    'src/Input/VtInputParser.ps1',
    'src/Input/InputReader.ps1',
    'src/Input/FocusManager.ps1',

    # Terminal protocol & backends
    'src/Terminal/AnsiProtocol.ps1',
    'src/Terminal/BackendBase.ps1',
    'src/Terminal/ConsoleBackend.ps1',
    'src/Terminal/TestBackend.ps1',

    # Application state, keybindings, and lifecycle
    'src/Application/State.ps1',
    'src/Application/KeyBindings.ps1',

    # Widget contract and implementations
    'src/Widgets/WidgetContract.ps1',
    'src/Widgets/Basic/Block.ps1',
    'src/Widgets/Basic/TextWidget.ps1',
    'src/Widgets/Basic/Spacer.ps1',
    'src/Widgets/Basic/Clear.ps1',
    'src/Widgets/Layout/Container.ps1',
    'src/Widgets/Layout/Grid.ps1',
    'src/Widgets/Interactive/Button.ps1',
    'src/Widgets/Interactive/TextInput.ps1',
    'src/Widgets/Interactive/TextArea.ps1',
    'src/Widgets/Interactive/Toggle.ps1',
    'src/Widgets/Interactive/Select.ps1',
    'src/Widgets/Interactive/List.ps1',
    'src/Widgets/Interactive/Table.ps1',
    'src/Widgets/Interactive/TabsMenu.ps1',
    'src/Widgets/Display/Progress.ps1',
    'src/Widgets/Display/Charts.ps1',
    'src/Widgets/Display/Status.ps1',
    'src/Widgets/Overlay/Modal.ps1',
    'src/Widgets/Overlay/Feedback.ps1',
    'src/Widgets/Navigation/Scrollable.ps1',

    # Application loop (uses widgets/focus/terminal)
    'src/Application/Application.ps1',

    # Public Verb-Noun API surface
    'src/Public/ApplicationCmdlets.ps1',
    'src/Public/StylingCmdlets.ps1',
    'src/Public/LayoutCmdlets.ps1',
    'src/Public/TextCmdlets.ps1',
    'src/Public/WidgetBasicCmdlets.ps1',
    'src/Public/WidgetLayoutCmdlets.ps1',
    'src/Public/WidgetInteractiveCmdlets.ps1',
    'src/Public/WidgetDisplayCmdlets.ps1',
    'src/Public/WidgetOverlayCmdlets.ps1',
    'src/Public/TestingCmdlets.ps1',

    # TypeAccelerator exports (must be loaded last)
    'src/Core/TypeRegistry.ps1'
)

foreach ($relativeFile in $script:PSTerminalUISourceFiles) {
    $fullPath = [System.IO.Path]::Combine($PSScriptRoot, $relativeFile)
    if (Test-Path -LiteralPath $fullPath) {
        . $fullPath
    }
}

# Ensure any active terminal backends are cleanly restored if the module is removed.
$MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = {
    foreach ($backend in @($script:PSTerminalUIActiveBackends)) {
        try {
            if ($null -ne $backend -and ($backend.PSObject.Methods.Name -contains 'Restore')) {
                $backend.Restore()
            }
        }
        catch {
            # Best-effort restoration during module unload.
            $null = $_
        }
    }
    $script:PSTerminalUIActiveBackends.Clear()
    Unregister-PSTerminalUITypeAccelerator
}

