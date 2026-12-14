# Cross-platform native PowerShell System.Console + ANSI/VT backend

class PstuiConsoleBackend : PstuiBackend {
    hidden [bool]$AlternateScreenActive
    hidden [bool]$MouseActive
    hidden [bool]$BracketedPasteActive
    hidden [bool]$AllowPlainFallback
    hidden [System.Text.Encoding]$OriginalOutputEncoding
    hidden [bool]$OriginalTreatControlC
    hidden [bool]$HasSavedConsoleState
    hidden [System.Text.StringBuilder]$OutBuffer
    hidden [object]$InputReader

    PstuiConsoleBackend() : base() {
        $this.Capabilities = Resolve-PSTUITerminalCapability
        $this.AlternateScreenActive = $false
        $this.MouseActive = $false
        $this.BracketedPasteActive = $false
        $this.AllowPlainFallback = $false
        $this.HasSavedConsoleState = $false
        $this.OutBuffer = [System.Text.StringBuilder]::new(4096)
        $this.InputReader = $null
    }

    PstuiConsoleBackend([bool]$allowPlainFallback) : base() {
        $this.Capabilities = Resolve-PSTUITerminalCapability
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
        $this.Capabilities = Resolve-PSTUITerminalCapability

        if ((-not $this.Capabilities.IsInteractive) -and (-not $this.AllowPlainFallback)) {
            throw [System.InvalidOperationException]::new(
                'PSTUI ConsoleBackend requires an interactive terminal (stdin/stdout cannot be redirected). Use New-PSTUITestBackend for headless testing.'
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
            Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Unable to adjust Console encoding or TreatControlCAsInput.' -Level ([PstuiDiagnosticLevel]::Warning) -Data @{ Error = $_.Exception.Message }
        }

        if (-not $script:PSTUIActiveBackends.Contains($this)) {
            $script:PSTUIActiveBackends.Add($this)
        }

        if ($this.Capabilities.SupportsAnsiVt) {
            $initSeq = [System.Text.StringBuilder]::new()
            if ($alternateScreen -and $this.Capabilities.SupportsAlternateScreen) {
                $null = $initSeq.Append([PstuiAnsiProtocol]::EnterAltScreen())
                $this.AlternateScreenActive = $true
            }
            $null = $initSeq.Append([PstuiAnsiProtocol]::HideCursor())
            if ($enableMouse -and $this.Capabilities.SupportsMouse) {
                $null = $initSeq.Append([PstuiAnsiProtocol]::EnableMouse())
                $this.MouseActive = $true
            }
            if ($enableBracketedPaste -and $this.Capabilities.SupportsBracketedPaste) {
                $null = $initSeq.Append([PstuiAnsiProtocol]::EnableBracketedPaste())
                $this.BracketedPasteActive = $true
            }
            $null = $initSeq.Append([PstuiAnsiProtocol]::ClearRegion([PstuiClearType]::All))
            $null = $initSeq.Append([PstuiAnsiProtocol]::MoveTo(0, 0))
            [System.Console]::Write($initSeq.ToString())
        }

        $this.IsInitialized = $true
        Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'ConsoleBackend initialized.' -Level ([PstuiDiagnosticLevel]::Info) -Data @{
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
            $null = $restoreSeq.Append([PstuiAnsiProtocol]::ResetSgr())
            if ($this.MouseActive) {
                $null = $restoreSeq.Append([PstuiAnsiProtocol]::DisableMouse())
                $this.MouseActive = $false
            }
            if ($this.BracketedPasteActive) {
                $null = $restoreSeq.Append([PstuiAnsiProtocol]::DisableBracketedPaste())
                $this.BracketedPasteActive = $false
            }
            if ($this.AlternateScreenActive) {
                $null = $restoreSeq.Append([PstuiAnsiProtocol]::LeaveAltScreen())
                $this.AlternateScreenActive = $false
            }
            $null = $restoreSeq.Append([PstuiAnsiProtocol]::ShowCursor())
            try {
                [System.Console]::Write($restoreSeq.ToString())
            }
            catch {
                Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Failed writing VT restore sequences.' -Level ([PstuiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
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
                Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Failed restoring Console properties.' -Level ([PstuiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
            }
            $this.HasSavedConsoleState = $false
        }

        $null = $script:PSTUIActiveBackends.Remove($this)
        $this.IsInitialized = $false
    }

    [void] Draw([System.Collections.Generic.List[PstuiDiffUpdate]]$updates) {
        if ($null -eq $updates -or $updates.Count -eq 0) { return }
        if ($this.Capabilities.SupportsAnsiVt) {
            $batch = [PstuiAnsiProtocol]::RenderDiffBatch($updates, $this.Capabilities)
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
            Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'Console Out.Flush warning.' -Level ([PstuiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
        }
    }

    [void] ClearRegion([PstuiClearType]$clearType) {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::ClearRegion($clearType))
            $this.Flush()
        }
        elseif ($this.Capabilities.IsInteractive -and $clearType -eq [PstuiClearType]::All) {
            try { [System.Console]::Clear() } catch { $null = $_ }
        }
    }

    [void] HideCursor() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::HideCursor())
        }
    }

    [void] ShowCursor() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::ShowCursor())
        }
    }

    [PstuiPosition] GetCursorPosition() {
        try {
            if ($this.Capabilities.IsInteractive) {
                return [PstuiPosition]::new([System.Console]::CursorLeft, [System.Console]::CursorTop)
            }
        }
        catch {
            Write-PSTUIDiagnosticInternal -Category 'ConsoleBackend' -Message 'GetCursorPosition failed.' -Level ([PstuiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
        }
        return [PstuiPosition]::new(0, 0)
    }

    [void] SetCursorPosition([int]$x, [int]$y) {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::MoveTo($x, $y))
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
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::SaveCursor())
            return $true
        }
        return $false
    }

    [void] RestoreCursorPosition() {
        if ($this.Capabilities.SupportsAnsiVt) {
            $null = $this.OutBuffer.Append([PstuiAnsiProtocol]::RestoreCursor())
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
            [System.Console]::Write([PstuiAnsiProtocol]::SetTitle($title))
        }
    }

    [PstuiSize] GetSize() {
        return Get-PSTUISafeConsoleSize
    }

    [object] PollEvent([int]$timeoutMs) {
        if (-not $this.Capabilities.IsInteractive) {
            return $null
        }
        if ($null -eq $this.InputReader) {
            $this.InputReader = [PstuiInputReader]::new()
        }
        return $this.InputReader.ReadConsoleEvent($timeoutMs)
    }
}

