# Focus ring and modal focus trapping manager

class PsterminalUiFocusManager {
    [System.Collections.Generic.List[string]]$RegisteredIds
    [string]$FocusedId
    hidden [System.Collections.Generic.Stack[hashtable]]$TrapStack

    PsterminalUiFocusManager() {
        $this.RegisteredIds = [System.Collections.Generic.List[string]]::new()
        $this.FocusedId = ''
        $this.TrapStack = [System.Collections.Generic.Stack[hashtable]]::new()
    }

    [void] Register([string]$id) {
        if ([string]::IsNullOrWhiteSpace($id)) { return }
        if (-not $this.RegisteredIds.Contains($id)) {
            $this.RegisteredIds.Add($id)
            if ([string]::IsNullOrEmpty($this.FocusedId)) {
                $this.FocusedId = $id
            }
        }
    }

    [void] SetFocusOrder([string[]]$ids) {
        $this.RegisteredIds.Clear()
        if ($null -ne $ids) {
            foreach ($id in $ids) {
                if (-not [string]::IsNullOrWhiteSpace($id) -and (-not $this.RegisteredIds.Contains($id))) {
                    $this.RegisteredIds.Add($id)
                }
            }
        }
        if ($this.RegisteredIds.Count -eq 0) {
            $this.FocusedId = ''
        }
        elseif (-not $this.RegisteredIds.Contains($this.FocusedId)) {
            $this.FocusedId = $this.RegisteredIds[0]
        }
    }

    [void] Unregister([string]$id) {
        $null = $this.RegisteredIds.Remove($id)
        if ($this.FocusedId -eq $id) {
            $this.FocusedId = if ($this.RegisteredIds.Count -gt 0) { $this.RegisteredIds[0] } else { '' }
        }
    }

    [void] Clear() {
        $this.RegisteredIds.Clear()
        $this.FocusedId = ''
        $this.TrapStack.Clear()
    }

    [bool] IsFocused([string]$id) {
        return (-not [string]::IsNullOrEmpty($id)) -and ($this.FocusedId -eq $id)
    }

    [bool] Focus([string]$id) {
        if ([string]::IsNullOrWhiteSpace($id)) { return $false }
        $scope = $this.ActiveIds()
        if ($scope.Contains($id)) {
            $this.FocusedId = $id
            return $true
        }
        return $false
    }

    [void] PushTrap([string[]]$ids) {
        $list = [System.Collections.Generic.List[string]]::new()
        if ($null -ne $ids) {
            foreach ($id in $ids) {
                if (-not [string]::IsNullOrWhiteSpace($id) -and (-not $list.Contains($id))) {
                    $list.Add($id)
                }
            }
        }
        $this.TrapStack.Push(@{
            PreviousFocus = $this.FocusedId
            AllowedIds    = $list
        })
        if ($list.Count -gt 0) {
            $this.FocusedId = $list[0]
        }
    }

    [void] PopTrap() {
        if ($this.TrapStack.Count -eq 0) { return }
        $entry = $this.TrapStack.Pop()
        $prev = [string]$entry.PreviousFocus
        if (-not [string]::IsNullOrEmpty($prev) -and $this.ActiveIds().Contains($prev)) {
            $this.FocusedId = $prev
        }
        elseif ($this.ActiveIds().Count -gt 0) {
            $this.FocusedId = $this.ActiveIds()[0]
        }
        else {
            $this.FocusedId = ''
        }
    }

    hidden [System.Collections.Generic.List[string]] ActiveIds() {
        if ($this.TrapStack.Count -gt 0) {
            return $this.TrapStack.Peek().AllowedIds
        }
        return $this.RegisteredIds
    }

    [string] FocusNext() {
        $active = $this.ActiveIds()
        if ($active.Count -eq 0) { return '' }
        $idx = $active.IndexOf($this.FocusedId)
        $nextIdx = if ($idx -lt 0) { 0 } else { ($idx + 1) % $active.Count }
        $this.FocusedId = $active[$nextIdx]
        return $this.FocusedId
    }

    [string] FocusPrevious() {
        $active = $this.ActiveIds()
        if ($active.Count -eq 0) { return '' }
        $idx = $active.IndexOf($this.FocusedId)
        $prevIdx = if ($idx -le 0) { $active.Count - 1 } else { $idx - 1 }
        $this.FocusedId = $active[$prevIdx]
        return $this.FocusedId
    }

    [bool] HandleFocusKey([PsterminalUiKeyEvent]$keyEvent) {
        if ($null -eq $keyEvent) { return $false }
        if ($keyEvent.Key -eq [PsterminalUiKey]::Tab -and (-not $keyEvent.HasShift())) {
            $null = $this.FocusNext()
            return $true
        }
        if ($keyEvent.Key -eq [PsterminalUiKey]::BackTab -or ($keyEvent.Key -eq [PsterminalUiKey]::Tab -and $keyEvent.HasShift())) {
            $null = $this.FocusPrevious()
            return $true
        }
        return $false
    }
}
