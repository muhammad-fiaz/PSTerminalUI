# Responsive constraint-priority layout engine with flex modes, spacing, and bounded caching

class PsterminalUiLayoutSolution {
    [PsterminalUiRect[]]$Areas
    [PsterminalUiRect[]]$Spacers

    PsterminalUiLayoutSolution([PsterminalUiRect[]]$areas, [PsterminalUiRect[]]$spacers) {
        $this.Areas = $areas
        $this.Spacers = $spacers
    }
}

class PsterminalUiLayout {
    [PsterminalUiDirection]$Direction
    [PsterminalUiConstraint[]]$Constraints
    [PsterminalUiMargin]$Margin
    [PsterminalUiFlex]$Flex
    [PsterminalUiSpacing]$Spacing

    hidden static [int]$MaxCacheSize = 500
    hidden static [System.Collections.Generic.Dictionary[string, PsterminalUiLayoutSolution]]$Cache = [System.Collections.Generic.Dictionary[string, PsterminalUiLayoutSolution]]::new()
    hidden static [System.Collections.Generic.Queue[string]]$CacheOrder = [System.Collections.Generic.Queue[string]]::new()

    PsterminalUiLayout() {
        $this.Direction = [PsterminalUiDirection]::Vertical
        $this.Constraints = @()
        $this.Margin = [PsterminalUiMargin]::new(0, 0)
        $this.Flex = [PsterminalUiFlex]::Start
        $this.Spacing = [PsterminalUiSpacing]::new(0)
    }

    PsterminalUiLayout([PsterminalUiDirection]$direction, [PsterminalUiConstraint[]]$constraints) {
        $this.Direction = $direction
        if ($null -eq $constraints) { $this.Constraints = [PsterminalUiConstraint[]]::new(0) }
        else { $this.Constraints = $constraints }
        $this.Margin = [PsterminalUiMargin]::new(0, 0)
        $this.Flex = [PsterminalUiFlex]::Start
        $this.Spacing = [PsterminalUiSpacing]::new(0)
    }

    static [void] ClearCache() {
        [PsterminalUiLayout]::Cache.Clear()
        [PsterminalUiLayout]::CacheOrder.Clear()
    }

    static [void] SetCacheSize([int]$size) {
        [PsterminalUiLayout]::MaxCacheSize = [Math]::Max(0, $size)
        [PsterminalUiLayout]::ClearCache()
    }

    static [PsterminalUiLayout] Vertical([PsterminalUiConstraint[]]$constraints) {
        return [PsterminalUiLayout]::new([PsterminalUiDirection]::Vertical, $constraints)
    }

    static [PsterminalUiLayout] Horizontal([PsterminalUiConstraint[]]$constraints) {
        return [PsterminalUiLayout]::new([PsterminalUiDirection]::Horizontal, $constraints)
    }

    [PsterminalUiLayout] WithMargin([int]$horizontal, [int]$vertical) {
        $this.Margin = [PsterminalUiMargin]::new($horizontal, $vertical)
        return $this
    }

    [PsterminalUiLayout] WithFlex([PsterminalUiFlex]$flex) {
        $this.Flex = $flex
        return $this
    }

    [PsterminalUiLayout] WithSpacing([int]$spacing) {
        $this.Spacing = [PsterminalUiSpacing]::new($spacing)
        return $this
    }

    hidden [string] BuildCacheKey([PsterminalUiRect]$area) {
        $sb = [System.Text.StringBuilder]::new(64)
        $null = $sb.Append($area.X).Append(',').Append($area.Y).Append(',').Append($area.Width).Append(',').Append($area.Height)
        $null = $sb.Append('|').Append([int]$this.Direction).Append('|').Append([int]$this.Flex)
        $null = $sb.Append('|').Append($this.Margin.Horizontal).Append(',').Append($this.Margin.Vertical)
        $null = $sb.Append('|').Append($this.Spacing.SignedValue()).Append('|')
        foreach ($c in $this.Constraints) {
            $null = $sb.Append($c.GetCacheKey()).Append(';')
        }
        return $sb.ToString()
    }

    [PsterminalUiRect[]] Split([PsterminalUiRect]$area) {
        return $this.SplitWithSpacers($area).Areas
    }

    [PsterminalUiRect[]] Spacers([PsterminalUiRect]$area) {
        return $this.SplitWithSpacers($area).Spacers
    }

