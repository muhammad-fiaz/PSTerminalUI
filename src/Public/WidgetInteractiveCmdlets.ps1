# Public cmdlets for Interactive Widgets

function New-PSTUIButton {
    <#
    .SYNOPSIS
        Creates a focusable Button widget.
    .DESCRIPTION
        Renders an interactive button supporting focus styling, keyboard Enter/Space activation,
        mouse click events, and an OnClick callback.
    .PARAMETER Label
        Button display text.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Focused
        Whether the button currently has focus.
    .PARAMETER Disabled
        Disables button interaction.
    .PARAMETER OnClick
        Callback invoked when clicked or activated.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Style
        Normal button style.
    .PARAMETER FocusedStyle
        Focused button style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiButton
    .EXAMPLE
        New-PSTUIButton -Label 'Save' -OnClick { param($btn, $ctx) $ctx.Saved = $true }
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiButton])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Label,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [switch]$Disabled,

        [Parameter()]
        [scriptblock]$OnClick,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [PstuiStyle]$FocusedStyle
    )

    $b = [PstuiButton]::new($Label)
    $b.Id = $Id
    $b.Focused = [bool]$Focused
    $b.Disabled = [bool]$Disabled
    $b.OnClick = $OnClick
    $b.Block = $Block
    if ($null -ne $Style) { $b.Style = $Style }
    if ($null -ne $FocusedStyle) { $b.FocusedStyle = $FocusedStyle }
    return $b
}

function New-PSTUIInput {
    <#
    .SYNOPSIS
        Creates a single-line TextInput widget.
    .DESCRIPTION
        Provides a grapheme-aware text box with horizontal scrolling, placeholder text, optional password masking,
        validation callback, and hardware cursor positioning.
    .PARAMETER Text
        Initial input value (creates an internal PstuiTextInputState when State is omitted).
    .PARAMETER State
        External PstuiTextInputState instance for persistence across frames.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Placeholder
        Hint text displayed when empty.
    .PARAMETER MaskChar
        Optional masking character (e.g. '*') for sensitive input.
    .PARAMETER Focused
        Whether the input currently has focus.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER Validator
        Optional scriptblock receiving the input string; return error message string or $false if invalid.
    .PARAMETER OnChange
        Callback invoked when text changes.
    .PARAMETER OnSubmit
        Callback invoked on Enter key press.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTextInput
    .EXAMPLE
        New-PSTUIInput -Placeholder 'Enter your name...' -Block (New-PSTUIBlock -Title 'Name')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTextInput])]
    param(
        [Parameter(Position = 0)]
        [string]$Text = '',

        [Parameter()]
        [PstuiTextInputState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [string]$Placeholder = '',

        [Parameter()]
        [string]$MaskChar = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [scriptblock]$Validator,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [scriptblock]$OnSubmit,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $w = [PstuiTextInput]::new()
    $w.State = if ($null -ne $State) { $State } else { [PstuiTextInputState]::new($Text) }
    $w.Id = $Id
    $w.Placeholder = $Placeholder
    $w.MaskChar = $MaskChar
    $w.Focused = [bool]$Focused
    $w.Block = $Block
    $w.Validator = $Validator
    $w.OnChange = $OnChange
    $w.OnSubmit = $OnSubmit
    if ($null -ne $Style) { $w.Style = $Style }
    return $w
}

function New-PSTUITextArea {
    <#
    .SYNOPSIS
        Creates a multi-line TextArea editor widget.
    .DESCRIPTION
        Supports multi-line editing, line numbers, scrolling, cursor movement, and grapheme-safe Unicode editing.
    .PARAMETER Text
        Initial multi-line text when State is not provided.
    .PARAMETER State
        External PstuiTextAreaState instance.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER ShowLineNumbers
        Displays a line-number gutter on the left.
    .PARAMETER Focused
        Whether the text area has focus.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER OnChange
        Callback invoked when content changes.
    .PARAMETER Style
        Base editor style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTextArea
    .EXAMPLE
        New-PSTUITextArea -ShowLineNumbers -Block (New-PSTUIBlock -Title 'Notes')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTextArea])]
    param(
        [Parameter(Position = 0)]
        [string]$Text = '',

        [Parameter()]
        [PstuiTextAreaState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$ShowLineNumbers,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $ta = [PstuiTextArea]::new()
    $ta.State = if ($null -ne $State) { $State } else { [PstuiTextAreaState]::new($Text) }
    $ta.Id = $Id
    $ta.ShowLineNumbers = [bool]$ShowLineNumbers
    $ta.Focused = [bool]$Focused
    $ta.Block = $Block
    $ta.OnChange = $OnChange
    if ($null -ne $Style) { $ta.Style = $Style }
    return $ta
}

function New-PSTUICheckbox {
    <#
    .SYNOPSIS
        Creates an interactive Checkbox toggle widget.
    .DESCRIPTION
        Displays a toggleable [x]/[ ] or Unicode [✓]/[ ] checkbox with label and OnChange callback.
    .PARAMETER Label
        Checkbox label text.
    .PARAMETER Checked
        Initial checked state.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Focused
        Whether the checkbox has focus.
    .PARAMETER OnChange
        Callback invoked when toggled.
    .PARAMETER Ascii
        Uses ASCII '[x]' instead of Unicode '[✓]'.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiCheckbox
    .EXAMPLE
        New-PSTUICheckbox -Label 'Enable telemetry' -Checked
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiCheckbox])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Label,

        [Parameter()]
        [switch]$Checked,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $cb = [PstuiCheckbox]::new($Label, [bool]$Checked)
    $cb.Id = $Id
    $cb.Focused = [bool]$Focused
    $cb.OnChange = $OnChange
    $cb.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $cb.Style = $Style }
    return $cb
}

