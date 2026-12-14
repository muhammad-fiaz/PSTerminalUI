# Public cmdlets for Interactive Widgets

function New-PSTerminalUIButton {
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
        PsterminalUiButton
    .EXAMPLE
        New-PSTerminalUIButton -Label 'Save' -OnClick { param($btn, $ctx) $ctx.Saved = $true }
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiButton])]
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
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [PsterminalUiStyle]$FocusedStyle
    )

    $b = [PsterminalUiButton]::new($Label)
    $b.Id = $Id
    $b.Focused = [bool]$Focused
    $b.Disabled = [bool]$Disabled
    $b.OnClick = $OnClick
    $b.Block = $Block
    if ($null -ne $Style) { $b.Style = $Style }
    if ($null -ne $FocusedStyle) { $b.FocusedStyle = $FocusedStyle }
    return $b
}

function New-PSTerminalUIInput {
    <#
    .SYNOPSIS
        Creates a single-line TextInput widget.
    .DESCRIPTION
        Provides a grapheme-aware text box with horizontal scrolling, placeholder text, optional password masking,
        validation callback, and hardware cursor positioning.
    .PARAMETER Text
        Initial input value (creates an internal PsterminalUiTextInputState when State is omitted).
    .PARAMETER State
        External PsterminalUiTextInputState instance for persistence across frames.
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
        PsterminalUiTextInput
    .EXAMPLE
        New-PSTerminalUIInput -Placeholder 'Enter your name...' -Block (New-PSTerminalUIBlock -Title 'Name')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTextInput])]
    param(
        [Parameter(Position = 0)]
        [string]$Text = '',

        [Parameter()]
        [PsterminalUiTextInputState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [string]$Placeholder = '',

        [Parameter()]
        [string]$MaskChar = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [scriptblock]$Validator,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [scriptblock]$OnSubmit,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $w = [PsterminalUiTextInput]::new()
    $w.State = if ($null -ne $State) { $State } else { [PsterminalUiTextInputState]::new($Text) }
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

function New-PSTerminalUITextArea {
    <#
    .SYNOPSIS
        Creates a multi-line TextArea editor widget.
    .DESCRIPTION
        Supports multi-line editing, line numbers, scrolling, cursor movement, and grapheme-safe Unicode editing.
    .PARAMETER Text
        Initial multi-line text when State is not provided.
    .PARAMETER State
        External PsterminalUiTextAreaState instance.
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
        PsterminalUiTextArea
    .EXAMPLE
        New-PSTerminalUITextArea -ShowLineNumbers -Block (New-PSTerminalUIBlock -Title 'Notes')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTextArea])]
    param(
        [Parameter(Position = 0)]
        [string]$Text = '',

        [Parameter()]
        [PsterminalUiTextAreaState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$ShowLineNumbers,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $ta = [PsterminalUiTextArea]::new()
    $ta.State = if ($null -ne $State) { $State } else { [PsterminalUiTextAreaState]::new($Text) }
    $ta.Id = $Id
    $ta.ShowLineNumbers = [bool]$ShowLineNumbers
    $ta.Focused = [bool]$Focused
    $ta.Block = $Block
    $ta.OnChange = $OnChange
    if ($null -ne $Style) { $ta.Style = $Style }
    return $ta
}

function New-PSTerminalUICheckbox {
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
        PsterminalUiCheckbox
    .EXAMPLE
        New-PSTerminalUICheckbox -Label 'Enable telemetry' -Checked
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiCheckbox])]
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
        [PsterminalUiStyle]$Style
    )

    $cb = [PsterminalUiCheckbox]::new($Label, [bool]$Checked)
    $cb.Id = $Id
    $cb.Focused = [bool]$Focused
    $cb.OnChange = $OnChange
    $cb.Unicode = -not [bool]$Ascii
    if ($null -ne $Style) { $cb.Style = $Style }
    return $cb
}

