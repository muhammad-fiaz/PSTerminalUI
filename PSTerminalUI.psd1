@{
    RootModule        = 'PSTerminalUI.psm1'
    ModuleVersion     = '0.1.1'
    GUID              = 'b8d9a342-6f4b-4b88-9c6e-14f9a7c2e831'
    Author            = 'Muhammad Fiaz'
    CompanyName       = 'Muhammad Fiaz'
    Copyright         = 'Copyright (c) 2026 Muhammad Fiaz'
    Description       = 'PSTerminalUI is a modern, native PowerShell framework for building interactive, responsive, and visually appealing terminal user interfaces across Windows, Linux, and macOS.'
    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    FunctionsToExport = @(
        # Application & Terminal Lifecycle
        'New-PSTerminalUIApplication',
        'Start-PSTerminalUIApplication',
        'Stop-PSTerminalUIApplication',
        'Invoke-PSTerminalUIRender',
        'Get-PSTerminalUICapability',
        'Test-PSTerminalUICapability',
        'Get-PSTerminalUIDiagnostic',
        'Clear-PSTerminalUIDiagnostic',

        # Styling & Themes
        'New-PSTerminalUIColor',
        'New-PSTerminalUIStyle',
        'New-PSTerminalUITheme',
        'Get-PSTerminalUITheme',
        'Set-PSTerminalUITheme',

        # Layout & Geometry
        'New-PSTerminalUIRect',
        'New-PSTerminalUIConstraint',
        'New-PSTerminalUILayout',
        'Split-PSTerminalUILayout',
        'New-PSTerminalUIPadding',
        'New-PSTerminalUIMargin',

        # Text & Unicode
        'New-PSTerminalUISpan',
        'New-PSTerminalUILine',
        'New-PSTerminalUIText',
        'Get-PSTerminalUIStringWidth',
        'ConvertFrom-PSTerminalUIAnsi',

        # Basic Widgets
        'New-PSTerminalUIBlock',
        'New-PSTerminalUITextWidget',
        'New-PSTerminalUIParagraph',
        'New-PSTerminalUISpacer',
        'New-PSTerminalUISeparator',
        'New-PSTerminalUIClear',

        # Layout Widgets
        'New-PSTerminalUIContainer',
        'New-PSTerminalUIPanel',
        'New-PSTerminalUIRow',
        'New-PSTerminalUIColumn',
        'New-PSTerminalUIGrid',
        'New-PSTerminalUIFlex',
        'New-PSTerminalUIStack',

        # Interactive Widgets & States
        'New-PSTerminalUIButton',
        'New-PSTerminalUIInput',
        'New-PSTerminalUITextArea',
        'New-PSTerminalUICheckbox',
        'New-PSTerminalUIRadio',
        'New-PSTerminalUISelect',
        'New-PSTerminalUIDropdown',
        'New-PSTerminalUIList',
        'New-PSTerminalUITable',
        'New-PSTerminalUITabs',
        'New-PSTerminalUIMenu',

        # Display Widgets
        'New-PSTerminalUIProgressBar',
        'New-PSTerminalUIGauge',
        'New-PSTerminalUISparkline',
        'New-PSTerminalUIBarChart',
        'New-PSTerminalUIChart',
        'New-PSTerminalUISpinner',
        'New-PSTerminalUIStatus',
        'New-PSTerminalUIBadge',
        'New-PSTerminalUIBreadcrumb',

        # Overlay & Navigation Widgets
        'New-PSTerminalUIDialog',
        'New-PSTerminalUIModal',
        'New-PSTerminalUIPopup',
        'New-PSTerminalUITooltip',
        'New-PSTerminalUINotification',
        'New-PSTerminalUIScrollbar',
        'New-PSTerminalUIViewport',

        # Testing & Input Helpers
        'New-PSTerminalUITestBackend',
        'New-PSTerminalUIBuffer',
        'New-PSTerminalUIKeyEvent',
        'New-PSTerminalUIMouseEvent',
        'New-PSTerminalUIFocusManager',
        'Export-PSTerminalUIBufferText'
    )
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    DscResourcesToExport = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @(
                'PSEdition_Core',
                'Windows',
                'Linux',
                'MacOS',
                'PowerShell',
                'PowerShell7',
                'PowerShellCore',
                'PSTerminalUI',
                'TUI',
                'TerminalUI',
                'Terminal',
                'Console',
                'ConsoleUI',
                'CLI',
                'Framework',
                'Interactive',
                'Widgets',
                'Layout',
                'Rendering',
                'CrossPlatform',
                'Dashboard',
                'ANSI'
            )
            LicenseUri               = 'https://github.com/muhammad-fiaz/PSTerminalUI/blob/main/LICENSE'
            ProjectUri               = 'https://github.com/muhammad-fiaz/PSTerminalUI'
            RequireLicenseAcceptance = $false
            ReleaseNotes             = 'Initial release of PSTerminalUI native cross-platform PowerShell TUI framework.'
        }
    }
}