function New-PSTUIRadio {
    <#
    .SYNOPSIS
        Creates a RadioGroup selection widget.
    .DESCRIPTION
        Displays mutually exclusive radio options in vertical or horizontal orientation.
    .PARAMETER Options
        Array of option labels.
    .PARAMETER SelectedIndex
        Initial selected index.
    .PARAMETER Orientation
        Vertical or Horizontal layout.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Focused
        Whether the radio group has focus.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER OnChange
        Callback invoked when selection changes.
    .PARAMETER Ascii
        Uses ASCII '(*)' marker instead of '(●)'.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiRadioGroup
    .EXAMPLE
        New-PSTUIRadio -Options @('Fast', 'Balanced', 'Thorough') -SelectedIndex 1
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiRadioGroup])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Options,

        [Parameter()]
        [ValidateRange(0, 10000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [PstuiOrientation]$Orientation = [PstuiOrientation]::Vertical,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $rg = [PstuiRadioGroup]::new($Options)
    $rg.SelectedIndex = $SelectedIndex
    $rg.Orientation = $Orientation
    $rg.Id = $Id
    $rg.Focused = [bool]$Focused
    $rg.Block = $Block
    $rg.OnChange = $OnChange
    $rg.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $rg.Style = $Style }
    return $rg
}

function New-PSTUISelect {
    <#
    .SYNOPSIS
        Creates an inline Select option cycler widget.
    .DESCRIPTION
        Displays the current option as `< Option >` and cycles options with Left/Right/Space/Enter.
    .PARAMETER Options
        Option values.
    .PARAMETER SelectedIndex
        Initial selected index.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER OnChange
        Callback invoked when selection changes.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiSelect
    .EXAMPLE
        New-PSTUISelect -Options @('Dark', 'Light', 'HighContrast')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiSelect])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Options,

        [Parameter()]
        [ValidateRange(0, 10000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $sel = [PstuiSelect]::new($Options)
    $sel.SelectedIndex = $SelectedIndex
    $sel.Id = $Id
    $sel.Focused = [bool]$Focused
    $sel.OnChange = $OnChange
    if ($null -ne $Style) { $sel.Style = $Style }
    return $sel
}

function New-PSTUIDropdown {
    <#
    .SYNOPSIS
        Creates an expandable Dropdown selector widget.
    .DESCRIPTION
        Renders a collapsed selection trigger that expands a scrollable floating menu when activated.
    .PARAMETER Options
        Selectable option strings.
    .PARAMETER State
        Optional external PstuiDropdownState.
    .PARAMETER Placeholder
        Placeholder when no item is selected.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER MaxMenuHeight
        Maximum visible items in the open dropdown popup.
    .PARAMETER OnChange
        Callback invoked on selection confirmation.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiDropdown
    .EXAMPLE
        New-PSTUIDropdown -Options @('us-east-1', 'eu-west-1', 'ap-south-1')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiDropdown])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Options,

        [Parameter()]
        [PstuiDropdownState]$State,

        [Parameter()]
        [string]$Placeholder = 'Select...',

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [ValidateRange(1, 50)]
        [int]$MaxMenuHeight = 6,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $dd = [PstuiDropdown]::new($Options)
    if ($null -ne $State) { $dd.State = $State }
    $dd.Placeholder = $Placeholder
    $dd.Id = $Id
    $dd.Focused = [bool]$Focused
    $dd.MaxMenuHeight = $MaxMenuHeight
    $dd.OnChange = $OnChange
    if ($null -ne $Style) { $dd.Style = $Style }
    return $dd
}

