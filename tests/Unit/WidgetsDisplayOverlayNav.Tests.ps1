#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'Display Widgets: ProgressBar, Gauge, Sparkline, BarChart, Chart, Spinner, Status, Badge, Breadcrumb' {
    It 'Renders ProgressBar and Unicode Gauge accurately' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 24 4)
        $pb = New-PSTerminalUIProgressBar -Percent 50 -Label 'Sync' -Ascii
        Invoke-PSTerminalUIRender -Widget $pb -Buffer $buf -Area (New-PSTerminalUIRect 0 0 24 1)
        $pbLine = ($buf.ExportLines())[0]
        $pbLine | Should -Match 'Sync'
        $pbLine | Should -Match '50%'

        $g = New-PSTerminalUIGauge -Ratio 0.75 -UseUnicode -Label '75%'
        Invoke-PSTerminalUIRender -Widget $g -Buffer $buf -Area (New-PSTerminalUIRect 0 2 20 1)
        ($buf.ExportLines())[2] | Should -Match '75%'
    }

    It 'Renders Sparkline, BarChart, and Braille Chart without errors' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 30 10)
        $sp = New-PSTerminalUISparkline -Data @(0, 2, 4, 8, 6, 3) -Ascii
        Invoke-PSTerminalUIRender -Widget $sp -Buffer $buf -Area (New-PSTerminalUIRect 0 0 10 2)
        ($buf.ExportLines())[1].Trim() | Should -Not -BeNullOrEmpty

        $bc = New-PSTerminalUIBarChart -Bars @(
            @{ Label = 'Win'; Value = 10 },
            @{ Label = 'Nix'; Value = 20 }
        ) -BarWidth 3 -BarGap 1 -Ascii
        Invoke-PSTerminalUIRender -Widget $bc -Buffer $buf -Area (New-PSTerminalUIRect 0 2 20 4)
        $buf.ToString() | Should -Match 'Win'
        $buf.ToString() | Should -Match 'Nix'

        $cbuf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 30 8)
        $chart = New-PSTerminalUIChart -Datasets @(
            @{ Name = 'CPU'; Points = @(@(0, 10), @(50, 80), @(100, 40)) }
        ) -XBounds @(0, 100) -YBounds @(0, 100) -XLabels @('0', '100') -YLabels @('0', '100')
        Invoke-PSTerminalUIRender -Widget $chart -Buffer $cbuf -Area (New-PSTerminalUIRect 0 0 30 8)
        $cbuf.ToString() | Should -Match 'CPU'
    }

    It 'Renders Spinner, Status, Badge, and Breadcrumb widgets' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 40 4)
        $spin = New-PSTerminalUISpinner -Label 'Loading' -Ascii
        $first = $spin.CurrentFrame()
        $spin.Advance()
        $second = $spin.CurrentFrame()
        $second | Should -Not -Be $first
        Invoke-PSTerminalUIRender -Widget $spin -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 1)
        ($buf.ExportLines())[0] | Should -Match 'Loading'

        $status = New-PSTerminalUIStatus -LeftText 'READY' -RightText 'UTF-8' -Level Success
        Invoke-PSTerminalUIRender -Widget $status -Buffer $buf -Area (New-PSTerminalUIRect 0 1 40 1)
        ($buf.ExportLines())[1] | Should -Match 'READY.*UTF-8'

        $badge = New-PSTerminalUIBadge -Text 'v0.1'
        Invoke-PSTerminalUIRender -Widget $badge -Buffer $buf -Area (New-PSTerminalUIRect 0 2 10 1)
        ($buf.ExportLines())[2] | Should -Match ' v0\.1 '
        $buf.GetCell(1, 2).Bg.Kind | Should -Be 'Cyan'

        $bc = New-PSTerminalUIBreadcrumb -Segments @('Home', 'Widgets', 'Chart')
        Invoke-PSTerminalUIRender -Widget $bc -Buffer $buf -Area (New-PSTerminalUIRect 0 3 40 1)
        ($buf.ExportLines())[3] | Should -Match 'Home / Widgets / Chart'
    }
}

Describe 'Overlay and Navigation Widgets: Popup, Modal, Dialog, Tooltip, Notification, Scrollbar, Viewport' {
    It 'Renders Popup/Modal/Dialog centered overlays and returns button results' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 50 15)
        $script:res = ''
        $dlg = New-PSTerminalUIDialog -Title 'Confirm' -Message 'Proceed?' -Buttons @('Yes', 'No') -OnResult { param($btn) $script:res = $btn }
        Invoke-PSTerminalUIRender -Widget $dlg -Buffer $buf -Area (New-PSTerminalUIRect 0 0 50 15)
        $screen = $buf.ToString()
        $screen | Should -Match 'Confirm'
        $screen | Should -Match 'Proceed\?'

        $null = $dlg.HandleEvent((New-PSTerminalUIKeyEvent -Key Right), $null)
        $null = $dlg.HandleEvent((New-PSTerminalUIKeyEvent -Key Enter), $null)
        $script:res | Should -Be 'No'
        $dlg.IsOpen | Should -BeFalse
    }

    It 'Positions Tooltip above/below Anchor and renders Notifications' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 40 10)
        $tip = New-PSTerminalUITooltip -Text 'Hint' -Anchor (New-PSTerminalUIRect 5 5 10 1) -Placement Top -Borderless
        Invoke-PSTerminalUIRender -Widget $tip -Buffer $buf -Area (New-PSTerminalUIRect 0 0 40 10)
        ($buf.ExportLines())[4] | Should -Match 'Hint'

        $toast = New-PSTerminalUINotification -Title 'Saved' -Message 'Config written' -Level Info
        Invoke-PSTerminalUIRender -Widget $toast -Buffer $buf -Area (New-PSTerminalUIRect 0 0 40 10)
        $buf.ToString() | Should -Match 'Saved'
    }

    It 'Tracks Scrollbar and scrolls Viewport child content cleanly' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 20 5)
        $vp = New-PSTerminalUIViewport -Child (New-PSTerminalUITextWidget -Text "Row0`nRow1`nRow2`nRow3`nRow4") -ContentWidth 20 -ContentHeight 5 -Focused
        $null = $vp.HandleEvent((New-PSTerminalUIKeyEvent -Key Down), $null)
        $vp.State.OffsetY | Should -Be 1
        Invoke-PSTerminalUIRender -Widget $vp -Buffer $buf -Area (New-PSTerminalUIRect 0 0 20 3)
        ($buf.ExportLines())[0] | Should -Match 'Row1'

        $sb = New-PSTerminalUIScrollbar -Orientation VerticalRight -ContentLength 20 -ViewportLength 5 -Position 5
        $sbuf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 2 5)
        Invoke-PSTerminalUIRender -Widget $sb -Buffer $sbuf -Area (New-PSTerminalUIRect 0 0 2 5)
        ($sbuf.ExportLines() -join '') | Should -Not -BeNullOrEmpty
    }
}