    [PsterminalUiLayoutSolution] SplitWithSpacers([PsterminalUiRect]$area) {
        if ($null -eq $area) { $area = [PsterminalUiRect]::Zero() }
        if ([PsterminalUiLayout]::MaxCacheSize -gt 0) {
            $key = $this.BuildCacheKey($area)
            $cached = $null
            if ([PsterminalUiLayout]::Cache.TryGetValue($key, [ref]$cached)) {
                return $cached
            }
            $solution = $this.Solve($area)
            if ([PsterminalUiLayout]::CacheOrder.Count -ge [PsterminalUiLayout]::MaxCacheSize) {
                $oldest = [PsterminalUiLayout]::CacheOrder.Dequeue()
                $null = [PsterminalUiLayout]::Cache.Remove($oldest)
            }
            [PsterminalUiLayout]::Cache[$key] = $solution
            [PsterminalUiLayout]::CacheOrder.Enqueue($key)
            return $solution
        }
        return $this.Solve($area)
    }

    hidden static [int[]] AllocateIntegerProportionally([double[]]$desired, [int]$budget) {
        $n = $desired.Length
        $result = [int[]]::new($n)
        if ($n -eq 0 -or $budget -le 0) { return $result }

        $sum = 0.0
        for ($i = 0; $i -lt $n; $i++) {
            if ($desired[$i] -gt 0) { $sum += $desired[$i] }
        }
        if ($sum -le 0.0) { return $result }

        $scale = if ($sum -gt $budget) { [double]$budget / $sum } else { 1.0 }
        $remainders = [System.Collections.Generic.List[PSCustomObject]]::new($n)
        $allocated = 0

        for ($i = 0; $i -lt $n; $i++) {
            $exact = [Math]::Max(0.0, $desired[$i] * $scale)
            $floored = [int][Math]::Floor($exact)
            $result[$i] = $floored
            $allocated += $floored
            $remainders.Add([PSCustomObject]@{ Index = $i; Rem = ($exact - $floored) })
        }

        $targetTotal = [Math]::Min($budget, [int][Math]::Round($sum * $scale))
        $leftover = $targetTotal - $allocated
        if ($leftover -gt 0) {
            $sorted = $remainders | Sort-Object -Property @{ Expression = 'Rem'; Descending = $true }, @{ Expression = 'Index'; Descending = $false }
            $idx = 0
            while ($leftover -gt 0 -and $idx -lt $sorted.Count) {
                $result[$sorted[$idx].Index] += 1
                $leftover--
                $idx++
            }
        }
        return $result
    }

    hidden [PsterminalUiLayoutSolution] Solve([PsterminalUiRect]$area) {
        $inner = $area.Inner($this.Margin)
        $n = $this.Constraints.Length
        if ($n -eq 0) {
            $emptySpacer = if ($this.Direction -eq [PsterminalUiDirection]::Horizontal) {
                [PsterminalUiRect]::new($inner.X, $inner.Y, $inner.Width, $inner.Height)
            }
            else {
                [PsterminalUiRect]::new($inner.X, $inner.Y, $inner.Width, $inner.Height)
            }
            return [PsterminalUiLayoutSolution]::new(@(), @($emptySpacer))
        }

        $isHoriz = ($this.Direction -eq [PsterminalUiDirection]::Horizontal)
        $axisStart = if ($isHoriz) { $inner.X } else { $inner.Y }
        $axisSize = if ($isHoriz) { $inner.Width } else { $inner.Height }
        $crossStart = if ($isHoriz) { $inner.Y } else { $inner.X }
        $crossSize = if ($isHoriz) { $inner.Height } else { $inner.Width }

        $spacerCount = $n + 1
        $interCount = [Math]::Max(0, $n - 1)
        $signedSpacing = $this.Spacing.SignedValue()

        # Fixed spacing clamped if positive spacing exceeds total axis size
        $spacerSizes = [int[]]::new($spacerCount)
        $fixedInterSpace = 0
        if ($interCount -gt 0) {
            if ($signedSpacing -ge 0) {
                $desiredInter = $signedSpacing * $interCount
                if ($desiredInter -le $axisSize) {
                    for ($s = 1; $s -lt $spacerCount - 1; $s++) { $spacerSizes[$s] = $signedSpacing }
                    $fixedInterSpace = $desiredInter
                }
                else {
                    $baseGap = [int][Math]::Floor($axisSize / [double]$interCount)
                    $remGap = $axisSize % $interCount
                    for ($s = 1; $s -lt $spacerCount - 1; $s++) {
                        $spacerSizes[$s] = $baseGap + $(if (($s - 1) -lt $remGap) { 1 } else { 0 })
                    }
                    $fixedInterSpace = $axisSize
                }
            }
            else {
                for ($s = 1; $s -lt $spacerCount - 1; $s++) { $spacerSizes[$s] = $signedSpacing }
                $fixedInterSpace = $signedSpacing * $interCount
            }
        }

        $segmentBudget = [Math]::Max(0, $axisSize - $fixedInterSpace)
        $proportionBase = [double][Math]::Max(0, $axisSize - ($signedSpacing * $interCount))

        $segSizes = [int[]]::new($n)
        $segMins = [int[]]::new($n)
        $segMaxs = [int[]]::new($n)
        $isGrowable = [bool[]]::new($n)
        $growWeights = [double[]]::new($n)

        for ($i = 0; $i -lt $n; $i++) {
            $segMaxs[$i] = [int]::MaxValue
            $c = $this.Constraints[$i]
            switch ($c.Kind) {
                ([PsterminalUiConstraintKind]::Min) {
                    $segMins[$i] = $c.Value
                    if ($this.Flex -ne [PsterminalUiFlex]::Legacy) {
                        $isGrowable[$i] = $true
                        $growWeights[$i] = 1.0
                    }
                }
                ([PsterminalUiConstraintKind]::Max) {
                    $segMaxs[$i] = $c.Value
                }
                ([PsterminalUiConstraintKind]::Fill) {
                    $isGrowable[$i] = $true
                    $growWeights[$i] = [Math]::Max(1e-6, [double]$c.Value)
                }
            }
        }

        $remaining = $segmentBudget

        # Tier 1: Min constraints (highest priority)
        $minTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) { $minTargets[$i] = [double]$segMins[$i] }
        $minAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($minTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $minAlloc[$i]
            $remaining -= $minAlloc[$i]
        }

