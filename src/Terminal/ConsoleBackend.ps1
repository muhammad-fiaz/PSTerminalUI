# Cross-platform native PowerShell System.Console + ANSI/VT backend

class PsterminalUiConsoleBackend : PsterminalUiBackend {
    hidden [bool]$AlternateScreenActive
    hidden [bool]$MouseActive
    hidden [bool]$BracketedPasteActive
    hidden [bool]$AllowPlainFallback
    hidden [System.Text.Encoding]$OriginalOutputEncoding
    hidden [bool]$OriginalTreatControlC
    hidden [bool]$HasSavedConsoleState
    hidden [System.Text.StringBuilder]$OutBuffer
    hidden [object]$InputReader

    PsterminalUiConsoleBackend() : base() {
        $this.Capabilities = Resolve-PSTerminalUITerminalCapability
        $this.AlternateScreenActive = $false
        $this.MouseActive = $false
        $this.BracketedPasteActive = $false
        $this.AllowPlainFallback = $false
        $this.HasSavedConsoleState = $false
        $this.OutBuffer = [System.Text.StringBuilder]::new(4096)
        $this.InputReader = $null
    }

    PsterminalUiConsoleBackend([bool]$allowPlainFallback) : base() {
        $this.Capabilities = Resolve-PSTerminalUITerminalCapability
        $this.AlternateScreenActive = $false
        $this.MouseActive = $false
        $this.BracketedPasteActive = $false
        $this.AllowPlainFallback = $allowPlainFallback
        $this.HasSavedConsoleState = $false
        $this.OutBuffer = [System.Text.StringBuilder]::new(4096)
        $this.InputReader = $null
    }

