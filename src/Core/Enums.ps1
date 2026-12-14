# Core enumerations for PSTerminalUI

enum PsterminalUiDirection {
    Vertical = 0
    Horizontal = 1
}

enum PsterminalUiAlignment {
    Left = 0
    Center = 1
    Right = 2
}

enum PsterminalUiVerticalAlignment {
    Top = 0
    Middle = 1
    Bottom = 2
}

enum PsterminalUiFlex {
    Legacy = 0
    Start = 1
    End = 2
    Center = 3
    SpaceBetween = 4
    SpaceAround = 5
    SpaceEvenly = 6
}

enum PsterminalUiConstraintKind {
    Min = 0
    Max = 1
    Length = 2
    Percentage = 3
    Ratio = 4
    Fill = 5
}

enum PsterminalUiBorderType {
    None = 0
    Plain = 1
    Rounded = 2
    Double = 3
    Thick = 4
    LightDoubleDashed = 5
    HeavyDoubleDashed = 6
    LightTripleDashed = 7
    HeavyTripleDashed = 8
    QuadrantInside = 9
    QuadrantOutside = 10
    Ascii = 11
}

[System.Flags()]
enum PsterminalUiBorders {
    None = 0
    Top = 1
    Right = 2
    Bottom = 4
    Left = 8
    All = 15
}

enum PsterminalUiTitlePosition {
    Top = 0
    Bottom = 1
}

enum PsterminalUiColorDepth {
    None = 0
    Ansi16 = 1
    Ansi256 = 2
    TrueColor = 3
}

enum PsterminalUiColorKind {
    Reset = 0
    Black = 1
    Red = 2
    Green = 3
    Yellow = 4
    Blue = 5
    Magenta = 6
    Cyan = 7
    Gray = 8
    DarkGray = 9
    LightRed = 10
    LightGreen = 11
    LightYellow = 12
    LightBlue = 13
    LightMagenta = 14
    LightCyan = 15
    White = 16
    Indexed = 17
    Rgb = 18
}

[System.Flags()]
enum PsterminalUiModifier {
    None = 0
    Bold = 1
    Dim = 2
    Italic = 4
    Underlined = 8
    SlowBlink = 16
    RapidBlink = 32
    Reversed = 64
    Hidden = 128
    CrossedOut = 256
    DoubleUnderlined = 512
    UnderCurled = 1024
    UnderDotted = 2048
    UnderDashed = 4096
}

enum PsterminalUiCellDiffOption {
    None = 0
    Skip = 1
    AlwaysUpdate = 2
    ForcedWidth = 3
}

enum PsterminalUiMergeStrategy {
    Replace = 0
    Exact = 1
    Fuzzy = 2
}

enum PsterminalUiViewportMode {
    Fullscreen = 0
    Inline = 1
    Fixed = 2
}

enum PsterminalUiClearType {
    All = 0
    AfterCursor = 1
    BeforeCursor = 2
    CurrentLine = 3
    UntilNewLine = 4
}

enum PsterminalUiListDirection {
    TopToBottom = 0
    BottomToTop = 1
}

enum PsterminalUiHighlightSpacing {
    WhenSelected = 0
    Always = 1
    Never = 2
}

enum PsterminalUiScrollbarOrientation {
    VerticalRight = 0
    VerticalLeft = 1
    HorizontalBottom = 2
    HorizontalTop = 3
}

enum PsterminalUiStatusLevel {
    Neutral = 0
    Info = 1
    Success = 2
    Warning = 3
    Error = 4
}

enum PsterminalUiSpinnerStyle {
    Dots = 0
    Line = 1
    Arc = 2
    Box = 3
    Arrow = 4
    Bounce = 5
    Ascii = 6
}

enum PsterminalUiChartGraphType {
    Scatter = 0
    Line = 1
    Bar = 2
}

enum PsterminalUiChartMarker {
    Dot = 0
    Braille = 1
    HalfBlock = 2
    Block = 3
}

enum PsterminalUiEventKind {
    None = 0
    Key = 1
    Mouse = 2
    Resize = 3
    Tick = 4
    Paste = 5
    FocusGained = 6
    FocusLost = 7
    Quit = 8
}

enum PsterminalUiKey {
    None = 0
    Character = 1
    Enter = 2
    Escape = 3
    Backspace = 4
    Tab = 5
    BackTab = 6
    Space = 7
    Delete = 8
    Insert = 9
    Home = 10
    End = 11
    PageUp = 12
    PageDown = 13
    Up = 14
    Down = 15
    Left = 16
    Right = 17
    F1 = 18
    F2 = 19
    F3 = 20
    F4 = 21
    F5 = 22
    F6 = 23
    F7 = 24
    F8 = 25
    F9 = 26
    F10 = 27
    F11 = 28
    F12 = 29
}

[System.Flags()]
enum PsterminalUiKeyModifiers {
    None = 0
    Shift = 1
    Alt = 2
    Control = 4
}

enum PsterminalUiMouseAction {
    Down = 0
    Up = 1
    Drag = 2
    Move = 3
    ScrollUp = 4
    ScrollDown = 5
    ScrollLeft = 6
    ScrollRight = 7
}

enum PsterminalUiMouseButton {
    None = 0
    Left = 1
    Middle = 2
    Right = 3
}

enum PsterminalUiTooltipPlacement {
    Top = 0
    Bottom = 1
    Left = 2
    Right = 3
    Auto = 4
}

enum PsterminalUiOrientation {
    Horizontal = 0
    Vertical = 1
}

enum PsterminalUiDiagnosticLevel {
    Trace = 0
    Debug = 1
    Info = 2
    Warning = 3
    Error = 4
}
