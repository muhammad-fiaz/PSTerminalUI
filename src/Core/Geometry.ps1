# Spatial geometry types: Position, Size, Margin, Padding, and Rect

class PstuiPosition {
    [int]$X
    [int]$Y

    PstuiPosition() {
        $this.X = 0
        $this.Y = 0
    }

    PstuiPosition([int]$x, [int]$y) {
        $this.X = [Math]::Max(0, $x)
        $this.Y = [Math]::Max(0, $y)
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiPosition]) { return $false }
        return $this.X -eq $other.X -and $this.Y -eq $other.Y
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine($this.X, $this.Y)
    }

    [string] ToString() {
        return "($($this.X), $($this.Y))"
    }
}

class PstuiSize {
    [int]$Width
    [int]$Height

    PstuiSize() {
        $this.Width = 0
        $this.Height = 0
    }

    PstuiSize([int]$width, [int]$height) {
        $this.Width = [Math]::Max(0, $width)
        $this.Height = [Math]::Max(0, $height)
    }

    [long] Area() {
        return [long]$this.Width * [long]$this.Height
    }

    [bool] IsEmpty() {
        return $this.Width -le 0 -or $this.Height -le 0
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiSize]) { return $false }
        return $this.Width -eq $other.Width -and $this.Height -eq $other.Height
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine($this.Width, $this.Height)
    }

    [string] ToString() {
        return "$($this.Width)x$($this.Height)"
    }
}

class PstuiMargin {
    [int]$Horizontal
    [int]$Vertical

    PstuiMargin() {
        $this.Horizontal = 0
        $this.Vertical = 0
    }

    PstuiMargin([int]$horizontal, [int]$vertical) {
        $this.Horizontal = [Math]::Max(0, $horizontal)
        $this.Vertical = [Math]::Max(0, $vertical)
    }

    static [PstuiMargin] Uniform([int]$value) {
        return [PstuiMargin]::new($value, $value)
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiMargin]) { return $false }
        return $this.Horizontal -eq $other.Horizontal -and $this.Vertical -eq $other.Vertical
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine($this.Horizontal, $this.Vertical)
    }
}

class PstuiPadding {
    [int]$Left
    [int]$Right
    [int]$Top
    [int]$Bottom

    PstuiPadding() {
        $this.Left = 0
        $this.Right = 0
        $this.Top = 0
        $this.Bottom = 0
    }

    PstuiPadding([int]$left, [int]$right, [int]$top, [int]$bottom) {
        $this.Left = [Math]::Max(0, $left)
        $this.Right = [Math]::Max(0, $right)
        $this.Top = [Math]::Max(0, $top)
        $this.Bottom = [Math]::Max(0, $bottom)
    }

    static [PstuiPadding] Uniform([int]$value) {
        return [PstuiPadding]::new($value, $value, $value, $value)
    }

    static [PstuiPadding] Symmetric([int]$horizontal, [int]$vertical) {
        return [PstuiPadding]::new($horizontal, $horizontal, $vertical, $vertical)
    }

    static [PstuiPadding] Proportional([int]$value) {
        return [PstuiPadding]::new(2 * $value, 2 * $value, $value, $value)
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiPadding]) { return $false }
        return $this.Left -eq $other.Left -and $this.Right -eq $other.Right -and $this.Top -eq $other.Top -and $this.Bottom -eq $other.Bottom
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine($this.Left, $this.Right, $this.Top, $this.Bottom)
    }
}

class PstuiRect {
    [int]$X
    [int]$Y
    [int]$Width
    [int]$Height

    PstuiRect() {
        $this.X = 0
        $this.Y = 0
        $this.Width = 0
        $this.Height = 0
    }

    PstuiRect([int]$x, [int]$y, [int]$width, [int]$height) {
        $this.X = [Math]::Max(0, $x)
        $this.Y = [Math]::Max(0, $y)
        $this.Width = [Math]::Max(0, $width)
        $this.Height = [Math]::Max(0, $height)
    }

    static [PstuiRect] Zero() {
        return [PstuiRect]::new(0, 0, 0, 0)
    }

    static [PstuiRect] FromSize([PstuiSize]$size) {
        if ($null -eq $size) { return [PstuiRect]::Zero() }
        return [PstuiRect]::new(0, 0, $size.Width, $size.Height)
    }

    [int] Left() { return $this.X }
    [int] Right() { return $this.X + $this.Width }
    [int] Top() { return $this.Y }
    [int] Bottom() { return $this.Y + $this.Height }

    [long] Area() {
        return [long]$this.Width * [long]$this.Height
    }

    [bool] IsEmpty() {
        return $this.Width -le 0 -or $this.Height -le 0
    }

    [PstuiPosition] AsPosition() {
        return [PstuiPosition]::new($this.X, $this.Y)
    }

    [PstuiSize] AsSize() {
        return [PstuiSize]::new($this.Width, $this.Height)
    }

    [bool] Contains([int]$x, [int]$y) {
        return $x -ge $this.X -and $x -lt ($this.X + $this.Width) -and $y -ge $this.Y -and $y -lt ($this.Y + $this.Height)
    }

