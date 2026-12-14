# Public TypeAccelerator registration so all PSTUI classes and enums resolve seamlessly via Import-Module

$script:PSTUIRegisteredTypeNames = [System.Collections.Generic.List[string]]::new()

function Register-PSTUITypeAccelerator {
    [CmdletBinding()]
    param()

    $ta = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
    if ($null -eq $ta) { return }

    $types = [ordered]@{
        'PstuiAlignment'            = [PstuiAlignment]
        'PstuiAnsiProtocol'         = [PstuiAnsiProtocol]
        'PstuiApplication'          = [PstuiApplication]
        'PstuiBackend'              = [PstuiBackend]
        'PstuiBadge'                = [PstuiBadge]
        'PstuiBarChart'             = [PstuiBarChart]
        'PstuiBarItem'              = [PstuiBarItem]
        'PstuiBlock'                = [PstuiBlock]
        'PstuiBorders'              = [PstuiBorders]
        'PstuiBorderSet'            = [PstuiBorderSet]
        'PstuiBorderType'           = [PstuiBorderType]
        'PstuiBreadcrumb'           = [PstuiBreadcrumb]
        'PstuiBuffer'               = [PstuiBuffer]
        'PstuiButton'               = [PstuiButton]
        'PstuiCell'                 = [PstuiCell]
        'PstuiCellDiffOption'       = [PstuiCellDiffOption]
        'PstuiChart'                = [PstuiChart]
        'PstuiChartDataset'         = [PstuiChartDataset]
        'PstuiChartGraphType'       = [PstuiChartGraphType]
        'PstuiChartMarker'          = [PstuiChartMarker]
        'PstuiCheckbox'             = [PstuiCheckbox]
        'PstuiClear'                = [PstuiClear]
        'PstuiClearType'            = [PstuiClearType]
        'PstuiColor'                = [PstuiColor]
        'PstuiColorDepth'           = [PstuiColorDepth]
        'PstuiColorKind'            = [PstuiColorKind]
        'PstuiColumn'               = [PstuiColumn]
        'PstuiCompletedFrame'       = [PstuiCompletedFrame]
        'PstuiConsoleBackend'       = [PstuiConsoleBackend]
        'PstuiConstraint'           = [PstuiConstraint]
        'PstuiConstraintKind'       = [PstuiConstraintKind]
        'PstuiContainer'            = [PstuiContainer]
        'PstuiDiagnosticLevel'      = [PstuiDiagnosticLevel]
        'PstuiDialog'               = [PstuiDialog]
        'PstuiDiffUpdate'           = [PstuiDiffUpdate]
        'PstuiDirection'            = [PstuiDirection]
        'PstuiDropdown'             = [PstuiDropdown]
        'PstuiDropdownState'        = [PstuiDropdownState]
        'PstuiEvent'                = [PstuiEvent]
        'PstuiEventKind'            = [PstuiEventKind]
        'PstuiFlex'                 = [PstuiFlex]
        'PstuiFlexContainer'        = [PstuiFlexContainer]
        'PstuiFocusManager'         = [PstuiFocusManager]
        'PstuiFrame'                = [PstuiFrame]
        'PstuiGauge'                = [PstuiGauge]
        'PstuiGrid'                 = [PstuiGrid]
        'PstuiGridItem'             = [PstuiGridItem]
        'PstuiHighlightSpacing'     = [PstuiHighlightSpacing]
        'PstuiInputReader'          = [PstuiInputReader]
        'PstuiKey'                  = [PstuiKey]
        'PstuiKeyBinding'           = [PstuiKeyBinding]
        'PstuiKeyEvent'             = [PstuiKeyEvent]
        'PstuiKeyMap'               = [PstuiKeyMap]
        'PstuiKeyModifiers'         = [PstuiKeyModifiers]
        'PstuiLayout'               = [PstuiLayout]
        'PstuiLayoutSolution'       = [PstuiLayoutSolution]
        'PstuiLine'                 = [PstuiLine]
        'PstuiList'                 = [PstuiList]
        'PstuiListDirection'        = [PstuiListDirection]
        'PstuiListItem'             = [PstuiListItem]
        'PstuiListState'            = [PstuiListState]
        'PstuiMargin'               = [PstuiMargin]
        'PstuiMenu'                 = [PstuiMenu]
        'PstuiMenuItem'             = [PstuiMenuItem]
        'PstuiMergeStrategy'        = [PstuiMergeStrategy]
        'PstuiModal'                = [PstuiModal]
        'PstuiModifier'             = [PstuiModifier]
        'PstuiMouseAction'          = [PstuiMouseAction]
        'PstuiMouseButton'          = [PstuiMouseButton]
        'PstuiMouseEvent'           = [PstuiMouseEvent]
        'PstuiNotificationItem'     = [PstuiNotificationItem]
        'PstuiNotificationStack'    = [PstuiNotificationStack]
        'PstuiOrientation'          = [PstuiOrientation]
        'PstuiPadding'              = [PstuiPadding]
        'PstuiPanel'                = [PstuiPanel]
        'PstuiParagraph'            = [PstuiParagraph]
        'PstuiPasteEvent'           = [PstuiPasteEvent]
        'PstuiPopup'                = [PstuiPopup]
        'PstuiPosition'             = [PstuiPosition]
        'PstuiProgressBar'          = [PstuiProgressBar]
        'PstuiRadioGroup'           = [PstuiRadioGroup]
        'PstuiRect'                 = [PstuiRect]
        'PstuiResizeEvent'          = [PstuiResizeEvent]
        'PstuiRow'                  = [PstuiRow]
        'PstuiScrollbar'            = [PstuiScrollbar]
        'PstuiScrollbarOrientation' = [PstuiScrollbarOrientation]
        'PstuiScrollbarState'       = [PstuiScrollbarState]
        'PstuiSelect'               = [PstuiSelect]
        'PstuiSeparator'            = [PstuiSeparator]
        'PstuiSize'                 = [PstuiSize]
        'PstuiSpacer'               = [PstuiSpacer]
        'PstuiSpacing'              = [PstuiSpacing]
        'PstuiSpan'                 = [PstuiSpan]
        'PstuiSparkline'            = [PstuiSparkline]
        'PstuiSpinner'              = [PstuiSpinner]
        'PstuiSpinnerStyle'         = [PstuiSpinnerStyle]
        'PstuiStack'                = [PstuiStack]
        'PstuiStatus'               = [PstuiStatus]
        'PstuiStatusLevel'          = [PstuiStatusLevel]
        'PstuiStyle'                = [PstuiStyle]
        'PstuiStyledGrapheme'       = [PstuiStyledGrapheme]
        'PstuiSymbols'              = [PstuiSymbols]
        'PstuiTable'                = [PstuiTable]
        'PstuiTableCell'            = [PstuiTableCell]
        'PstuiTableRow'             = [PstuiTableRow]
        'PstuiTableState'           = [PstuiTableState]
        'PstuiTabs'                 = [PstuiTabs]
        'PstuiTerminal'             = [PstuiTerminal]
        'PstuiTerminalCapabilities' = [PstuiTerminalCapabilities]
        'PstuiTestBackend'          = [PstuiTestBackend]
        'PstuiText'                 = [PstuiText]
        'PstuiTextArea'             = [PstuiTextArea]
        'PstuiTextAreaState'        = [PstuiTextAreaState]
        'PstuiTextInput'            = [PstuiTextInput]
        'PstuiTextInputState'       = [PstuiTextInputState]
        'PstuiTextReflow'           = [PstuiTextReflow]
        'PstuiTextWidget'           = [PstuiTextWidget]
        'PstuiTheme'                = [PstuiTheme]
        'PstuiTickEvent'            = [PstuiTickEvent]
        'PstuiTitlePosition'        = [PstuiTitlePosition]
        'PstuiTooltip'              = [PstuiTooltip]
        'PstuiTooltipPlacement'     = [PstuiTooltipPlacement]
        'PstuiUnicode'              = [PstuiUnicode]
        'PstuiVerticalAlignment'    = [PstuiVerticalAlignment]
        'PstuiViewport'             = [PstuiViewport]
        'PstuiViewportMode'         = [PstuiViewportMode]
        'PstuiViewportState'        = [PstuiViewportState]
        'PstuiVtInputParser'        = [PstuiVtInputParser]
        'PstuiWidget'               = [PstuiWidget]
        'PstuiWidgetHelper'         = [PstuiWidgetHelper]
    }

    $script:PSTUIRegisteredTypeNames.Clear()
    foreach ($entry in $types.GetEnumerator()) {
        $null = $ta::Remove($entry.Key)
        $ta::Add($entry.Key, $entry.Value)
        $script:PSTUIRegisteredTypeNames.Add($entry.Key)
    }
}

function Unregister-PSTUITypeAccelerator {
    [CmdletBinding()]
    param()

    $ta = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
    if ($null -eq $ta) { return }
    foreach ($name in @($script:PSTUIRegisteredTypeNames)) {
        $null = $ta::Remove($name)
    }
    $script:PSTUIRegisteredTypeNames.Clear()
}

Register-PSTUITypeAccelerator