function New-PSTerminalUIRadio {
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
        PsterminalUiRadioGroup
    .EXAMPLE
        New-PSTerminalUIRadio -Options @('Fast', 'Balanced', 'Thorough') -SelectedIndex 1
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiRadioGroup])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Options,

        [Parameter()]
        [ValidateRange(0, 10000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [PsterminalUiOrientation]$Orientation = [PsterminalUiOrientation]::Vertical,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [switch]$Ascii,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $rg = [PsterminalUiRadioGroup]::new($Options)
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

function New-PSTerminalUISelect {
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
        PsterminalUiSelect
    .EXAMPLE
        New-PSTerminalUISelect -Options @('Dark', 'Light', 'HighContrast')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSelect])]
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
        [PsterminalUiStyle]$Style
    )

    $sel = [PsterminalUiSelect]::new($Options)
    $sel.SelectedIndex = $SelectedIndex
    $sel.Id = $Id
    $sel.Focused = [bool]$Focused
    $sel.OnChange = $OnChange
    if ($null -ne $Style) { $sel.Style = $Style }
    return $sel
}

function New-PSTerminalUIDropdown {
    <#
    .SYNOPSIS
        Creates an expandable Dropdown selector widget.
    .DESCRIPTION
        Renders a collapsed selection trigger that expands a scrollable floating menu when activated.
    .PARAMETER Options
        Selectable option strings.
    .PARAMETER State
        Optional external PsterminalUiDropdownState.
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
        PsterminalUiDropdown
    .EXAMPLE
        New-PSTerminalUIDropdown -Options @('us-east-1', 'eu-west-1', 'ap-south-1')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiDropdown])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Options,

        [Parameter()]
        [PsterminalUiDropdownState]$State,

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
        [PsterminalUiStyle]$Style
    )

    $dd = [PsterminalUiDropdown]::new($Options)
    if ($null -ne $State) { $dd.State = $State }
    $dd.Placeholder = $Placeholder
    $dd.Id = $Id
    $dd.Focused = [bool]$Focused
    $dd.MaxMenuHeight = $MaxMenuHeight
    $dd.OnChange = $OnChange
    if ($null -ne $Style) { $dd.Style = $Style }
    return $dd
}

function New-PSTerminalUIList {
    <#
    .SYNOPSIS
        Creates a scrollable List widget.
    .DESCRIPTION
        Displays selectable items with automatic viewport scrolling, highlight styling,
        highlight symbols, optional Block framing, and keyboard/mouse navigation.
    .PARAMETER Items
        Array of strings, PsterminalUiText, or PsterminalUiListItem entries.
    .PARAMETER State
        External PsterminalUiListState for tracking selection and scroll offset.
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
        PsterminalUiList
    .EXAMPLE
        New-PSTerminalUIList -Items @('Item A', 'Item B', 'Item C') -Block (New-PSTerminalUIBlock -Title 'Items')
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiList])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Items = @(),

        [Parameter()]
        [PsterminalUiListState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$HighlightStyle,

        [Parameter()]
        [string]$HighlightSymbol = '> ',

        [Parameter()]
        [PsterminalUiListDirection]$Direction = [PsterminalUiListDirection]::TopToBottom,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $list = [PsterminalUiList]::new($Items)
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

function New-PSTerminalUITable {
    <#
    .SYNOPSIS
        Creates a multi-column Table widget with headers, footers, constraints, and selection state.
    .DESCRIPTION
        Renders tabular data with constraint-based column widths, optional header/footer rows,
        row/column/cell highlight styles, and vertical scrolling via PsterminalUiTableState.
    .PARAMETER Rows
        Array of PsterminalUiTableRow objects or array-of-arrays representing cell values.
    .PARAMETER Header
        Optional header row (string[] or PsterminalUiTableRow).
    .PARAMETER Footer
        Optional footer row (string[] or PsterminalUiTableRow).
    .PARAMETER Widths
        Column width constraints.
    .PARAMETER ColumnSpacing
        Horizontal spacing between columns.
    .PARAMETER State
        External PsterminalUiTableState.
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
        PsterminalUiTable
    .EXAMPLE
        New-PSTerminalUITable -Header @('Name', 'Status') -Rows @(@('Worker-1', 'Running'), @('Worker-2', 'Idle'))
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiTable])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Rows = @(),

        [Parameter()]
        [object]$Header,

        [Parameter()]
        [object]$Footer,

        [Parameter()]
        [PsterminalUiConstraint[]]$Widths,

        [Parameter()]
        [ValidateRange(0, 50)]
        [int]$ColumnSpacing = 1,

        [Parameter()]
        [PsterminalUiTableState]$State,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$RowHighlightStyle,

        [Parameter()]
        [string]$HighlightSymbol = '> ',

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $tbl = [PsterminalUiTable]::new()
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
        $tbl.Header = if ($Header -is [PsterminalUiTableRow]) { $Header } else { [PsterminalUiTableRow]::new([object[]]$Header) }
    }
    if ($null -ne $Footer) {
        $tbl.Footer = if ($Footer -is [PsterminalUiTableRow]) { $Footer } else { [PsterminalUiTableRow]::new([object[]]$Footer) }
    }
    foreach ($r in $Rows) {
        if ($r -is [PsterminalUiTableRow]) { $tbl.Rows.Add($r) }
        else { $tbl.Rows.Add([PsterminalUiTableRow]::new([object[]]$r)) }
    }
    return $tbl
}