        # Tier 2: Max constraints (prefer up to Max(m) when space allows; priority 2 after Min)
        $maxTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PsterminalUiConstraintKind]::Max) {
                $maxTargets[$i] = [double][Math]::Max(0, $this.Constraints[$i].Value - $segSizes[$i])
            }
        }
        $maxAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($maxTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $maxAlloc[$i]
            $remaining -= $maxAlloc[$i]
        }

        # Tier 3: Length constraints
        $lenTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PsterminalUiConstraintKind]::Length) {
                $lenTargets[$i] = [double][Math]::Max(0, $this.Constraints[$i].Value - $segSizes[$i])
            }
        }
        $lenAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($lenTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $lenAlloc[$i]
            $remaining -= $lenAlloc[$i]
        }

        # Tier 4: Percentage constraints
        $pctTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PsterminalUiConstraintKind]::Percentage) {
                $desired = ($proportionBase * [Math]::Min(100, $this.Constraints[$i].Value)) / 100.0
                $pctTargets[$i] = [Math]::Max(0.0, $desired - $segSizes[$i])
            }
        }
        $pctAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($pctTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $pctAlloc[$i]
            $remaining -= $pctAlloc[$i]
        }

        # Tier 5: Ratio constraints
        $ratioTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            $c = $this.Constraints[$i]
            if ($c.Kind -eq [PsterminalUiConstraintKind]::Ratio) {
                $desired = ($proportionBase * [double]$c.Numerator) / [double][Math]::Max(1, $c.Denominator)
                $ratioTargets[$i] = [Math]::Max(0.0, $desired - $segSizes[$i])
            }
        }
        $ratioAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($ratioTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $ratioAlloc[$i]
            $remaining -= $ratioAlloc[$i]
        }

        # Tier 6: Fill (and Min in non-Legacy flex) consume any remaining space
        $hasGrowable = $false
        for ($i = 0; $i -lt $n; $i++) {
            if ($isGrowable[$i]) { $hasGrowable = $true; break }
        }

        if ($remaining -gt 0 -and $hasGrowable) {
            $fillTargets = [double[]]::new($n)
            $weightSum = 0.0
            for ($i = 0; $i -lt $n; $i++) {
                if ($isGrowable[$i]) { $weightSum += $growWeights[$i] }
            }
            if ($weightSum -gt 0.0) {
                for ($i = 0; $i -lt $n; $i++) {
                    if ($isGrowable[$i]) {
                        $fillTargets[$i] = ($remaining * $growWeights[$i]) / $weightSum
                    }
                }
                $fillAlloc = [PsterminalUiLayout]::AllocateIntegerProportionally($fillTargets, $remaining)
                for ($i = 0; $i -lt $n; $i++) {
                    $segSizes[$i] += $fillAlloc[$i]
                    $remaining -= $fillAlloc[$i]
                }
            }
        }

        # Distribute any leftover excess according to Flex
        if ($remaining -gt 0) {
            switch ($this.Flex) {
                ([PsterminalUiFlex]::Legacy) {
                    # Stretch the lowest-priority constraint, preferring the last occurrence
                    $bestIdx = $n - 1
                    $bestPriority = -1
                    for ($i = 0; $i -lt $n; $i++) {
                        $p = switch ($this.Constraints[$i].Kind) {
                            ([PsterminalUiConstraintKind]::Min) { 1 }
                            ([PsterminalUiConstraintKind]::Max) { 2 }
                            ([PsterminalUiConstraintKind]::Length) { 3 }
                            ([PsterminalUiConstraintKind]::Percentage) { 4 }
                            ([PsterminalUiConstraintKind]::Ratio) { 5 }
                            ([PsterminalUiConstraintKind]::Fill) { 6 }
                        }
                        if ($p -ge $bestPriority) {
                            $bestPriority = $p
                            $bestIdx = $i
                        }
                    }
                    $segSizes[$bestIdx] += $remaining
                    $remaining = 0
                }
                ([PsterminalUiFlex]::Start) {
                    $spacerSizes[$spacerCount - 1] += $remaining
                }
                ([PsterminalUiFlex]::End) {
                    $spacerSizes[0] += $remaining
                }
                ([PsterminalUiFlex]::Center) {
                    $left = [int][Math]::Floor($remaining / 2.0)
                    $right = $remaining - $left
                    $spacerSizes[0] += $left
                    $spacerSizes[$spacerCount - 1] += $right
                }
                ([PsterminalUiFlex]::SpaceBetween) {
                    if ($n -eq 1) {
                        $spacerSizes[1] += $remaining
                    }
                    else {
                        $gaps = $n - 1
                        $per = [int][Math]::Floor($remaining / [double]$gaps)
                        $rem = $remaining % $gaps
                        for ($g = 1; $g -le $gaps; $g++) {
                            $spacerSizes[$g] += $per + $(if (($g - 1) -lt $rem) { 1 } else { 0 })
                        }
                    }
                }
                ([PsterminalUiFlex]::SpaceEvenly) {
                    $per = [int][Math]::Floor($remaining / [double]$spacerCount)
                    $rem = $remaining % $spacerCount
                    for ($s = 0; $s -lt $spacerCount; $s++) {
                        $spacerSizes[$s] += $per + $(if ($s -lt $rem) { 1 } else { 0 })
                    }
                }
                ([PsterminalUiFlex]::SpaceAround) {
                    if ($n -eq 1) {
                        $left = [int][Math]::Floor($remaining / 2.0)
                        $spacerSizes[0] += $left
                        $spacerSizes[1] += ($remaining - $left)
                    }
                    else {
                        $weights = [double[]]::new($spacerCount)
                        $weights[0] = 1.0
                        $weights[$spacerCount - 1] = 1.0
                        for ($s = 1; $s -lt $spacerCount - 1; $s++) { $weights[$s] = 2.0 }
                        $wTargets = [double[]]::new($spacerCount)
                        $totalW = 2.0 * $n
                        for ($s = 0; $s -lt $spacerCount; $s++) {
                            $wTargets[$s] = ($remaining * $weights[$s]) / $totalW
                        }
                        $extra = [PsterminalUiLayout]::AllocateIntegerProportionally($wTargets, $remaining)
                        for ($s = 0; $s -lt $spacerCount; $s++) {
                            $spacerSizes[$s] += $extra[$s]
                        }
                    }
                }
            }
        }

        # Convert segment and spacer sizes into concrete PsterminalUiRect objects
        $areaRects = [PsterminalUiRect[]]::new($n)
        $spacerRects = [PsterminalUiRect[]]::new($spacerCount)
        $cursor = $axisStart

        for ($i = 0; $i -lt $n; $i++) {
            $spLen = $spacerSizes[$i]
            if ($spLen -ge 0) {
                $spacerRects[$i] = if ($isHoriz) {
                    [PsterminalUiRect]::new($cursor, $crossStart, $spLen, $crossSize)
                }
                else {
                    [PsterminalUiRect]::new($crossStart, $cursor, $crossSize, $spLen)
                }
            }
            else {
                # Overlap spacer has zero-extent marker at clamped position
                $spacerRects[$i] = if ($isHoriz) {
                    [PsterminalUiRect]::new([Math]::Max($axisStart, $cursor + $spLen), $crossStart, 0, $crossSize)
                }
                else {
                    [PsterminalUiRect]::new($crossStart, [Math]::Max($axisStart, $cursor + $spLen), $crossSize, 0)
                }
            }
            $cursor += $spLen
            if ($cursor -lt $axisStart) { $cursor = $axisStart }

            $segLen = [Math]::Max(0, $segSizes[$i])
            $areaRects[$i] = if ($isHoriz) {
                [PsterminalUiRect]::new($cursor, $crossStart, $segLen, $crossSize)
            }
            else {
                [PsterminalUiRect]::new($crossStart, $cursor, $crossSize, $segLen)
            }
            $cursor += $segLen
        }

        $lastSp = [Math]::Max(0, $spacerSizes[$spacerCount - 1])
        $spacerRects[$spacerCount - 1] = if ($isHoriz) {
            [PsterminalUiRect]::new($cursor, $crossStart, $lastSp, $crossSize)
        }
        else {
            [PsterminalUiRect]::new($crossStart, $cursor, $crossSize, $lastSp)
        }

        return [PsterminalUiLayoutSolution]::new($areaRects, $spacerRects)
    }
}

