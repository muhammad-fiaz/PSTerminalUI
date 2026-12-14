#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'Display Widgets: ProgressBar, Gauge, Sparkline, BarChart, Chart, Spinner, Status, Badge, Breadcrumb' {
    It 'Renders ProgressBar and Unicode Gauge accurately' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 24 4)
        $pb = New-PSTUIProgressBar -Percent 50 -Label 'Sync' -Ascii
        Invoke-PSTUIRender -Widget $pb -Buffer $buf -Area (New-PSTUIRect 0 0 24 1)
        $pbLine = ($buf.ExportLines())[0]
        $pbLine | Should -Match 'Sync'
        $pbLine | Should -Match '50%'

        $g = New-PSTUIGauge -Ratio 0.75 -UseUnicode -Label '75%'
        Invoke-PSTUIRender -Widget $g -Buffer $buf -Area (New-PSTUIRect 0 2 20 1)
        ($buf.ExportLines())[2] | Should -Match '75%'
    }

    It 'Renders Sparkline, BarChart, and Braille Chart without errors' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 30 10)
        $sp = New-PSTUISparkline -Data @(0, 2, 4, 8, 6, 3) -Ascii
        Invoke-PSTUIRender -Widget $sp -Buffer $buf -Area (New-PSTUIRect 0 0 10 2)
        ($buf.ExportLines())[1].Trim() | Should -Not -BeNullOrEmpty

        $bc = New-PSTUIBarChart -Bars @(
            @{ Label = 'Win'; Value = 10 },
            @{ Label = 'Nix'; Value = 20 }
        ) -BarWidth 3 -BarGap 1 -Ascii
        Invoke-PSTUIRender -Widget $bc -Buffer $buf -Area (New-PSTUIRect 0 2 20 4)
        $buf.ToString() | Should -Match 'Win'
        $buf.ToString() | Should -Match 'Nix'

        $cbuf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 30 8)
        $chart = New-PSTUIChart -Datasets @(
            @{ Name = 'CPU'; Points = @(@(0, 10), @(50, 80), @(100, 40)) }
        ) -XBounds @(0, 100) -YBounds @(0, 100) -XLabels @('0', '100') -YLabels @('0', '100')
        Invoke-PSTUIRender -Widget $chart -Buffer $cbuf -Area (New-PSTUIRect 0 0 30 8)
        $cbuf.ToString() | Should -Match 'CPU'
    }

    It 'Renders Spinner, Status, Badge, and Breadcrumb widgets' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 40 4)
        $spin = New-PSTUISpinner -Label 'Loading' -Ascii
        $first = $spin.CurrentFrame()
        $spin.Advance()
        $second = $spin.CurrentFrame()
        $second | Should -Not -Be $first
        Invoke-PSTUIRender -Widget $spin -Buffer $buf -Area (New-PSTUIRect 0 0 20 1)
        ($buf.ExportLines())[0] | Should -Match 'Loading'

        $status = New-PSTUIStatus -LeftText 'READY' -RightText 'UTF-8' -Level Success
        Invoke-PSTUIRender -Widget $status -Buffer $buf -Area (New-PSTUIRect 0 1 40 1)
        ($buf.ExportLines())[1] | Should -Match 'READY.*UTF-8'

        $badge = New-PSTUIBadge -Text 'v0.1'
        Invoke-PSTUIRender -Widget $badge -Buffer $buf -Area (New-PSTUIRect 0 2 10 1)
        ($buf.ExportLines())[2] | Should -Match ' v0\.1 '
        $buf.GetCell(1, 2).Bg.Kind | Should -Be 'Cyan'

        $bc = New-PSTUIBreadcrumb -Segments @('Home', 'Widgets', 'Chart')
        Invoke-PSTUIRender -Widget $bc -Buffer $buf -Area (New-PSTUIRect 0 3 40 1)
        ($buf.ExportLines())[3] | Should -Match 'Home / Widgets / Chart'
    }
}

Describe 'Overlay and Navigation Widgets: Popup, Modal, Dialog, Tooltip, Notification, Scrollbar, Viewport' {
    It 'Renders Popup/Modal/Dialog centered overlays and returns button results' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 50 15)
        $script:res = ''
        $dlg = New-PSTUIDialog -Title 'Confirm' -Message 'Proceed?' -Buttons @('Yes', 'No') -OnResult { param($btn) $script:res = $btn }
        Invoke-PSTUIRender -Widget $dlg -Buffer $buf -Area (New-PSTUIRect 0 0 50 15)
        $screen = $buf.ToString()
        $screen | Should -Match 'Confirm'
        $screen | Should -Match 'Proceed\?'

        $null = $dlg.HandleEvent((New-PSTUIKeyEvent -Key Right), $null)
        $null = $dlg.HandleEvent((New-PSTUIKeyEvent -Key Enter), $null)
        $script:res | Should -Be 'No'
        $dlg.IsOpen | Should -BeFalse
    }

    It 'Positions Tooltip above/below Anchor and renders Notifications' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 40 10)
        $tip = New-PSTUITooltip -Text 'Hint' -Anchor (New-PSTUIRect 5 5 10 1) -Placement Top -Borderless
        Invoke-PSTUIRender -Widget $tip -Buffer $buf -Area (New-PSTUIRect 0 0 40 10)
        ($buf.ExportLines())[4] | Should -Match 'Hint'

        $toast = New-PSTUINotification -Title 'Saved' -Message 'Config written' -Level Info
        Invoke-PSTUIRender -Widget $toast -Buffer $buf -Area (New-PSTUIRect 0 0 40 10)
        $buf.ToString() | Should -Match 'Saved'
    }

    It 'Tracks Scrollbar and scrolls Viewport child content cleanly' {
        $buf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 20 5)
        $vp = New-PSTUIViewport -Child (New-PSTUITextWidget -Text "Row0`nRow1`nRow2`nRow3`nRow4") -ContentWidth 20 -ContentHeight 5 -Focused
        $null = $vp.HandleEvent((New-PSTUIKeyEvent -Key Down), $null)
        $vp.State.OffsetY | Should -Be 1
        Invoke-PSTUIRender -Widget $vp -Buffer $buf -Area (New-PSTUIRect 0 0 20 3)
        ($buf.ExportLines())[0] | Should -Match 'Row1'

        $sb = New-PSTUIScrollbar -Orientation VerticalRight -ContentLength 20 -ViewportLength 5 -Position 5
        $sbuf = New-PSTUIBuffer -Area (New-PSTUIRect 0 0 2 5)
        Invoke-PSTUIRender -Widget $sb -Buffer $sbuf -Area (New-PSTUIRect 0 0 2 5)
        ($sbuf.ExportLines() -join '') | Should -Not -BeNullOrEmpty
    }
}
