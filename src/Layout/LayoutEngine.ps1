# Responsive constraint-priority layout engine with flex modes, spacing, and bounded caching

class PstuiLayoutSolution {
    [PstuiRect[]]$Areas
    [PstuiRect[]]$Spacers

    PstuiLayoutSolution([PstuiRect[]]$areas, [PstuiRect[]]$spacers) {
        $this.Areas = $areas
        $this.Spacers = $spacers
    }
}

class PstuiLayout {
    [PstuiDirection]$Direction
    [PstuiConstraint[]]$Constraints
    [PstuiMargin]$Margin
    [PstuiFlex]$Flex
    [PstuiSpacing]$Spacing

    hidden static [int]$MaxCacheSize = 500
    hidden static [System.Collections.Generic.Dictionary[string, PstuiLayoutSolution]]$Cache = [System.Collections.Generic.Dictionary[string, PstuiLayoutSolution]]::new()
    hidden static [System.Collections.Generic.Queue[string]]$CacheOrder = [System.Collections.Generic.Queue[string]]::new()

    PstuiLayout() {
        $this.Direction = [PstuiDirection]::Vertical
        $this.Constraints = @()
        $this.Margin = [PstuiMargin]::new(0, 0)
        $this.Flex = [PstuiFlex]::Start
        $this.Spacing = [PstuiSpacing]::new(0)
    }

    PstuiLayout([PstuiDirection]$direction, [PstuiConstraint[]]$constraints) {
        $this.Direction = $direction
        if ($null -eq $constraints) { $this.Constraints = [PstuiConstraint[]]::new(0) }
        else { $this.Constraints = $constraints }
        $this.Margin = [PstuiMargin]::new(0, 0)
        $this.Flex = [PstuiFlex]::Start
        $this.Spacing = [PstuiSpacing]::new(0)
    }

    static [void] ClearCache() {
        [PstuiLayout]::Cache.Clear()
        [PstuiLayout]::CacheOrder.Clear()
    }

    static [void] SetCacheSize([int]$size) {
        [PstuiLayout]::MaxCacheSize = [Math]::Max(0, $size)
        [PstuiLayout]::ClearCache()
    }

    static [PstuiLayout] Vertical([PstuiConstraint[]]$constraints) {
        return [PstuiLayout]::new([PstuiDirection]::Vertical, $constraints)
    }

    static [PstuiLayout] Horizontal([PstuiConstraint[]]$constraints) {
        return [PstuiLayout]::new([PstuiDirection]::Horizontal, $constraints)
    }

    [PstuiLayout] WithMargin([int]$horizontal, [int]$vertical) {
        $this.Margin = [PstuiMargin]::new($horizontal, $vertical)
        return $this
    }

    [PstuiLayout] WithFlex([PstuiFlex]$flex) {
        $this.Flex = $flex
        return $this
    }

    [PstuiLayout] WithSpacing([int]$spacing) {
        $this.Spacing = [PstuiSpacing]::new($spacing)
        return $this
    }

