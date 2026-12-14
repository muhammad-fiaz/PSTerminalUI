#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'Basic Widgets: Block, TextWidget, Paragraph, Spacer, Clear' {
    It 'Renders Block with borders, aligned top/bottom titles, and computes Inner area' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 24 5)
        $block = New-PSTUIBlock -Title 'Panel' -BottomTitle 'Footer' -BorderType Rounded -TitleAlignment Left
        $area = New-PSTUIRect 0 0 24 5
        Invoke-PSTUIRender -Widget $block -Buffer $buf -Area $area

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
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 12 3)
        $tw = New-PSTUITextWidget -Text 'Hi' -Alignment Center
        Invoke-PSTUIRender -Widget $tw -Buffer $buf -Area (New-PSTUIRect 0 0 12 1)
        ($buf.ExportLines())[0].Trim() | Should -Be 'Hi'

        $clear = New-PSTUIClear -FillSymbol '.'
        Invoke-PSTUIRender -Widget $clear -Buffer $buf -Area (New-PSTUIRect 0 0 12 3)
        ($buf.ExportLines())[0] | Should -Be '............'
    }

    It 'Wraps Paragraph words and respects vertical ScrollY offset' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 10 3)
        $para = New-PSTUIParagraph -Text 'Alpha Bravo Charlie Delta' -Wrap
        Invoke-PSTUIRender -Widget $para -Buffer $buf -Area (New-PSTUIRect 0 0 10 3)
        $lines = $buf.ExportLines()
        $lines[0].TrimEnd() | Should -Be 'Alpha'
        $lines[1].TrimEnd() | Should -Be 'Bravo'

        $buf2 = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 10 2)
        $paraScroll = New-PSTUIParagraph -Text 'Alpha Bravo Charlie' -Wrap -ScrollY 1
        Invoke-PSTUIRender -Widget $paraScroll -Buffer $buf2 -Area (New-PSTUIRect 0 0 10 2)
        ($buf2.ExportLines())[0].TrimEnd() | Should -Be 'Bravo'
    }

    It 'Renders Horizontal and Vertical Separator widgets' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 14 3)
        $sep = New-PSTUISeparator -Orientation Horizontal -Label 'OK' -Ascii
        Invoke-PSTUIRender -Widget $sep -Buffer $buf -Area (New-PSTUIRect 0 0 14 1)
        ($buf.ExportLines())[0] | Should -Match '-+.*OK.*-+'

        $spacer = New-PSTUISpacer -Size 2
        { Invoke-PSTUIRender -Widget $spacer -Buffer $buf -Area (New-PSTUIRect 0 1 14 1) } | Should -Not -Throw
    }
}

Describe 'Layout Widgets: Container, Panel, Row, Column, Grid, Flex, Stack' {
    It 'Renders Panel framing a child widget cleanly' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 5)
        $child = New-PSTUITextWidget -Text 'Inside'
        $panel = New-PSTUIPanel -Title 'Box' -Child $child -BorderType Ascii
        Invoke-PSTUIRender -Widget $panel -Buffer $buf -Area (New-PSTUIRect 0 0 20 5)
        $text = $buf.ToString()
        $text | Should -Match '\+-*Box-*\+'
        $text | Should -Match 'Inside'
    }

    It 'Renders Row and Column with constraint children' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 4)
        $left = New-PSTUITextWidget -Text 'LEFT'
        $right = New-PSTUITextWidget -Text 'RIGHT'
        $row = New-PSTUIRow -Children @($left, $right) -Constraints @(
            (New-PSTUIConstraint -Length 10),
            (New-PSTUIConstraint -Fill 1)
        )
        Invoke-PSTUIRender -Widget $row -Buffer $buf -Area (New-PSTUIRect 0 0 20 1)
        $line0 = ($buf.ExportLines())[0]
        $line0.IndexOf('LEFT') | Should -Be 0
        $line0.IndexOf('RIGHT') | Should -Be 10

        $col = New-PSTUIColumn -Children @($left, $right)
        Invoke-PSTUIRender -Widget $col -Buffer $buf -Area (New-PSTUIRect 0 1 20 2)
        ($buf.ExportLines())[1] | Should -Match '^LEFT'
        ($buf.ExportLines())[2] | Should -Match '^RIGHT'
    }

    It 'Places Grid items by row/col and span and composites Stack layers Z-ordered' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 4)
        $grid = New-PSTUIGrid -Rows @(
            (New-PSTUIConstraint -Length 2),
            (New-PSTUIConstraint -Length 2)
        ) -Columns @(
            (New-PSTUIConstraint -Length 10),
            (New-PSTUIConstraint -Length 10)
        ) -Items @(
            @{ Widget = (New-PSTUITextWidget -Text 'TOP'); Row = 0; Column = 0; ColumnSpan = 2 },
            @{ Widget = (New-PSTUITextWidget -Text 'B1'); Row = 1; Column = 0 },
            @{ Widget = (New-PSTUITextWidget -Text 'B2'); Row = 1; Column = 1 }
        )
        Invoke-PSTUIRender -Widget $grid -Buffer $buf -Area (New-PSTUIRect 0 0 20 4)
        $lines = $buf.ExportLines()
        $lines[0] | Should -Match '^TOP'
        $lines[2].IndexOf('B1') | Should -Be 0
        $lines[2].IndexOf('B2') | Should -Be 10

        $stack = New-PSTUIStack -Children @(
            (New-PSTUITextWidget -Text 'BASE_LAYER'),
            (New-PSTUITextWidget -Text 'TOP')
        )
        $sbuf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 12 2)
        Invoke-PSTUIRender -Widget $stack -Buffer $sbuf -Area (New-PSTUIRect 0 0 12 1)
        ($sbuf.ExportLines())[0] | Should -Match '^TOP'
    }

    It 'Centers children inside Container and distributes Flex items' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 3)
        $c = New-PSTUIContainer -Child (New-PSTUITextWidget -Text 'HI') -MaxWidth 4 -MaxHeight 1 -HorizontalAlignment Center -VerticalAlignment Middle
        Invoke-PSTUIRender -Widget $c -Buffer $buf -Area (New-PSTUIRect 0 0 20 3)
        ($buf.ExportLines())[1].Trim() | Should -Be 'HI'

        $flex = New-PSTUIFlex -Direction Horizontal -Flex SpaceBetween -Children @(
            (New-PSTUITextWidget -Text 'A'),
            (New-PSTUITextWidget -Text 'B')
        ) -Constraints @(
            (New-PSTUIConstraint -Length 1),
            (New-PSTUIConstraint -Length 1)
        )
        $fbuf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 10 1)
        Invoke-PSTUIRender -Widget $flex -Buffer $fbuf -Area (New-PSTUIRect 0 0 10 1)
        ($fbuf.ExportLines())[0] | Should -Be 'A        B'
    }
}
