---
title: Widget Constructors API
description: Summary reference of all 35 exported New-PSTUI* widget constructor cmdlets across all widget categories.
keywords:
  - New-PSTUIBlock New-PSTUIButton
  - New-PSTUITable New-PSTUIList
  - New-PSTUIChart New-PSTUIDialog
  - PSTUI widget cmdlets
---

# Widget Constructors API

All widget constructors return strongly typed `Pstui*` widget instances ready for `$frame.RenderWidget($widget, $area)`:

## Basic & Layout Widgets

- `New-PSTUIBlock` `-Title`, `-BottomTitle`, `-Borders`, `-BorderType`, `-BorderStyle`, `-TitleStyle`, `-TitleAlignment`, `-Style`, `-Padding`, `-MergeStrategy`, `-Shadow`, `-Ascii`
- `New-PSTUITextWidget` `-Text`, `-Alignment`, `-Style`
- `New-PSTUIParagraph` `-Text`, `-Block`, `-Wrap`, `-NoTrim`, `-Alignment`, `-ScrollY`, `-ScrollX`, `-Style`
- `New-PSTUISpacer` `-Size`, `-Style`
- `New-PSTUISeparator` `-Orientation`, `-Label`, `-LabelAlignment`, `-Symbol`, `-Style`, `-LabelStyle`, `-Ascii`
- `New-PSTUIClear` `-FillSymbol`, `-Style`
- `New-PSTUIContainer` `-Child`, `-Block`, `-Margin`, `-Padding`, `-MaxWidth`, `-MaxHeight`, `-HorizontalAlignment`, `-VerticalAlignment`, `-Style`
- `New-PSTUIPanel` `-Title`, `-Child`, `-BorderType`, `-Padding`, `-Style`, `-BorderStyle`
- `New-PSTUIRow` / `New-PSTUIColumn` `-Children`, `-Constraints`, `-Spacing`, `-Flex`, `-Margin`, `-Block`, `-Style`
- `New-PSTUIFlex` `-Direction`, `-Children`, `-Constraints`, `-Spacing`, `-Flex`, `-Style`
- `New-PSTUIGrid` `-Rows`, `-Columns`, `-RowGap`, `-ColumnGap`, `-Items`, `-Block`, `-Style`
- `New-PSTUIStack` `-Children`, `-Padding`

## Interactive Widgets

- `New-PSTUIButton` `-Label`, `-Id`, `-Focused`, `-Disabled`, `-OnClick`, `-Block`, `-Style`, `-FocusedStyle`
- `New-PSTUIInput` `-Text`, `-State`, `-Id`, `-Placeholder`, `-MaskChar`, `-Focused`, `-Block`, `-Validator`, `-OnChange`, `-OnSubmit`, `-Style`
- `New-PSTUITextArea` `-Text`, `-State`, `-Id`, `-ShowLineNumbers`, `-Focused`, `-Block`, `-OnChange`, `-Style`
- `New-PSTUICheckbox` `-Label`, `-Checked`, `-Id`, `-Focused`, `-OnChange`, `-Ascii`, `-Style`
- `New-PSTUIRadio` `-Options`, `-SelectedIndex`, `-Orientation`, `-Id`, `-Focused`, `-Block`, `-OnChange`, `-Ascii`, `-Style`
- `New-PSTUISelect` `-Options`, `-SelectedIndex`, `-Id`, `-Focused`, `-OnChange`, `-Style`
- `New-PSTUIDropdown` `-Options`, `-State`, `-Placeholder`, `-Id`, `-Focused`, `-MaxMenuHeight`, `-OnChange`, `-Style`
- `New-PSTUIList` `-Items`, `-State`, `-Id`, `-Block`, `-HighlightStyle`, `-HighlightSymbol`, `-Direction`, `-Focused`, `-OnSelect`, `-Style`
- `New-PSTUITable` `-Rows`, `-Header`, `-Footer`, `-Widths`, `-ColumnSpacing`, `-State`, `-Id`, `-Block`, `-RowHighlightStyle`, `-HighlightSymbol`, `-Focused`, `-OnSelect`, `-Style`
- `New-PSTUITabs` `-Titles`, `-SelectedIndex`, `-Divider`, `-Id`, `-Block`, `-HighlightStyle`, `-Focused`, `-OnChange`, `-Style`
- `New-PSTUIMenu` `-Items`, `-Orientation`, `-SelectedIndex`, `-Id`, `-Block`, `-HighlightStyle`, `-Focused`, `-OnSelect`, `-Style`

## Display, Overlay & Navigation Widgets

- `New-PSTUIProgressBar` `-Percent`, `-Ratio`, `-Label`, `-HidePercentage`, `-Ascii`, `-BarStyle`, `-TrackStyle`, `-Style`
- `New-PSTUIGauge` `-Percent`, `-Ratio`, `-Label`, `-UseUnicode`, `-Block`, `-GaugeStyle`, `-Style`
- `New-PSTUISparkline` `-Data`, `-Max`, `-RightToLeft`, `-Ascii`, `-Block`, `-Style`
- `New-PSTUIBarChart` `-Bars`, `-Direction`, `-BarWidth`, `-BarGap`, `-Max`, `-Ascii`, `-Block`, `-BarStyle`, `-Style`
- `New-PSTUIChart` `-Datasets`, `-XBounds`, `-YBounds`, `-XLabels`, `-YLabels`, `-HideLegend`, `-Ascii`, `-Block`, `-Style`
- `New-PSTUISpinner` `-Label`, `-SpinnerStyle`, `-FrameIndex`, `-Ascii`, `-Style`
- `New-PSTUIStatus` `-LeftText`, `-CenterText`, `-RightText`, `-Level`, `-Style`
- `New-PSTUIBadge` `-Text`, `-Style`
- `New-PSTUIBreadcrumb` `-Segments`, `-Separator`, `-Style`, `-ActiveStyle`
- `New-PSTUIPopup` `-Title`, `-Child`, `-WidthPercent`, `-HeightPercent`, `-FixedWidth`, `-FixedHeight`, `-Style`
- `New-PSTUIModal` `-Title`, `-Child`, `-WidthPercent`, `-HeightPercent`, `-NoBackdropDim`, `-Style`
- `New-PSTUIDialog` `-Title`, `-Message`, `-Buttons`, `-OnResult`, `-Style`
- `New-PSTUITooltip` `-Text`, `-Anchor`, `-Placement`, `-Borderless`, `-Style`
- `New-PSTUINotification` `-Title`, `-Message`, `-Level`, `-DurationSeconds`, `-MaxWidth`
- `New-PSTUIScrollbar` `-Orientation`, `-ContentLength`, `-Position`, `-ViewportLength`, `-State`, `-ThumbStyle`, `-TrackStyle`
- `New-PSTUIViewport` `-Child`, `-ContentWidth`, `-ContentHeight`, `-State`, `-Block`, `-HideScrollbar`, `-Focused`, `-Style`