    hidden [string] BuildCacheKey([PstuiRect]$area) {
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

    [PstuiRect[]] Split([PstuiRect]$area) {
        return $this.SplitWithSpacers($area).Areas
    }

    [PstuiRect[]] Spacers([PstuiRect]$area) {
        return $this.SplitWithSpacers($area).Spacers
    }

    [PstuiLayoutSolution] SplitWithSpacers([PstuiRect]$area) {
        if ($null -eq $area) { $area = [PstuiRect]::Zero() }
        if ([PstuiLayout]::MaxCacheSize -gt 0) {
            $key = $this.BuildCacheKey($area)
            $cached = $null
            if ([PstuiLayout]::Cache.TryGetValue($key, [ref]$cached)) {
                return $cached
            }
            $solution = $this.Solve($area)
            if ([PstuiLayout]::CacheOrder.Count -ge [PstuiLayout]::MaxCacheSize) {
                $oldest = [PstuiLayout]::CacheOrder.Dequeue()
                $null = [PstuiLayout]::Cache.Remove($oldest)
            }
            [PstuiLayout]::Cache[$key] = $solution
            [PstuiLayout]::CacheOrder.Enqueue($key)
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

    hidden [PstuiLayoutSolution] Solve([PstuiRect]$area) {
        $inner = $area.Inner($this.Margin)
        $n = $this.Constraints.Length
        if ($n -eq 0) {
            $emptySpacer = if ($this.Direction -eq [PstuiDirection]::Horizontal) {
                [PstuiRect]::new($inner.X, $inner.Y, $inner.Width, $inner.Height)
            }
            else {
                [PstuiRect]::new($inner.X, $inner.Y, $inner.Width, $inner.Height)
            }
            return [PstuiLayoutSolution]::new(@(), @($emptySpacer))
        }

        $isHoriz = ($this.Direction -eq [PstuiDirection]::Horizontal)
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
                ([PstuiConstraintKind]::Min) {
                    $segMins[$i] = $c.Value
                    if ($this.Flex -ne [PstuiFlex]::Legacy) {
                        $isGrowable[$i] = $true
                        $growWeights[$i] = 1.0
                    }
                }
                ([PstuiConstraintKind]::Max) {
                    $segMaxs[$i] = $c.Value
                }
                ([PstuiConstraintKind]::Fill) {
                    $isGrowable[$i] = $true
                    $growWeights[$i] = [Math]::Max(1e-6, [double]$c.Value)
                }
            }
        }

        $remaining = $segmentBudget

        # Tier 1: Min constraints (highest priority)
        $minTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) { $minTargets[$i] = [double]$segMins[$i] }
        $minAlloc = [PstuiLayout]::AllocateIntegerProportionally($minTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $minAlloc[$i]
            $remaining -= $minAlloc[$i]
        }

        # Tier 2: Max constraints (prefer up to Max(m) when space allows; priority 2 after Min)
        $maxTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PstuiConstraintKind]::Max) {
                $maxTargets[$i] = [double][Math]::Max(0, $this.Constraints[$i].Value - $segSizes[$i])
            }
        }
        $maxAlloc = [PstuiLayout]::AllocateIntegerProportionally($maxTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $maxAlloc[$i]
            $remaining -= $maxAlloc[$i]
        }

        # Tier 3: Length constraints
        $lenTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PstuiConstraintKind]::Length) {
                $lenTargets[$i] = [double][Math]::Max(0, $this.Constraints[$i].Value - $segSizes[$i])
            }
        }
        $lenAlloc = [PstuiLayout]::AllocateIntegerProportionally($lenTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $lenAlloc[$i]
            $remaining -= $lenAlloc[$i]
        }

        # Tier 4: Percentage constraints
        $pctTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            if ($this.Constraints[$i].Kind -eq [PstuiConstraintKind]::Percentage) {
                $desired = ($proportionBase * [Math]::Min(100, $this.Constraints[$i].Value)) / 100.0
                $pctTargets[$i] = [Math]::Max(0.0, $desired - $segSizes[$i])
            }
        }
        $pctAlloc = [PstuiLayout]::AllocateIntegerProportionally($pctTargets, $remaining)
        for ($i = 0; $i -lt $n; $i++) {
            $segSizes[$i] += $pctAlloc[$i]
            $remaining -= $pctAlloc[$i]
        }

        # Tier 5: Ratio constraints
        $ratioTargets = [double[]]::new($n)
        for ($i = 0; $i -lt $n; $i++) {
            $c = $this.Constraints[$i]
            if ($c.Kind -eq [PstuiConstraintKind]::Ratio) {
                $desired = ($proportionBase * [double]$c.Numerator) / [double][Math]::Max(1, $c.Denominator)
                $ratioTargets[$i] = [Math]::Max(0.0, $desired - $segSizes[$i])
            }
        }
        $ratioAlloc = [PstuiLayout]::AllocateIntegerProportionally($ratioTargets, $remaining)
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
                $fillAlloc = [PstuiLayout]::AllocateIntegerProportionally($fillTargets, $remaining)
                for ($i = 0; $i -lt $n; $i++) {
                    $segSizes[$i] += $fillAlloc[$i]
                    $remaining -= $fillAlloc[$i]
                }
            }
        }

        # Distribute any leftover excess according to Flex
        if ($remaining -gt 0) {
            switch ($this.Flex) {
                ([PstuiFlex]::Legacy) {
                    # Stretch the lowest-priority constraint, preferring the last occurrence
                    $bestIdx = $n - 1
                    $bestPriority = -1
                    for ($i = 0; $i -lt $n; $i++) {
                        $p = switch ($this.Constraints[$i].Kind) {
                            ([PstuiConstraintKind]::Min) { 1 }
                            ([PstuiConstraintKind]::Max) { 2 }
                            ([PstuiConstraintKind]::Length) { 3 }
                            ([PstuiConstraintKind]::Percentage) { 4 }
                            ([PstuiConstraintKind]::Ratio) { 5 }
                            ([PstuiConstraintKind]::Fill) { 6 }
                        }
                        if ($p -ge $bestPriority) {
                            $bestPriority = $p
                            $bestIdx = $i
                        }
                    }
                    $segSizes[$bestIdx] += $remaining
                    $remaining = 0
                }
                ([PstuiFlex]::Start) {
                    $spacerSizes[$spacerCount - 1] += $remaining
                }
                ([PstuiFlex]::End) {
                    $spacerSizes[0] += $remaining
                }
                ([PstuiFlex]::Center) {
                    $left = [int][Math]::Floor($remaining / 2.0)
                    $right = $remaining - $left
                    $spacerSizes[0] += $left
                    $spacerSizes[$spacerCount - 1] += $right
                }
                ([PstuiFlex]::SpaceBetween) {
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
                ([PstuiFlex]::SpaceEvenly) {
                    $per = [int][Math]::Floor($remaining / [double]$spacerCount)
                    $rem = $remaining % $spacerCount
                    for ($s = 0; $s -lt $spacerCount; $s++) {
                        $spacerSizes[$s] += $per + $(if ($s -lt $rem) { 1 } else { 0 })
                    }
                }
                ([PstuiFlex]::SpaceAround) {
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
                        $extra = [PstuiLayout]::AllocateIntegerProportionally($wTargets, $remaining)
                        for ($s = 0; $s -lt $spacerCount; $s++) {
                            $spacerSizes[$s] += $extra[$s]
                        }
                    }
                }
            }
        }

        # Convert segment and spacer sizes into concrete PstuiRect objects
        $areaRects = [PstuiRect[]]::new($n)
        $spacerRects = [PstuiRect[]]::new($spacerCount)
        $cursor = $axisStart

        for ($i = 0; $i -lt $n; $i++) {
            $spLen = $spacerSizes[$i]
            if ($spLen -ge 0) {
                $spacerRects[$i] = if ($isHoriz) {
                    [PstuiRect]::new($cursor, $crossStart, $spLen, $crossSize)
                }
                else {
                    [PstuiRect]::new($crossStart, $cursor, $crossSize, $spLen)
                }
            }
            else {
                # Overlap spacer has zero-extent marker at clamped position
                $spacerRects[$i] = if ($isHoriz) {
                    [PstuiRect]::new([Math]::Max($axisStart, $cursor + $spLen), $crossStart, 0, $crossSize)
                }
                else {
                    [PstuiRect]::new($crossStart, [Math]::Max($axisStart, $cursor + $spLen), $crossSize, 0)
                }
            }
            $cursor += $spLen
            if ($cursor -lt $axisStart) { $cursor = $axisStart }

            $segLen = [Math]::Max(0, $segSizes[$i])
            $areaRects[$i] = if ($isHoriz) {
                [PstuiRect]::new($cursor, $crossStart, $segLen, $crossSize)
            }
            else {
                [PstuiRect]::new($crossStart, $cursor, $crossSize, $segLen)
            }
            $cursor += $segLen
        }

        $lastSp = [Math]::Max(0, $spacerSizes[$spacerCount - 1])
        $spacerRects[$spacerCount - 1] = if ($isHoriz) {
            [PstuiRect]::new($cursor, $crossStart, $lastSp, $crossSize)
        }
        else {
            [PstuiRect]::new($crossStart, $cursor, $crossSize, $lastSp)
        }

        return [PstuiLayoutSolution]::new($areaRects, $spacerRects)
    }
}