    [bool] Contains([PstuiPosition]$pos) {
        if ($null -eq $pos) { return $false }
        return $this.Contains($pos.X, $pos.Y)
    }

    [bool] Intersects([PstuiRect]$other) {
        if ($null -eq $other) { return $false }
        return $this.X -lt $other.Right() -and $this.Right() -gt $other.X -and $this.Y -lt $other.Bottom() -and $this.Bottom() -gt $other.Y
    }

    [PstuiRect] Intersection([PstuiRect]$other) {
        if ($null -eq $other) { return [PstuiRect]::Zero() }
        $x1 = [Math]::Max($this.X, $other.X)
        $y1 = [Math]::Max($this.Y, $other.Y)
        $x2 = [Math]::Min($this.Right(), $other.Right())
        $y2 = [Math]::Min($this.Bottom(), $other.Bottom())
        if ($x2 -le $x1 -or $y2 -le $y1) {
            return [PstuiRect]::Zero()
        }
        return [PstuiRect]::new($x1, $y1, $x2 - $x1, $y2 - $y1)
    }

    [PstuiRect] Union([PstuiRect]$other) {
        if ($null -eq $other) { return [PstuiRect]::new($this.X, $this.Y, $this.Width, $this.Height) }
        if ($this.IsEmpty()) { return [PstuiRect]::new($other.X, $other.Y, $other.Width, $other.Height) }
        if ($other.IsEmpty()) { return [PstuiRect]::new($this.X, $this.Y, $this.Width, $this.Height) }
        $x1 = [Math]::Min($this.X, $other.X)
        $y1 = [Math]::Min($this.Y, $other.Y)
        $x2 = [Math]::Max($this.Right(), $other.Right())
        $y2 = [Math]::Max($this.Bottom(), $other.Bottom())
        return [PstuiRect]::new($x1, $y1, $x2 - $x1, $y2 - $y1)
    }

    [PstuiRect] Inner([PstuiMargin]$margin) {
        if ($null -eq $margin) { return [PstuiRect]::new($this.X, $this.Y, $this.Width, $this.Height) }
        $doubledH = $margin.Horizontal * 2
        $doubledV = $margin.Vertical * 2
        if ($this.Width -le $doubledH -or $this.Height -le $doubledV) {
            $cx = $this.X + [Math]::Min($margin.Horizontal, $this.Width)
            $cy = $this.Y + [Math]::Min($margin.Vertical, $this.Height)
            return [PstuiRect]::new($cx, $cy, [Math]::Max(0, $this.Width - $doubledH), [Math]::Max(0, $this.Height - $doubledV))
        }
        return [PstuiRect]::new(
            $this.X + $margin.Horizontal,
            $this.Y + $margin.Vertical,
            $this.Width - $doubledH,
            $this.Height - $doubledV
        )
    }

    [PstuiRect] InnerPadding([PstuiPadding]$padding) {
        if ($null -eq $padding) { return [PstuiRect]::new($this.X, $this.Y, $this.Width, $this.Height) }
        $newX = $this.X + [Math]::Min($padding.Left, $this.Width)
        $newY = $this.Y + [Math]::Min($padding.Top, $this.Height)
        $newW = [Math]::Max(0, $this.Width - $padding.Left - $padding.Right)
        $newH = [Math]::Max(0, $this.Height - $padding.Top - $padding.Bottom)
        return [PstuiRect]::new($newX, $newY, $newW, $newH)
    }

    [PstuiRect] Offset([int]$dx, [int]$dy) {
        return [PstuiRect]::new([Math]::Max(0, $this.X + $dx), [Math]::Max(0, $this.Y + $dy), $this.Width, $this.Height)
    }

    [PstuiRect] Clamp([PstuiRect]$bounds) {
        if ($null -eq $bounds) { return [PstuiRect]::Zero() }
        $w = [Math]::Min($this.Width, $bounds.Width)
        $h = [Math]::Min($this.Height, $bounds.Height)
        $maxX = [Math]::Max($bounds.X, $bounds.Right() - $w)
        $maxY = [Math]::Max($bounds.Y, $bounds.Bottom() - $h)
        $nx = [Math]::Clamp($this.X, $bounds.X, $maxX)
        $ny = [Math]::Clamp($this.Y, $bounds.Y, $maxY)
        return [PstuiRect]::new($nx, $ny, $w, $h)
    }

    [PstuiRect] Centered([int]$targetWidth, [int]$targetHeight) {
        $w = [Math]::Clamp($targetWidth, 0, $this.Width)
        $h = [Math]::Clamp($targetHeight, 0, $this.Height)
        $nx = $this.X + [int][Math]::Floor(($this.Width - $w) / 2.0)
        $ny = $this.Y + [int][Math]::Floor(($this.Height - $h) / 2.0)
        return [PstuiRect]::new($nx, $ny, $w, $h)
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiRect]) { return $false }
        return $this.X -eq $other.X -and $this.Y -eq $other.Y -and $this.Width -eq $other.Width -and $this.Height -eq $other.Height
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine($this.X, $this.Y, $this.Width, $this.Height)
    }

    [string] ToString() {
        return "$($this.Width)x$($this.Height)+$($this.X)+$($this.Y)"
    }
}
