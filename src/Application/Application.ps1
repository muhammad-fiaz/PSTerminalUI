# Application lifecycle, TEA/event-loop runner, and guaranteed terminal restoration

class PsterminalUiApplication {
    [string]$Title
    [object]$State
    [PsterminalUiTheme]$Theme
    [PsterminalUiFocusManager]$Focus
    [PsterminalUiKeyMap]$KeyMap
    [PsterminalUiNotificationStack]$Notifications
    [PsterminalUiBackend]$Backend
    [PsterminalUiTerminal]$Terminal
    [PsterminalUiViewportMode]$ViewportMode
    [int]$InlineHeight
    [PsterminalUiRect]$FixedArea
    [bool]$AlternateScreen
    [bool]$EnableMouse
    [bool]$EnableBracketedPaste
    [bool]$QuitOnCtrlC
    [int]$TickRateMs
    [int]$MaxFrames
    [bool]$IsRunning
    [long]$RenderedFrames
    [scriptblock]$View
    [scriptblock]$Update
    [scriptblock]$OnEvent
    [scriptblock]$OnStart
    [scriptblock]$OnStop

    PsterminalUiApplication() {
        $this.Title = 'PSTerminalUI Application'
        $this.State = @{}
        $this.Theme = $script:PSTerminalUICurrentTheme
        $this.Focus = [PsterminalUiFocusManager]::new()
        $this.KeyMap = [PsterminalUiKeyMap]::new()
        $this.Notifications = [PsterminalUiNotificationStack]::new()
        $this.Backend = $null
        $this.Terminal = $null
        $this.ViewportMode = [PsterminalUiViewportMode]::Fullscreen
        $this.InlineHeight = 10
        $this.FixedArea = [PsterminalUiRect]::Zero()
        $this.AlternateScreen = $true
        $this.EnableMouse = $false
        $this.EnableBracketedPaste = $true
        $this.QuitOnCtrlC = $true
        $this.TickRateMs = 50
        $this.MaxFrames = 0
        $this.IsRunning = $false
        $this.RenderedFrames = 0
        $this.View = $null
        $this.Update = $null
        $this.OnEvent = $null
        $this.OnStart = $null
        $this.OnStop = $null
    }

    [void] Stop() {
        $this.IsRunning = $false
    }

    [void] Quit() {
        $this.IsRunning = $false
    }

    [void] Notify([string]$title, [string]$message, [PsterminalUiStatusLevel]$level, [double]$durationSeconds) {
        $this.Notifications.Push($title, $message, $level, $durationSeconds)
    }

    [PsterminalUiCompletedFrame] RenderOnce() {
        if ($null -eq $this.Terminal) {
            if ($null -eq $this.Backend) {
                $this.Backend = [PsterminalUiConsoleBackend]::new()
            }
            $this.Terminal = [PsterminalUiTerminal]::new($this.Backend, $this.ViewportMode, $this.InlineHeight, $this.FixedArea)
            $this.Terminal.Theme = $this.Theme
        }

        $app = $this
        $completed = $this.Terminal.Draw({
            param($frame)
            if ($null -ne $app.View) {
                & $app.View $frame $app.State $app
            }
            if ($app.Notifications.Items.Count -gt 0) {
                $app.Notifications.Render($frame.Area, $frame.Buffer)
            }
        })
        $this.RenderedFrames++
        return $completed
    }

    [void] DispatchEvent([PsterminalUiEvent]$event) {
        if ($null -eq $event) { return }

        if ($this.QuitOnCtrlC -and $event -is [PsterminalUiKeyEvent] -and $event.HasCtrl() -and $event.Character -eq 'c') {
            $this.Stop()
            $event.Handled = $true
            return
        }

        if ($null -ne $this.Update) {
            $cmd = & $this.Update $this.State $event $this
            if ($cmd -eq 'Quit') {
                $this.Stop()
                return
            }
        }

        if ($null -ne $this.OnEvent) {
            & $this.OnEvent $event $this.State $this
            if ($event.Handled) { return }
        }

        if ($event -is [PsterminalUiKeyEvent]) {
            if ($this.KeyMap.Dispatch($event, $this.State, $this)) {
                $event.Handled = $true
                return
            }
            if ($this.Focus.HandleFocusKey($event)) {
                $event.Handled = $true
                return
            }
        }
    }

    [void] Run() {
        if ($null -eq $this.Backend) {
            $this.Backend = [PsterminalUiConsoleBackend]::new()
        }
        $useAlt = $this.AlternateScreen -and ($this.ViewportMode -eq [PsterminalUiViewportMode]::Fullscreen)

        $this.Backend.Initialize($useAlt, $this.EnableMouse, $this.EnableBracketedPaste)
        if (-not [string]::IsNullOrEmpty($this.Title)) {
            $this.Backend.SetTitle($this.Title)
        }
        $this.Terminal = [PsterminalUiTerminal]::new($this.Backend, $this.ViewportMode, $this.InlineHeight, $this.FixedArea)
        $this.Terminal.Theme = $this.Theme

        $appRef = $this
        $exitingSub = Register-EngineEvent -SourceIdentifier ([System.Management.Automation.PsEngineEvent]::Exiting) -Action {
            try {
                if ($null -ne $appRef.Backend) { $appRef.Backend.Restore() }
            }
            catch {
                $null = $_
            }
        }

        $this.IsRunning = $true
        $this.RenderedFrames = 0
        $tickWatch = [System.Diagnostics.Stopwatch]::StartNew()

        try {
            if ($null -ne $this.OnStart) {
                & $this.OnStart $this.State $this
            }

            while ($this.IsRunning) {
                $null = $this.RenderOnce()

                if ($this.MaxFrames -gt 0 -and $this.RenderedFrames -ge $this.MaxFrames) {
                    $this.IsRunning = $false
                    break
                }

                $pollMs = [Math]::Max(5, $this.TickRateMs)
                $ev = $this.Backend.PollEvent($pollMs)
                if ($null -ne $ev) {
                    $this.DispatchEvent($ev)
                    # Drain any burst of queued events before next render pass to keep UI snappy
                    $burst = 0
                    while ($this.IsRunning -and $burst -lt 16) {
                        $nextEv = $this.Backend.PollEvent(0)
                        if ($null -eq $nextEv) { break }
                        $this.DispatchEvent($nextEv)
                        $burst++
                    }
                }
                elseif ($tickWatch.ElapsedMilliseconds -ge $this.TickRateMs) {
                    $dt = $tickWatch.Elapsed.TotalSeconds
                    $tickWatch.Restart()
                    $this.DispatchEvent([PsterminalUiTickEvent]::new($this.RenderedFrames, $dt))
                }
            }
        }
        finally {
            $this.IsRunning = $false
            if ($null -ne $this.OnStop) {
                try {
                    & $this.OnStop $this.State $this
                }
                catch {
                    Write-PSTerminalUIDiagnosticInternal -Category 'Application' -Message 'OnStop handler threw an exception.' -Level ([PsterminalUiDiagnosticLevel]::Warning) -Data @{ Error = $_.Exception.Message }
                }
            }
            if ($null -ne $exitingSub) {
                Unregister-Event -SubscriptionId $exitingSub.Id -ErrorAction SilentlyContinue
            }
            $this.Backend.Restore()
        }
    }
}
