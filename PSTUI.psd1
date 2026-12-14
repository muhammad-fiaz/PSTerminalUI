@{
    RootModule        = 'PSTUI.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = 'b8d9a342-6f4b-4b88-9c6e-14f9a7c2e831'
    Author            = 'Muhammad Fiaz'
    CompanyName       = 'Muhammad Fiaz'
    Copyright         = '(c) 2026 Muhammad Fiaz. All rights reserved.'
    Description       = 'PSTUI is a modern, native PowerShell framework for building interactive, responsive, and visually appealing terminal applications across Windows, Linux, and macOS.'
    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    FunctionsToExport = @(
        # Application & Terminal Lifecycle
        'New-PSTUIApplication',
        'Start-PSTUIApplication',
        'Stop-PSTUIApplication',
        'Invoke-PSTUIRender',
        'Get-PSTUICapability',
        'Test-PSTUICapability',
        'Get-PSTUIDiagnostic',
        'Clear-PSTUIDiagnostic',

        # Styling & Themes
        'New-PSTUIColor',
        'New-PSTUIStyle',
        'New-PSTUITheme',
        'Get-PSTUITheme',
        'Set-PSTUITheme',

        # Layout & Geometry
        'New-PSTUIRect',
        'New-PSTUIConstraint',
        'New-PSTUILayout',
        'Split-PSTUILayout',
        'New-PSTUIPadding',
        'New-PSTUIMargin',

        # Text & Unicode
        'New-PSTUISpan',
        'New-PSTUILine',
        'New-PSTUIText',
        'Get-PSTUIStringWidth',
        'ConvertFrom-PSTUIAnsi',

        # Basic Widgets
        'New-PSTUIBlock',
        'New-PSTUITextWidget',
        'New-PSTUIParagraph',
        'New-PSTUISpacer',
        'New-PSTUISeparator',
        'New-PSTUIClear',

        # Layout Widgets
        'New-PSTUIContainer',
        'New-PSTUIPanel',
        'New-PSTUIRow',
        'New-PSTUIColumn',
        'New-PSTUIGrid',
        'New-PSTUIFlex',
        'New-PSTUIStack',

        # Interactive Widgets & States
        'New-PSTUIButton',
        'New-PSTUIInput',
        'New-PSTUITextArea',
        'New-PSTUICheckbox',
        'New-PSTUIRadio',
        'New-PSTUISelect',
        'New-PSTUIDropdown',
        'New-PSTUIList',
        'New-PSTUITable',
        'New-PSTUITabs',
        'New-PSTUIMenu',

        # Display Widgets
        'New-PSTUIProgressBar',
        'New-PSTUIGauge',
        'New-PSTUISparkline',
        'New-PSTUIBarChart',
        'New-PSTUIChart',
        'New-PSTUISpinner',
        'New-PSTUIStatus',
        'New-PSTUIBadge',
        'New-PSTUIBreadcrumb',

        # Overlay & Navigation Widgets
        'New-PSTUIDialog',
        'New-PSTUIModal',
        'New-PSTUIPopup',
        'New-PSTUITooltip',
        'New-PSTUINotification',
        'New-PSTUIScrollbar',
        'New-PSTUIViewport',

        # Testing & Input Helpers
        'New-PSTUITestBackend',
        'New-PSTUIBuffer',
        'New-PSTUIKeyEvent',
        'New-PSTUIMouseEvent',
        'New-PSTUIFocusManager',
        'Export-PSTUIBufferText'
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
                'PSTUI',
                'TUI',
                'TerminalUI',
                'ConsoleUI',
                'ANSI',
                'Framework',
                'CrossPlatform',
                'Widgets',
                'DeveloperTools',
                'Terminal',
                'Console',
                'Dashboard'
            )
            LicenseUri   = 'https://github.com/muhammad-fiaz/PSTUI/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/muhammad-fiaz/PSTUI'
            ReleaseNotes = 'Initial release of PSTUI native cross-platform PowerShell TUI framework.'
        }
    }
}

