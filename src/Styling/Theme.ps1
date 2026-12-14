# Theme definitions and built-in theme registry

class PsterminalUiTheme {
    [string]$Name
    [PsterminalUiStyle]$Base
    [PsterminalUiStyle]$Surface
    [PsterminalUiStyle]$SurfaceAlt
    [PsterminalUiStyle]$Border
    [PsterminalUiStyle]$BorderFocused
    [PsterminalUiStyle]$Title
    [PsterminalUiStyle]$Text
    [PsterminalUiStyle]$TextMuted
    [PsterminalUiStyle]$Primary
    [PsterminalUiStyle]$Secondary
    [PsterminalUiStyle]$Accent
    [PsterminalUiStyle]$Selection
    [PsterminalUiStyle]$Disabled
    [PsterminalUiStyle]$Info
    [PsterminalUiStyle]$Success
    [PsterminalUiStyle]$Warning
    [PsterminalUiStyle]$Error
    [PsterminalUiStyle]$Input
    [PsterminalUiStyle]$InputFocused
    [PsterminalUiStyle]$Button
    [PsterminalUiStyle]$ButtonFocused
    [PsterminalUiStyle]$ButtonPressed
    [PsterminalUiStyle]$Header
    [PsterminalUiStyle]$Footer
    [PsterminalUiStyle]$Tooltip
    [PsterminalUiBorderType]$DefaultBorderType
    [hashtable]$Custom

