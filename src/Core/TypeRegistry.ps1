# Public TypeAccelerator registration so all PSTerminalUI classes and enums resolve seamlessly via Import-Module

$script:PSTerminalUIRegisteredTypeNames = [System.Collections.Generic.List[string]]::new()

function Register-PSTerminalUITypeAccelerator {
    [CmdletBinding()]
    param()

    $ta = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
    if ($null -eq $ta) { return }

    $types = [ordered]@{
        'PsterminalUiAlignment'            = [PsterminalUiAlignment]
        'PsterminalUiAnsiProtocol'         = [PsterminalUiAnsiProtocol]
        'PsterminalUiApplication'          = [PsterminalUiApplication]
        'PsterminalUiBackend'              = [PsterminalUiBackend]
        'PsterminalUiBadge'                = [PsterminalUiBadge]
        'PsterminalUiBarChart'             = [PsterminalUiBarChart]
        'PsterminalUiBarItem'              = [PsterminalUiBarItem]
        'PsterminalUiBlock'                = [PsterminalUiBlock]
        'PsterminalUiBorders'              = [PsterminalUiBorders]
        'PsterminalUiBorderSet'            = [PsterminalUiBorderSet]
        'PsterminalUiBorderType'           = [PsterminalUiBorderType]
        'PsterminalUiBreadcrumb'           = [PsterminalUiBreadcrumb]
        'PsterminalUiBuffer'               = [PsterminalUiBuffer]
        'PsterminalUiButton'               = [PsterminalUiButton]
        'PsterminalUiCell'                 = [PsterminalUiCell]
        'PsterminalUiCellDiffOption'       = [PsterminalUiCellDiffOption]
        'PsterminalUiChart'                = [PsterminalUiChart]
        'PsterminalUiChartDataset'         = [PsterminalUiChartDataset]
        'PsterminalUiChartGraphType'       = [PsterminalUiChartGraphType]
        'PsterminalUiChartMarker'          = [PsterminalUiChartMarker]
        'PsterminalUiCheckbox'             = [PsterminalUiCheckbox]
        'PsterminalUiClear'                = [PsterminalUiClear]
        'PsterminalUiClearType'            = [PsterminalUiClearType]
        'PsterminalUiColor'                = [PsterminalUiColor]
        'PsterminalUiColorDepth'           = [PsterminalUiColorDepth]
        'PsterminalUiColorKind'            = [PsterminalUiColorKind]
        'PsterminalUiColumn'               = [PsterminalUiColumn]
        'PsterminalUiCompletedFrame'       = [PsterminalUiCompletedFrame]
        'PsterminalUiConsoleBackend'       = [PsterminalUiConsoleBackend]
        'PsterminalUiConstraint'           = [PsterminalUiConstraint]
        'PsterminalUiConstraintKind'       = [PsterminalUiConstraintKind]
        'PsterminalUiContainer'            = [PsterminalUiContainer]
        'PsterminalUiDiagnosticLevel'      = [PsterminalUiDiagnosticLevel]
        'PsterminalUiDialog'               = [PsterminalUiDialog]
        'PsterminalUiDiffUpdate'           = [PsterminalUiDiffUpdate]
        'PsterminalUiDirection'            = [PsterminalUiDirection]
        'PsterminalUiDropdown'             = [PsterminalUiDropdown]
        'PsterminalUiDropdownState'        = [PsterminalUiDropdownState]
        'PsterminalUiEvent'                = [PsterminalUiEvent]
        'PsterminalUiEventKind'            = [PsterminalUiEventKind]
        'PsterminalUiFlex'                 = [PsterminalUiFlex]
        'PsterminalUiFlexContainer'        = [PsterminalUiFlexContainer]
        'PsterminalUiFocusManager'         = [PsterminalUiFocusManager]
        'PsterminalUiFrame'                = [PsterminalUiFrame]
        'PsterminalUiGauge'                = [PsterminalUiGauge]
        'PsterminalUiGrid'                 = [PsterminalUiGrid]
        'PsterminalUiGridItem'             = [PsterminalUiGridItem]
        'PsterminalUiHighlightSpacing'     = [PsterminalUiHighlightSpacing]
        'PsterminalUiInputReader'          = [PsterminalUiInputReader]
        'PsterminalUiKey'                  = [PsterminalUiKey]
        'PsterminalUiKeyBinding'           = [PsterminalUiKeyBinding]
        'PsterminalUiKeyEvent'             = [PsterminalUiKeyEvent]
        'PsterminalUiKeyMap'               = [PsterminalUiKeyMap]
        'PsterminalUiKeyModifiers'         = [PsterminalUiKeyModifiers]
        'PsterminalUiLayout'               = [PsterminalUiLayout]
        'PsterminalUiLayoutSolution'       = [PsterminalUiLayoutSolution]
        'PsterminalUiLine'                 = [PsterminalUiLine]
        'PsterminalUiList'                 = [PsterminalUiList]
        'PsterminalUiListDirection'        = [PsterminalUiListDirection]
        'PsterminalUiListItem'             = [PsterminalUiListItem]
        'PsterminalUiListState'            = [PsterminalUiListState]
        'PsterminalUiMargin'               = [PsterminalUiMargin]
        'PsterminalUiMenu'                 = [PsterminalUiMenu]
        'PsterminalUiMenuItem'             = [PsterminalUiMenuItem]
        'PsterminalUiMergeStrategy'        = [PsterminalUiMergeStrategy]
        'PsterminalUiModal'                = [PsterminalUiModal]
        'PsterminalUiModifier'             = [PsterminalUiModifier]
        'PsterminalUiMouseAction'          = [PsterminalUiMouseAction]
        'PsterminalUiMouseButton'          = [PsterminalUiMouseButton]
        'PsterminalUiMouseEvent'           = [PsterminalUiMouseEvent]
        'PsterminalUiNotificationItem'     = [PsterminalUiNotificationItem]
        'PsterminalUiNotificationStack'    = [PsterminalUiNotificationStack]
        'PsterminalUiOrientation'          = [PsterminalUiOrientation]
        'PsterminalUiPadding'              = [PsterminalUiPadding]
        'PsterminalUiPanel'                = [PsterminalUiPanel]
        'PsterminalUiParagraph'            = [PsterminalUiParagraph]
        'PsterminalUiPasteEvent'           = [PsterminalUiPasteEvent]
        'PsterminalUiPopup'                = [PsterminalUiPopup]
        'PsterminalUiPosition'             = [PsterminalUiPosition]
        'PsterminalUiProgressBar'          = [PsterminalUiProgressBar]
        'PsterminalUiRadioGroup'           = [PsterminalUiRadioGroup]
        'PsterminalUiRect'                 = [PsterminalUiRect]
        'PsterminalUiResizeEvent'          = [PsterminalUiResizeEvent]
        'PsterminalUiRow'                  = [PsterminalUiRow]
        'PsterminalUiScrollbar'            = [PsterminalUiScrollbar]
        'PsterminalUiScrollbarOrientation' = [PsterminalUiScrollbarOrientation]
        'PsterminalUiScrollbarState'       = [PsterminalUiScrollbarState]
        'PsterminalUiSelect'               = [PsterminalUiSelect]
        'PsterminalUiSeparator'            = [PsterminalUiSeparator]
        'PsterminalUiSize'                 = [PsterminalUiSize]
        'PsterminalUiSpacer'               = [PsterminalUiSpacer]
        'PsterminalUiSpacing'              = [PsterminalUiSpacing]
        'PsterminalUiSpan'                 = [PsterminalUiSpan]
        'PsterminalUiSparkline'            = [PsterminalUiSparkline]
        'PsterminalUiSpinner'              = [PsterminalUiSpinner]
        'PsterminalUiSpinnerStyle'         = [PsterminalUiSpinnerStyle]
        'PsterminalUiStack'                = [PsterminalUiStack]
        'PsterminalUiStatus'               = [PsterminalUiStatus]
        'PsterminalUiStatusLevel'          = [PsterminalUiStatusLevel]
        'PsterminalUiStyle'                = [PsterminalUiStyle]
        'PsterminalUiStyledGrapheme'       = [PsterminalUiStyledGrapheme]
        'PsterminalUiSymbols'              = [PsterminalUiSymbols]
        'PsterminalUiTable'                = [PsterminalUiTable]
        'PsterminalUiTableCell'            = [PsterminalUiTableCell]
        'PsterminalUiTableRow'             = [PsterminalUiTableRow]
        'PsterminalUiTableState'           = [PsterminalUiTableState]
        'PsterminalUiTabs'                 = [PsterminalUiTabs]
        'PsterminalUiTerminal'             = [PsterminalUiTerminal]
        'PsterminalUiTerminalCapabilities' = [PsterminalUiTerminalCapabilities]
        'PsterminalUiTestBackend'          = [PsterminalUiTestBackend]
        'PsterminalUiText'                 = [PsterminalUiText]
        'PsterminalUiTextArea'             = [PsterminalUiTextArea]
        'PsterminalUiTextAreaState'        = [PsterminalUiTextAreaState]
        'PsterminalUiTextInput'            = [PsterminalUiTextInput]
        'PsterminalUiTextInputState'       = [PsterminalUiTextInputState]
        'PsterminalUiTextReflow'           = [PsterminalUiTextReflow]
        'PsterminalUiTextWidget'           = [PsterminalUiTextWidget]
        'PsterminalUiTheme'                = [PsterminalUiTheme]
        'PsterminalUiTickEvent'            = [PsterminalUiTickEvent]
        'PsterminalUiTitlePosition'        = [PsterminalUiTitlePosition]
        'PsterminalUiTooltip'              = [PsterminalUiTooltip]
        'PsterminalUiTooltipPlacement'     = [PsterminalUiTooltipPlacement]
        'PsterminalUiUnicode'              = [PsterminalUiUnicode]
        'PsterminalUiVerticalAlignment'    = [PsterminalUiVerticalAlignment]
        'PsterminalUiViewport'             = [PsterminalUiViewport]
        'PsterminalUiViewportMode'         = [PsterminalUiViewportMode]
        'PsterminalUiViewportState'        = [PsterminalUiViewportState]
        'PsterminalUiVtInputParser'        = [PsterminalUiVtInputParser]
        'PsterminalUiWidget'               = [PsterminalUiWidget]
        'PsterminalUiWidgetHelper'         = [PsterminalUiWidgetHelper]
    }

    $script:PSTerminalUIRegisteredTypeNames.Clear()
    foreach ($entry in $types.GetEnumerator()) {
        $null = $ta::Remove($entry.Key)
        $ta::Add($entry.Key, $entry.Value)
        $script:PSTerminalUIRegisteredTypeNames.Add($entry.Key)
    }
}

function Unregister-PSTerminalUITypeAccelerator {
    [CmdletBinding()]
    param()

    $ta = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
    if ($null -eq $ta) { return }
    foreach ($name in @($script:PSTerminalUIRegisteredTypeNames)) {
        $null = $ta::Remove($name)
    }
    $script:PSTerminalUIRegisteredTypeNames.Clear()
}

Register-PSTerminalUITypeAccelerator
