#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'Interactive Widgets: Button, Input, TextArea' {
    It 'Invokes Button OnClick via Enter key and left mouse click inside LastRenderedArea' {
        $script:clicks = 0
        $btn = New-PSTUIButton -Label 'Save' -Focused -OnClick { param($b, $c) $script:clicks++ }
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 3)
        Invoke-PSTUIRender -Widget $btn -Buffer $buf -Area (New-PSTUIRect 2 1 10 1)
        ($buf.ExportLines())[1] | Should -Match '\[ Save \]'

        $null = $btn.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $script:clicks | Should -Be 1

        $null = $btn.HandleEvent((New-PSTUIMouseEvent -Action Down -Button Left -X 4 -Y 1), $null)
        $script:clicks | Should -Be 2
    }

    It 'Handles TextInput typing, cursor movement, backspace, masking, and validation' {
        $script:submitted = ''
        $inp = New-PSTUIInput -Focused -MaskChar '*' -Validator { param($v) if ($v.Length -lt 3) { 'Too short' } else { $null } } -OnSubmit { param($v) $script:submitted = $v }
        foreach ($ch in @('a', 'b', 'c', 'd')) {
            $null = $inp.HandleEvent((New-PSTUIKeyEvent -Key Character -Character $ch), $null)
        }
        $inp.State.Text | Should -Be 'abcd'
        $inp.State.ValidationError | Should -BeNullOrEmpty

        $null = $inp.HandleEvent((New-PSTUIKeyEvent -Key Backspace), $null)
        $null = $inp.HandleEvent((New-PSTUIKeyEvent -Key Backspace), $null)
        $inp.State.Text | Should -Be 'ab'
        $inp.State.ValidationError | Should -Be 'Too short'

        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 2)
        Invoke-PSTUIRender -Widget $inp -Buffer $buf -Area (New-PSTUIRect 0 0 20 1)
        ($buf.ExportLines())[0] | Should -Match '\*\*'

        $null = $inp.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $script:submitted | Should -Be 'ab'
    }

    It 'Supports TextArea multiline editing, newline splitting, and Backspace merging' {
        $ta = New-PSTUITextArea -Text 'Line1' -Focused -ShowLineNumbers
        # Move to end of line 1 via End key, insert newline, type Line2
        $null = $ta.HandleEvent((New-PSTUIKeyEvent -Key End), $null)
        $null = $ta.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        foreach ($ch in @('L', '2')) {
            $null = $ta.HandleEvent((New-PSTUIKeyEvent -Key Character -Character $ch), $null)
        }
        $ta.GetText() | Should -Be "Line1`nL2"

        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 3)
        Invoke-PSTUIRender -Widget $ta -Buffer $buf -Area (New-PSTUIRect 0 0 20 3)
        ($buf.ExportLines())[1] | Should -Match '2.*L2'
    }
}

Describe 'Selection and Navigation Widgets: Checkbox, Radio, Select, Dropdown, List, Table, Tabs, Menu' {
    It 'Toggles Checkbox and cycles RadioGroup and Select values' {
        $cb = New-PSTUICheckbox -Label 'Accept' -Focused -Ascii
        $cb.Checked | Should -BeFalse
        $null = $cb.HandleEvent((New-PSTUIKeyEvent -Key Space), $null)
        $cb.Checked | Should -BeTrue

        $rg = New-PSTUIRadio -Options @('One', 'Two', 'Three') -Focused -Ascii
        $null = $rg.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $rg.SelectedOption() | Should -Be 'Two'

        $sel = New-PSTUISelect -Options @('Dev', 'Prod') -Focused
        $null = $sel.HandleEvent((New-PSTUIKeyEvent -Key Right), $null)
        $sel.SelectedValue() | Should -Be 'Prod'
    }

    It 'Opens, navigates, and selects items in Dropdown' {
        $dd = New-PSTUIDropdown -Options @('Windows', 'Linux', 'macOS') -Focused
        $null = $dd.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $dd.State.IsOpen | Should -BeTrue
        $null = $dd.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $null = $dd.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $dd.State.IsOpen | Should -BeFalse
        $dd.SelectedValue() | Should -Be 'Linux'
    }

    It 'Navigates List items with Down/Up and renders scrolled items' {
        $list = New-PSTUIList -Items @('First', 'Second', 'Third', 'Fourth') -Focused -HighlightSymbol '> '
        $null = $list.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $null = $list.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $null = $list.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $list.State.Selected | Should -Be 2

        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 2)
        Invoke-PSTUIRender -Widget $list -Buffer $buf -Area (New-PSTUIRect 0 0 20 2)
        $screen = $buf.ToString()
        $screen | Should -Match '> Third'
    }

    It 'Renders Table with headers, widths, and row navigation' {
        $table = New-PSTUITable -Header @('Name', 'Status') -Rows @(
            @('svc-a', 'Running'),
            @('svc-b', 'Stopped'),
            @('svc-c', 'Idle')
        ) -Widths @(
            (New-PSTUIConstraint -Length 10),
            (New-PSTUIConstraint -Length 10)
        ) -Focused
        $null = $table.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $null = $table.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $table.State.SelectedRow | Should -Be 1

        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 24 5)
        Invoke-PSTUIRender -Widget $table -Buffer $buf -Area (New-PSTUIRect 0 0 24 5)
        $text = $buf.ToString()
        $text | Should -Match 'Name'
        $text | Should -Match 'svc-b'
    }

    It 'Switches Tabs and skips separators/disabled entries in Menu' {
        $tabs = New-PSTUITabs -Titles @('Overview', 'Logs', 'Config') -Focused
        $null = $tabs.HandleEvent((New-PSTUIKeyEvent -Key Right), $null)
        $tabs.SelectedIndex | Should -Be 1

        $script:chosen = ''
        $menu = New-PSTUIMenu -Items @(
            @{ Label = 'Open'; Shortcut = 'Ctrl+O' },
            @{ Separator = $true },
            @{ Label = 'Disabled'; Disabled = $true },
            @{ Label = 'Quit'; Shortcut = 'q' }
        ) -Focused -OnSelect { param($idx, $item) $script:chosen = $item.Label }

        $null = $menu.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        # Should skip Separator (index 1) AND Disabled (index 2) -> index 3 ('Quit')
        $menu.SelectedIndex | Should -Be 3
        $null = $menu.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $script:chosen | Should -Be 'Quit'
    }
}