    [void] Initialize([bool]$alternateScreen, [bool]$enableMouse, [bool]$enableBracketedPaste) {
        if ($this.IsInitialized) { return }
        $this.Capabilities = Resolve-PSTerminalUITerminalCapability

        if ((-not $this.Capabilities.IsInteractive) -and (-not $this.AllowPlainFallback)) {
            throw [System.InvalidOperationException]::new(
                'PSTerminalUI ConsoleBackend requires an interactive terminal (stdin/stdout cannot be redirected). Use New-PSTerminalUITestBackend for headless testing.'
            )
        }
        if ((-not $this.Capabilities.SupportsAnsiVt) -and (-not $this.AllowPlainFallback)) {
            throw [System.NotSupportedException]::new(
                "Terminal '$($this.Capabilities.Term)' does not advertise ANSI/VT support. Pass -AllowFallback or use a VT-compatible terminal."
            )
        }

        try {
            $this.OriginalOutputEncoding = [System.Console]::OutputEncoding
            $this.OriginalTreatControlC = [System.Console]::TreatControlCAsInput
            $this.HasSavedConsoleState = $true
            if ($this.Capabilities.IsInteractive) {
                [System.Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
                [System.Console]::TreatControlCAsInput = $true
            }
        }
        catch {
            Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Unable to adjust Console encoding or TreatControlCAsInput.' -Level ([PsterminalUiDiagnosticLevel]::Warning) -Data @{ Error = $_.Exception.Message }
        }

        if (-not $script:PSTerminalUIActiveBackends.Contains($this)) {
            $script:PSTerminalUIActiveBackends.Add($this)
        }

        if ($this.Capabilities.SupportsAnsiVt) {
            $initSeq = [System.Text.StringBuilder]::new()
            if ($alternateScreen -and $this.Capabilities.SupportsAlternateScreen) {
                $null = $initSeq.Append([PsterminalUiAnsiProtocol]::EnterAltScreen())
                $this.AlternateScreenActive = $true
            }
            $null = $initSeq.Append([PsterminalUiAnsiProtocol]::HideCursor())
            if ($enableMouse -and $this.Capabilities.SupportsMouse) {
                $null = $initSeq.Append([PsterminalUiAnsiProtocol]::EnableMouse())
                $this.MouseActive = $true
            }
            if ($enableBracketedPaste -and $this.Capabilities.SupportsBracketedPaste) {
                $null = $initSeq.Append([PsterminalUiAnsiProtocol]::EnableBracketedPaste())
                $this.BracketedPasteActive = $true
            }
            $null = $initSeq.Append([PsterminalUiAnsiProtocol]::ClearRegion([PsterminalUiClearType]::All))
            $null = $initSeq.Append([PsterminalUiAnsiProtocol]::MoveTo(0, 0))
            [System.Console]::Write($initSeq.ToString())
        }

        $this.IsInitialized = $true
        Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'ConsoleBackend initialized.' -Level ([PsterminalUiDiagnosticLevel]::Info) -Data @{
            OS         = $this.Capabilities.OperatingSystem
            ColorDepth = $this.Capabilities.ColorDepth.ToString()
            AltScreen  = $this.AlternateScreenActive
            Mouse      = $this.MouseActive
        }
    }

    [void] Restore() {
        if (-not $this.IsInitialized -and -not $this.HasSavedConsoleState) {
            return
        }

        if ($this.Capabilities.SupportsAnsiVt) {
            $restoreSeq = [System.Text.StringBuilder]::new()
            $null = $restoreSeq.Append([PsterminalUiAnsiProtocol]::ResetSgr())
            if ($this.MouseActive) {
                $null = $restoreSeq.Append([PsterminalUiAnsiProtocol]::DisableMouse())
                $this.MouseActive = $false
            }
            if ($this.BracketedPasteActive) {
                $null = $restoreSeq.Append([PsterminalUiAnsiProtocol]::DisableBracketedPaste())
                $this.BracketedPasteActive = $false
            }
            if ($this.AlternateScreenActive) {
                $null = $restoreSeq.Append([PsterminalUiAnsiProtocol]::LeaveAltScreen())
                $this.AlternateScreenActive = $false
            }
            $null = $restoreSeq.Append([PsterminalUiAnsiProtocol]::ShowCursor())
            try {
                [System.Console]::Write($restoreSeq.ToString())
            }
            catch {
                Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Failed writing VT restore sequences.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
            }
        }

        if ($this.HasSavedConsoleState) {
            try {
                if ($this.Capabilities.IsInteractive) {
                    [System.Console]::TreatControlCAsInput = $this.OriginalTreatControlC
                    if ($null -ne $this.OriginalOutputEncoding) {
                        [System.Console]::OutputEncoding = $this.OriginalOutputEncoding
                    }
                }
            }
            catch {
                Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Failed restoring Console properties.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
            }
            $this.HasSavedConsoleState = $false
        }

        $null = $script:PSTerminalUIActiveBackends.Remove($this)
        $this.IsInitialized = $false
    }

    [void] Draw([System.Collections.Generic.List[PsterminalUiDiffUpdate]]$updates) {
        if ($null -eq $updates -or $updates.Count -eq 0) { return }
        if ($this.Capabilities.SupportsAnsiVt) {
            $batch = [PsterminalUiAnsiProtocol]::RenderDiffBatch($updates, $this.Capabilities)
            if ($batch.Length -gt 0) {
                $null = $this.OutBuffer.Append($batch)
            }
        }
    }

    [void] Flush() {
        if ($this.OutBuffer.Length -gt 0) {
            [System.Console]::Write($this.OutBuffer.ToString())
            $null = $this.OutBuffer.Clear()
        }
        try {
            [System.Console]::Out.Flush()
        }
        catch {
            Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Console Out.Flush warning.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
        }
    }

    [void] ClearRegion([PsterminalUiClearType]$clearType) {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::ClearRegion($clearType))
            $this.Flush()
        }
        elseif ($this.Capabilities.IsInteractive -and $clearType -eq [PsterminalUiClearType]::All) {
            try { [System.Console]::Clear() } catch { $null = $_ }
        }
    }

    [void] HideCursor() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::HideCursor())
        }
    }

    [void] ShowCursor() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::ShowCursor())
        }
    }

    [PsterminalUiPosition] GetCursorPosition() {
        try {
            if ($this.Capabilities.IsInteractive) {
                return [PsterminalUiPosition]::new([System.Console]::CursorLeft, [System.Console]::CursorTop)
            }
        }
        catch {
            Write-PSTerminalUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'GetCursorPosition failed.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
        }
        return [PsterminalUiPosition]::new(0, 0)
    }

    [void] SetCursorPosition([int]$x, [int]$y) {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::MoveTo($x, $y))
        }
        elseif ($this.Capabilities.IsInteractive) {
            try {
                [System.Console]::SetCursorPosition([Math]::Max(0, $x), [Math]::Max(0, $y))
            }
            catch {
                $null = $_
            }
        }
    }

    [bool] SaveCursorPosition() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::SaveCursor())
            return $true
        }
        return $false
    }

    [void] RestoreCursorPosition() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PsterminalUiAnsiProtocol]::RestoreCursor())
        }
    }

    [void] AppendLines([int]$count) {
        if ($count -gt 0) {
            $null = $this.OutBuffer.Append(("`n" * $count))
            $this.Flush()
        }
    }

    [void] SetTitle([string]$title) {
        if ($this.Capabilities.SupportsAnsiVt -and -not [string]::IsNullOrEmpty($title)) {
            [System.Console]::Write([PsterminalUiAnsiProtocol]::SetTitle($title))
        }
    }

    [PsterminalUiSize] GetSize() {
        return Get-PSTerminalUISafeConsoleSize
    }

    [object] PollEvent([int]$timeoutMs) {
        if (-not $this.Capabilities.IsInteractive) {
            return $null
        }
        if ($null -eq $this.InputReader) {
            $this.InputReader = [PsterminalUiInputReader]::new()
        }
        return $this.InputReader.ReadConsoleEvent($timeoutMs)
    }
}