function New-PSTerminalUITabs {
    <#
    .SYNOPSIS
        Creates a horizontal Tabs navigation bar widget.
    .DESCRIPTION
        Displays selectable tab titles separated by a customizable divider and padding.
    .PARAMETER Titles
        Tab title strings or PsterminalUiLine objects.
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
        PsterminalUiTabs
    .EXAMPLE
        New-PSTerminalUITabs -Titles @('Overview', 'Logs', 'Settings') -SelectedIndex 0
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '', Justification = 'Tabs is the standard terminal UI widget name.')]
    [CmdletBinding()]
    [OutputType([PsterminalUiTabs])]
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
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$HighlightStyle,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnChange,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $t = [PsterminalUiTabs]::new($Titles)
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

function New-PSTerminalUIMenu {
    <#
    .SYNOPSIS
        Creates an interactive vertical or horizontal Menu widget.
    .DESCRIPTION
        Displays selectable menu entries with optional shortcut labels, separators, disabled entries,
        and action callbacks.
    .PARAMETER Items
        Array of strings, hashtables (@{ Label='...'; Shortcut='...'; Action={...}; Disabled=$false; Separator=$false }), or PsterminalUiMenuItem objects.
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
        PsterminalUiMenu
    .EXAMPLE
        New-PSTerminalUIMenu -Items @(@{ Label='New File'; Shortcut='Ctrl+N' }, @{ Separator=$true }, @{ Label='Exit'; Shortcut='q' })
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/widgets
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiMenu])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [object[]]$Items,

        [Parameter()]
        [PsterminalUiOrientation]$Orientation = [PsterminalUiOrientation]::Vertical,

        [Parameter()]
        [ValidateRange(0, 10000)]
        [int]$SelectedIndex = 0,

        [Parameter()]
        [string]$Id = '',

        [Parameter()]
        [PsterminalUiBlock]$Block,

        [Parameter()]
        [PsterminalUiStyle]$HighlightStyle,

        [Parameter()]
        [switch]$Focused,

        [Parameter()]
        [scriptblock]$OnSelect,

        [Parameter()]
        [PsterminalUiStyle]$Style
    )

    $resolved = [System.Collections.Generic.List[PsterminalUiMenuItem]]::new()
    foreach ($item in $Items) {
        if ($item -is [PsterminalUiMenuItem]) {
            $resolved.Add($item)
        }
        elseif ($item -is [hashtable]) {
            if ($item.ContainsKey('Separator') -and $item['Separator']) {
                $resolved.Add([PsterminalUiMenuItem]::Separator())
            }
            else {
                $lbl = if ($item.ContainsKey('Label')) { [string]$item['Label'] } else { '' }
                $sc = if ($item.ContainsKey('Shortcut')) { [string]$item['Shortcut'] } else { '' }
                $act = if ($item.ContainsKey('Action')) { $item['Action'] } else { $null }
                $mi = [PsterminalUiMenuItem]::new($lbl, $sc, $act)
                if ($item.ContainsKey('Disabled') -and $item['Disabled']) { $mi.Disabled = $true }
                $resolved.Add($mi)
            }
        }
        else {
            $resolved.Add([PsterminalUiMenuItem]::new([string]$item, '', $null))
        }
    }

    $m = [PsterminalUiMenu]::new($resolved.ToArray())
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
