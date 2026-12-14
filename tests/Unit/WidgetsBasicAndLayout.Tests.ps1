#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'Basic Widgets: Block, TextWidget, Paragraph, Spacer, Clear' {
    It 'Renders Block with borders, aligned top/bottom titles, and computes Inner area' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 24 5)
        $block = New-PSTerminalUIBlock -Title 'Panel' -BottomTitle 'Footer' -BorderType Rounded -TitleAlignment Left
        $area = New-PSTerminalUIRect 0 0 24 5
        Invoke-PSTerminalUIRender -Widget $block -Buffer $buf -Area $area

        $inner = $block.Inner($area)
        $inner.X | Should -Be 1
        $inner.Y | Should -Be 1
        $inner.Width | Should -Be 22
        $inner.Height | Should -Be 3

        $lines = $buf.ExportLines()
        $lines[0] | Should -Match '^╭.*Panel.*╮$'
        $lines[4] | Should -Match '^╰.*Footer.*╯$'
    }

    It 'Supports TextWidget alignment and Clear widget background clearing' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 12 3)
        $tw = New-PSTerminalUITextWidget -Text 'Hi' -Alignment Center
        Invoke-PSTerminalUIRender -Widget $tw -Buffer $buf -Area (New-PSTerminalUIRect 0 0 12 1)
        ($buf.ExportLines())[0].Trim() | Should -Be 'Hi'

        $clear = New-PSTerminalUIClear -FillSymbol '.'
        Invoke-PSTerminalUIRender -Widget $clear -Buffer $buf -Area (New-PSTerminalUIRect 0 0 12 3)
        ($buf.ExportLines())[0] | Should -Be '............'
    }

    It 'Wraps Paragraph words and respects vertical ScrollY offset' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 10 3)
        $para = New-PSTerminalUIParagraph -Text 'Alpha Bravo Charlie Delta' -Wrap
        Invoke-PSTerminalUIRender -Widget $para -Buffer $buf -Area (New-PSTerminalUIRect 0 0 10 3)
        $lines = $buf.ExportLines()
        $lines[0].TrimEnd() | Should -Be 'Alpha'
        $lines[1].TrimEnd() | Should -Be 'Bravo'

        $buf2 = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 10 2)
        $paraScroll = New-PSTerminalUIParagraph -Text 'Alpha Bravo Charlie' -Wrap -ScrollY 1
        Invoke-PSTerminalUIRender -Widget $paraScroll -Buffer $buf2 -Area (New-PSTerminalUIRect 0 0 10 2)
        ($buf2.ExportLines())[0].TrimEnd() | Should -Be 'Bravo'
    }

    It 'Renders Horizontal and Vertical Separator widgets' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 14 3)
        $sep = New-PSTerminalUISeparator -Orientation Horizontal -Label 'OK' -Ascii
        Invoke-PSTerminalUIRender -Widget $sep -Buffer $buf -Area (New-PSTerminalUIRect 0 0 14 1)
        ($buf.ExportLines())[0] | Should -Match '-+.*OK.*-+'

        $spacer = New-PSTerminalUISpacer -Size 2
        { Invoke-PSTerminalUIRender -Widget $spacer -Buffer $buf -Area (New-PSTerminalUIRect 0 1 14 1) } | Should -Not -Throw
    }
}

Describe 'Layout Widgets: Container, Panel, Row, Column, Grid, Flex, Stack' {
    It 'Renders Panel framing a child widget cleanly' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 5)
        $child = New-PSTerminalUITextWidget -Text 'Inside'
        $panel = New-PSTerminalUIPanel -Title 'Box' -Child $child -BorderType Ascii
        Invoke-PSTerminalUIRender -Widget $panel -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 5)
        $text = $buf.ToString()
        $text | Should -Match '\+-*Box-*\+'
        $text | Should -Match 'Inside'
    }

    It 'Renders Row and Column with constraint children' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 4)
        $left = New-PSTerminalUITextWidget -Text 'LEFT'
        $right = New-PSTerminalUITextWidget -Text 'RIGHT'
        $row = New-PSTerminalUIRow -Children @($left, $right) -Constraints @(
            (New-PSTerminalUIConstraint -Length 10),
            (New-PSTerminalUIConstraint -Fill 1)
        )
        Invoke-PSTerminalUIRender -Widget $row -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 1)
        $line0 = ($buf.ExportLines())[0]
        $line0.IndexOf('LEFT') | Should -Be 0
        $line0.IndexOf('RIGHT') | Should -Be 10

        $col = New-PSTerminalUIColumn -Children @($left, $right)
        Invoke-PSTerminalUIRender -Widget $col -Buffer $buf -Area (New-PSTerminalUIRect 0 1 20 2)
        ($buf.ExportLines())[1] | Should -Match '^LEFT'
        ($buf.ExportLines())[2] | Should -Match '^RIGHT'
    }

    It 'Places Grid items by row/col and span and composites Stack layers Z-ordered' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 4)
        $grid = New-PSTerminalUIGrid -Rows @(
            (New-PSTerminalUIConstraint -Length 2),
            (New-PSTerminalUIConstraint -Length 2)
        ) -Columns @(
            (New-PSTerminalUIConstraint -Length 10),
            (New-PSTerminalUIConstraint -Length 10)
        ) -Items @(
            @{ Widget = (New-PSTerminalUITextWidget -Text 'TOP'); Row = 0; Column = 0; ColumnSpan = 2 },
            @{ Widget = (New-PSTerminalUITextWidget -Text 'B1'); Row = 1; Column = 0 },
            @{ Widget = (New-PSTerminalUITextWidget -Text 'B2'); Row = 1; Column = 1 }
        )
        Invoke-PSTerminalUIRender -Widget $grid -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 4)
        $lines = $buf.ExportLines()
        $lines[0] | Should -Match '^TOP'
        $lines[2].IndexOf('B1') | Should -Be 0
        $lines[2].IndexOf('B2') | Should -Be 10

        $stack = New-PSTerminalUIStack -Children @(
            (New-PSTerminalUITextWidget -Text 'BASE_LAYER'),
            (New-PSTerminalUITextWidget -Text 'TOP')
        )
        $sbuf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 12 2)
        Invoke-PSTerminalUIRender -Widget $stack -Buffer $sbuf -Area (New-PSTerminalUIRect 0 0 12 1)
        ($sbuf.ExportLines())[0] | Should -Match '^TOP'
    }

    It 'Centers children inside Container and distributes Flex items' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 3)
        $c = New-PSTerminalUIContainer -Child (New-PSTerminalUITextWidget -Text 'HI') -MaxWidth 4 -MaxHeight 1 -HorizontalAlignment Center -VerticalAlignment Middle
        Invoke-PSTerminalUIRender -Widget $c -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 3)
        ($buf.ExportLines())[1].Trim() | Should -Be 'HI'

        $flex = New-PSTerminalUIFlex -Direction Horizontal -Flex SpaceBetween -Children @(
            (New-PSTerminalUITextWidget -Text 'A'),
            (New-PSTerminalUITextWidget -Text 'B')
        ) -Constraints @(
            (New-PSTerminalUIConstraint -Length 1),
            (New-PSTerminalUIConstraint -Length 1)
        )
        $fbuf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 10 1)
        Invoke-PSTerminalUIRender -Widget $flex -Buffer $fbuf -Area (New-PSTerminalUIRect 0 0 10 1)
        ($fbuf.ExportLines())[0] | Should -Be 'A        B'
    }
}