function New-PSTUIList {
    <#
    .SYNOPSIS
        Creates a scrollable List widget.
    .DESCRIPTION
        Displays selectable items with automatic viewport scrolling, highlight styling,
        highlight symbols, optional Block framing, and keyboard/mouse navigation.
    .PARAMETER Items
        Array of strings, PstuiText, or PstuiListItem entries.
    .PARAMETER State
        External PstuiListState for tracking selection and scroll offset.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER HighlightStyle
        Style applied to the selected item.
    .PARAMETER HighlightSymbol
        Prefix symbol rendered on the selected item.
    .PARAMETER Direction
        TopToBottom or BottomToTop rendering order.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER OnSelect
        Callback invoked when an item is activated.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiList
    .EXAMPLE
        New-PSTUIList -Items @('Item A', 'Item B', 'Item C') -Block (New-PSTUIBlock -Title 'Items')
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiList])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Items = @(),

        [Parameter()]
        [PstuiListState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$HighlightStyle,

        [Parameter()]
        [string]$HighlightSymbol = '> ',

        [Parameter()]
        [PstuiListDirection]$Direction = [PstuiListDirection]::TopToBottom,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $list = [PstuiList]::new($Items)
    if ($null -ne $State) { $list.State = $State }
    $list.Id = $Id
    $list.Block = $Block
    if ($null -ne $HighlightStyle) { $list.HighlightStyle = $HighlightStyle }
    $list.HighlightSymbol = $HighlightSymbol
    $list.Direction = $Direction
    $list.Focused = [bool]$Focused
    $list.OnSelect = $OnSelect
    if ($null -ne $Style) { $list.Style = $Style }
    return $list
}

function New-PSTUITable {
    <#
    .SYNOPSIS
        Creates a multi-column Table widget with headers, footers, constraints, and selection state.
    .DESCRIPTION
        Renders tabular data with constraint-based column widths, optional header/footer rows,
        row/column/cell highlight styles, and vertical scrolling via PstuiTableState.
    .PARAMETER Rows
        Array of PstuiTableRow objects or array-of-arrays representing cell values.
    .PARAMETER Header
        Optional header row (string[] or PstuiTableRow).
    .PARAMETER Footer
        Optional footer row (string[] or PstuiTableRow).
    .PARAMETER Widths
        Column width constraints.
    .PARAMETER ColumnSpacing
        Horizontal spacing between columns.
    .PARAMETER State
        External PstuiTableState.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER RowHighlightStyle
        Style applied to the selected row.
    .PARAMETER HighlightSymbol
        Prefix symbol rendered for the selected row.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER OnSelect
        Callback invoked when pressing Enter on a selected row.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTable
    .EXAMPLE
        New-PSTUITable -Header @('Name', 'Status') -Rows @(@('Worker-1', 'Running'), @('Worker-2', 'Idle'))
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiTable])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Rows = @(),

        [Parameter()]
        [object]$Header,

        [Parameter()]
        [object]$Footer,

        [Parameter()]
        [PstuiConstraint[]]$Widths,

        [Parameter()]
        [ValidateRange(0, 50)]
        [int]$ColumnSpacing = 1,

        [Parameter()]
        [PstuiTableState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$RowHighlightStyle,

        [Parameter()]
        [string]$HighlightSymbol = '> ',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $tbl = [PstuiTable]::new()
    if ($null -ne $State) { $tbl.State = $State }
    $tbl.Id = $Id
    $tbl.Block = $Block
    $tbl.ColumnSpacing = $ColumnSpacing
    $tbl.HighlightSymbol = $HighlightSymbol
    $tbl.Focused = [bool]$Focused
    $tbl.OnSelect = $OnSelect
    if ($null -ne $Widths) { $tbl.Widths = $Widths }
    if ($null -ne $RowHighlightStyle) { $tbl.RowHighlightStyle = $RowHighlightStyle }
    if ($null -ne $Style) { $tbl.Style = $Style }

    if ($null -ne $Header) {
        $tbl.Header = if ($Header -is [PstuiTableRow]) { $Header } else { [PstuiTableRow]::new([object[]]$Header) }
    }
    if ($null -ne $Footer) {
        $tbl.Footer = if ($Footer -is [PstuiTableRow]) { $Footer } else { [PstuiTableRow]::new([object[]]$Footer) }
    }
    foreach ($r in $Rows) {
        if ($r -is [PstuiTableRow]) { $tbl.Rows.Add($r) }
        else { $tbl.Rows.Add([PstuiTableRow]::new([object[]]$r)) }
    }
    return $tbl
}