    PsterminalUiTheme() {
        $this.Name = 'Default'
        $this.Base = [PsterminalUiStyle]::Default()
        $this.Surface = [PsterminalUiStyle]::Default()
        $this.SurfaceAlt = [PsterminalUiStyle]::Default()
        $this.Border = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray))
        $this.BorderFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
        $this.Title = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithModifier([PsterminalUiModifier]::Bold)
        $this.Text = [PsterminalUiStyle]::Default()
        $this.TextMuted = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.Primary = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
        $this.Secondary = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Blue))
        $this.Accent = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow))
        $this.Selection = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Reversed)
        $this.Disabled = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray)).WithModifier([PsterminalUiModifier]::Dim)
        $this.Info = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightBlue))
        $this.Success = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightGreen))
        $this.Warning = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightYellow))
        $this.Error = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightRed))
        $this.Input = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White))
        $this.InputFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightCyan))
        $this.Button = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.ButtonFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
        $this.ButtonPressed = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow)).WithModifier([PsterminalUiModifier]::Bold)
        $this.Header = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Blue)).WithModifier([PsterminalUiModifier]::Bold)
        $this.Footer = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray))
        $this.Tooltip = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightYellow))
        $this.DefaultBorderType = [PsterminalUiBorderType]::Rounded
        $this.Custom = @{}
    }

    static [PsterminalUiTheme] CreateDark() {
        $t = [PsterminalUiTheme]::new()
        $t.Name = 'Dark'
        $bg = [PsterminalUiColor]::Rgb(18, 22, 31)
        $surfaceColor = [PsterminalUiColor]::Rgb(26, 32, 44)
        $surfaceAltColor = [PsterminalUiColor]::Rgb(36, 44, 60)
        $fg = [PsterminalUiColor]::Rgb(226, 232, 240)
        $muted = [PsterminalUiColor]::Rgb(138, 150, 170)
        $cyan = [PsterminalUiColor]::Rgb(56, 189, 248)
        $blue = [PsterminalUiColor]::Rgb(96, 165, 250)
        $amber = [PsterminalUiColor]::Rgb(251, 191, 36)
        $green = [PsterminalUiColor]::Rgb(74, 222, 128)
        $red = [PsterminalUiColor]::Rgb(248, 113, 113)

        $t.Base = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($bg)
        $t.Surface = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.SurfaceAlt = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Border = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(71, 85, 105))
        $t.BorderFocused = [PsterminalUiStyle]::Default().WithFg($cyan).WithModifier([PsterminalUiModifier]::Bold)
        $t.Title = [PsterminalUiStyle]::Default().WithFg($cyan).WithModifier([PsterminalUiModifier]::Bold)
        $t.Text = [PsterminalUiStyle]::Default().WithFg($fg)
        $t.TextMuted = [PsterminalUiStyle]::Default().WithFg($muted)
        $t.Primary = [PsterminalUiStyle]::Default().WithFg($cyan)
        $t.Secondary = [PsterminalUiStyle]::Default().WithFg($blue)
        $t.Accent = [PsterminalUiStyle]::Default().WithFg($amber)
        $t.Selection = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(15, 23, 42)).WithBg($cyan).WithModifier([PsterminalUiModifier]::Bold)
        $t.Info = [PsterminalUiStyle]::Default().WithFg($blue)
        $t.Success = [PsterminalUiStyle]::Default().WithFg($green)
        $t.Warning = [PsterminalUiStyle]::Default().WithFg($amber)
        $t.Error = [PsterminalUiStyle]::Default().WithFg($red)
        $t.Input = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.InputFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(255, 255, 255)).WithBg($surfaceAltColor)
        $t.Button = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.ButtonFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(15, 23, 42)).WithBg($cyan).WithModifier([PsterminalUiModifier]::Bold)
        $t.Header = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(255, 255, 255)).WithBg($surfaceAltColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Footer = [PsterminalUiStyle]::Default().WithFg($muted).WithBg($bg)
        return $t
    }

    static [PsterminalUiTheme] CreateLight() {
        $t = [PsterminalUiTheme]::new()
        $t.Name = 'Light'
        $bg = [PsterminalUiColor]::Rgb(248, 250, 252)
        $surfaceColor = [PsterminalUiColor]::Rgb(255, 255, 255)
        $surfaceAltColor = [PsterminalUiColor]::Rgb(226, 232, 240)
        $fg = [PsterminalUiColor]::Rgb(15, 23, 42)
        $muted = [PsterminalUiColor]::Rgb(100, 116, 139)
        $accentColor = [PsterminalUiColor]::Rgb(2, 132, 199)

        $t.Base = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($bg)
        $t.Surface = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.SurfaceAlt = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Border = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(148, 163, 184))
        $t.BorderFocused = [PsterminalUiStyle]::Default().WithFg($accentColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Title = [PsterminalUiStyle]::Default().WithFg($accentColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Text = [PsterminalUiStyle]::Default().WithFg($fg)
        $t.TextMuted = [PsterminalUiStyle]::Default().WithFg($muted)
        $t.Primary = [PsterminalUiStyle]::Default().WithFg($accentColor)
        $t.Secondary = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(37, 99, 235))
        $t.Accent = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(217, 119, 6))
        $t.Selection = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Input = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.InputFocused = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Button = [PsterminalUiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.ButtonFocused = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Header = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PsterminalUiModifier]::Bold)
        $t.Footer = [PsterminalUiStyle]::Default().WithFg($muted).WithBg($bg)
        return $t
    }

    static [PsterminalUiTheme] CreateHighContrast() {
        $t = [PsterminalUiTheme]::new()
        $t.Name = 'HighContrast'
        $black = [PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)
        $white = [PsterminalUiColor]::Named([PsterminalUiColorKind]::White)
        $yellow = [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightYellow)
        $cyan = [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightCyan)
        $t.Base = [PsterminalUiStyle]::Default().WithFg($white).WithBg($black)
        $t.Surface = [PsterminalUiStyle]::Default().WithFg($white).WithBg($black)
        $t.SurfaceAlt = [PsterminalUiStyle]::Default().WithFg($white).WithBg($black)
        $t.Border = [PsterminalUiStyle]::Default().WithFg($white)
        $t.BorderFocused = [PsterminalUiStyle]::Default().WithFg($yellow).WithModifier([PsterminalUiModifier]::Bold)
        $t.Title = [PsterminalUiStyle]::Default().WithFg($yellow).WithModifier([PsterminalUiModifier]::Bold)
        $t.Text = [PsterminalUiStyle]::Default().WithFg($white)
        $t.TextMuted = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray))
        $t.Primary = [PsterminalUiStyle]::Default().WithFg($cyan).WithModifier([PsterminalUiModifier]::Bold)
        $t.Selection = [PsterminalUiStyle]::Default().WithFg($black).WithBg($yellow).WithModifier([PsterminalUiModifier]::Bold)
        $t.Button = [PsterminalUiStyle]::Default().WithFg($white).WithBg($black).WithModifier([PsterminalUiModifier]::Underlined)
        $t.ButtonFocused = [PsterminalUiStyle]::Default().WithFg($black).WithBg($yellow).WithModifier([PsterminalUiModifier]::Bold)
        $t.DefaultBorderType = [PsterminalUiBorderType]::Double
        return $t
    }
}

$script:PSTerminalUIThemes = @{
    'Default'      = [PsterminalUiTheme]::new()
    'Dark'         = [PsterminalUiTheme]::CreateDark()
    'Light'        = [PsterminalUiTheme]::CreateLight()
    'HighContrast' = [PsterminalUiTheme]::CreateHighContrast()
}
$script:PSTerminalUICurrentTheme = $script:PSTerminalUIThemes['Default']