function New-PSTUITabs {
    <#
    .SYNOPSIS
        Creates a horizontal Tabs navigation bar widget.
    .DESCRIPTION
        Displays selectable tab titles separated by a customizable divider and padding.
    .PARAMETER Titles
        Tab title strings or PstuiLine objects.
    .PARAMETER SelectedIndex
        Currently selected tab index.
    .PARAMETER Divider
        Divider string rendered between tabs.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER HighlightStyle
        Style applied to the active tab.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER OnChange
        Callback invoked when the selected tab changes.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiTabs
    .EXAMPLE
        New-PSTUITabs -Titles @('Overview', 'Logs', 'Settings') -SelectedIndex 0
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '', Justification = 'Tabs is the standard terminal UI widget name.')]
    [CmdletBinding()]
    [OutputType([PstuiTabs])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object[]]$Titles,

        [Parameter()]
        [ValidateRange(0, 1000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [string]$Divider = '|',

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$HighlightStyle,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $t = [PstuiTabs]::new($Titles)
    $t.SelectedIndex = $SelectedIndex
    $t.Divider = $Divider
    $t.Id = $Id
    $t.Block = $Block
    if ($null -ne $HighlightStyle) { $t.HighlightStyle = $HighlightStyle }
    $t.Focused = [bool]$Focused
    $t.OnChange = $OnChange
    if ($null -ne $Style) { $t.Style = $Style }
    return $t
}

function New-PSTUIMenu {
    <#
    .SYNOPSIS
        Creates an interactive vertical or horizontal Menu widget.
    .DESCRIPTION
        Displays selectable menu entries with optional shortcut labels, separators, disabled entries,
        and action callbacks.
    .PARAMETER Items
        Array of strings, hashtables (@{ Label='...'; Shortcut='...'; Action={...}; Disabled=$false; Separator=$false }), or PstuiMenuItem objects.
    .PARAMETER Orientation
        Vertical or Horizontal menu layout.
    .PARAMETER SelectedIndex
        Initial selected index.
    .PARAMETER Id
        Optional focus identifier.
    .PARAMETER Block
        Optional framing block.
    .PARAMETER HighlightStyle
        Style applied to the highlighted item.
    .PARAMETER Focused
        Whether focused.
    .PARAMETER OnSelect
        Callback invoked when an item is activated.
    .PARAMETER Style
        Base style.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiMenu
    .EXAMPLE
        New-PSTUIMenu -Items @(@{ Label='New File'; Shortcut='Ctrl+N' }, @{ Separator=$true }, @{ Label='Exit'; Shortcut='q' })
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiMenu])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object[]]$Items,

        [Parameter()]
        [PstuiOrientation]$Orientation = [PstuiOrientation]::Vertical,

        [Parameter()]
        [ValidateRange(0, 10000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PstuiBlock]$Block,

        [Parameter()]
        [PstuiStyle]$HighlightStyle,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PstuiStyle]$Style
    )

    $resolved = [System.Collections.Generic.List[PstuiMenuItem]]::new()
    foreach ($item in $Items) {
        if ($item -is [PstuiMenuItem]) {
            $resolved.Add($item)
        }
        elseif ($item -is [hashtable]) {
            if ($item.ContainsKey('Separator') -and $item['Separator']) {
                $resolved.Add([PstuiMenuItem]::Separator())
            }
            else {
                $lbl = if ($item.ContainsKey('Label')) { [string]$item['Label'] } else { '' }
                $sc = if ($item.ContainsKey('Shortcut')) { [string]$item['Shortcut'] } else { '' }
                $act = if ($item.ContainsKey('Action')) { $item['Action'] } else { $null }
                $mi = [PstuiMenuItem]::new($lbl, $sc, $act)
                if ($item.ContainsKey('Disabled') -and $item['Disabled']) { $mi.Disabled = $true }
                $resolved.Add($mi)
            }
        }
        else {
            $resolved.Add([PstuiMenuItem]::new([string]$item, '', $null))
        }
    }

    $m = [PstuiMenu]::new($resolved.ToArray())
    $m.Orientation = $Orientation
    $m.SelectedIndex = $SelectedIndex
    $m.Id = $Id
    $m.Block = $Block
    if ($null -ne $HighlightStyle) { $m.HighlightStyle = $HighlightStyle }
    $m.Focused = [bool]$Focused
    $m.OnSelect = $OnSelect
    if ($null -ne $Style) { $m.Style = $Style }
    return $m
}
