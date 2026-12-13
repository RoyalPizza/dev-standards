# Matsuri theme

The default look for desktop apps (C++ with Dear ImGui). Matsuri (祭り) is a Japanese summer
festival at night: a deep navy sky, warm paper-white text, firework and lantern colours, and a
traditional shippo pattern behind the content. First built for Hanko (`D:\royal-git\hanko`,
`src/gui/theme.cpp`); this file is enough to rebuild it without that code.

![Matsuri in Hanko](matsuri.png)

Other themes from the same app, with the shared structure: [themes.md](themes.md).

## Character

- Dark navy, slightly blue-violet. Never pure black or grey.
- Text is warm cream, not white.
- One hot accent: vermilion (festival red-orange). Gold is the second accent, used in the pattern.
- Each toolbar tool has its own bright colour (a rainbow of lantern colours). The icon is
  drawn in that colour; the active tool fills its whole button with it.
- Rounded corners (8 px) everywhere except the main window.
- Flat toolbar: buttons have no background until hovered; thin dividers between groups.
- A friendly, hand-drawn-looking Japanese textbook font for the whole UI.
- The app's name in Japanese, centred in the title row, in the accent colour.
- Behind the content (the "canvas" area): the shippo pattern, faint rings with gold dots.

## Palette

`0xRRGGBB`. Roles first; how they map onto Dear ImGui follows.

| Role | Hex | Swatch use |
| --- | --- | --- |
| `title_bar` | `#161A2B` | Title row with the menus (custom-drawn title bar). Darkest |
| `window` | `#1E2235` | Main window: toolbar, status bar |
| `panel` | `#262B42` | Side panels, popups, menus, child windows |
| `viewer` | `#2A2F4A` | The canvas area behind the content (under the pattern) |
| `frame` | `#323856` | Input fields, buttons at rest |
| `tab` | `#363D63` | Unselected tabs |
| `border` | `#3A4062` | Borders, separators, toolbar dividers |
| `frame_hover` | `#3D4466` | Fields and buttons under the mouse |
| `tab_selected` | `#505A8F` | The open tab (and hovered tabs) |
| `accent_soft` | `#5B3048` | Pressed buttons, selected list items, text selection (plum) |
| `text_disabled` | `#8D93B0` | Disabled and secondary text |
| `hint` | `#C9CCE0` | Hint text drawn on the empty canvas |
| `text` | `#F6EEDF` | All text (warm cream) |
| `accent` | `#FF5A3C` | Vermilion: checks, sliders, focus, selected tab's top line, links, title |
| `pattern_color` | `#353B5C` | Shippo rings (just lighter than `viewer`) |
| `pattern_accent` | `#FFB627` | Shippo dots (gold) |

Tool colours, in toolbar order (one per tool; extend the sequence if there are more tools):

| # | Hex | Name |
| --- | --- | --- |
| 1 | `#FF5A3C` | vermilion (same as accent) |
| 2 | `#FFB627` | marigold |
| 3 | `#FFE14D` | lemon |
| 4 | `#6BD68A` | mint green |
| 5 | `#35C9C9` | teal |
| 6 | `#5B8DEF` | cornflower blue |
| 7 | `#B57BFF` | lavender |

- Icon on an active (filled) tool button: `#1E2235` (the window navy), so it reads on any of
  the bright colours.
- Page / document drop shadow: black at alpha 140, offset 3 px right and down, no blur.
- Modal dim: black at 35%.
- Close window button hover: `#C42B1C` (Windows' own red), regardless of theme. Minimize and
  maximize hover: white at alpha 30.
- Cards that show user content (e.g. stamp previews): cream paper `#ECE4D2`, 4 px padding,
  rounded. Content drawn in ink colours reads on it; plain white looks harsh on the navy.

## Shapes and spacing

At 100% scale; multiply every size by the monitor's DPI scale (`style.ScaleAllSizes(dpi)`).

- Rounding 8: `FrameRounding`, `PopupRounding`, `GrabRounding`, `TabRounding`,
  `ScrollbarRounding`. `WindowRounding` 0, `ChildRounding` 0.
- `FramePadding` (8, 5), `ItemSpacing` (8, 6), `WindowPadding` (14, 14).
- Borders: `FrameBorderSize` 0 (dark fields need no edge), `PopupBorderSize` 1,
  `WindowBorderSize` 1, `ChildBorderSize` 1, `TabBorderSize` 0.
- Toolbar: groups of buttons with a 24 px gap; in the middle of each gap a 1 px vertical line
  in the separator colour, inset by `FramePadding.y` top and bottom. Same space above and
  below the buttons.
- Font size 17 px.

## Dear ImGui mapping

Start from `ImGui::StyleColorsDark()`, reset `style = ImGuiStyle()` first so scaling never
compounds, then set:

| `ImGuiCol_` | Role |
| --- | --- |
| `Text` | `text` |
| `TextDisabled` | `text_disabled` |
| `WindowBg` | `window` |
| `ChildBg`, `PopupBg` | `panel` |
| `Border`, `Separator` | `border` |
| `BorderShadow`, `ScrollbarBg`, `ResizeGrip` | transparent |
| `FrameBg`, `Button` | `frame` |
| `FrameBgHovered`, `FrameBgActive`, `ButtonHovered`, `HeaderHovered` | `frame_hover` |
| `ButtonActive`, `Header`, `HeaderActive`, `TextSelectedBg` | `accent_soft` |
| `TitleBg`, `TitleBgActive`, `TitleBgCollapsed` | `window` |
| `MenuBarBg` | `title_bar` |
| `ScrollbarGrab` | 30% of the way from `border` to `text_disabled` |
| `ScrollbarGrabHovered` | `text_disabled` |
| `ScrollbarGrabActive`, `CheckMark`, `SliderGrab`, `SliderGrabActive` | `accent` |
| `SeparatorHovered`, `SeparatorActive`, `TextLink`, `DragDropTarget`, `NavCursor` | `accent` |
| `Tab`, `TabDimmed` | `tab` |
| `TabHovered`, `TabSelected`, `TabDimmedSelected` | `tab_selected` |
| `TabSelectedOverline`, `TabDimmedSelectedOverline` | `accent` |
| `InputTextCursor` | `text` |
| `ModalWindowDimBg` | black, alpha 0.35 |

Colour conversion: `ImVec4(r / 255.0f, g / 255.0f, b / 255.0f, 1.0f)` from `0xRRGGBB`, or
`IM_COL32(r, g, b, 255)` for draw-list calls.

Toolbar buttons (flat): push `ImGuiCol_Button` transparent and `FrameBorderSize` 0 for the
toolbar. Per tool button: if active, push `Button` and `ButtonHovered` = the tool's colour and
`Text` = `#1E2235`; otherwise push only `Text` = the tool's colour. Checkboxes in the toolbar
keep their normal frame (pop the flat style before them).

## Font

- UI font: **UD Digi Kyokasho NP-R** (UDデジタル教科書体, a Japanese school-textbook font,
  hand-written feel). It ships with Windows: `C:\Windows\Fonts\UDDigiKyokashoN-R.ttc`,
  **face index 1** (NP, the proportional one; face 0 is monospaced). Load with
  `ImFontConfig::FontNo = 1`.
- It draws `\` as ¥ and `~` as an overline (JIS X 0201 roman). Exclude those two glyphs from
  it (`GlyphExcludeRanges = { 0x5C, 0x5C, 0x7E, 0x7E, 0 }`) and merge Segoe UI
  (`segoeui.ttf`) after it for them, so file paths show real backslashes.
- Icons: Font Awesome 6 Free Solid merged in, every icon the same advance width so buttons
  line up.
- Fallback if the font file is missing: Segoe UI with Yu Gothic (`YuGothR.ttc`) merged for
  Japanese.

## Title

The app's name in Japanese (Hanko: 判子) drawn in the middle of the custom title row, in
`accent`, vertically in line with the menus. Only drawn (not a widget), so the row still drags
the window. Pick a name in kanji or kana that fits the app. The app icon at the left of the
title row is its own colour (Hanko's is a red seal, `#C81E24`).

## Shippo pattern (the canvas background)

Shippo (七宝, "seven treasures") is a traditional Japanese pattern of overlapping circles. Here
it is faint navy rings on the `viewer` colour with a gold dot in each gap: on a dark night it
reads like distant fireworks. Draw it behind the content area only (not behind panels),
clipped to that area, anchored to its top-left corner so it doesn't move when the content
scrolls.

At 100% (scale all by DPI): grid step `s = 30`, ring radius `= s`, line width 1.5, dot radius
2.5.

On a square grid of step `s`, for every grid point `(i, j)` (start one cell outside the area on
every side):

- `(i + j)` even: a circle outline of radius `s` (passing through the four neighbouring grid
  points, so rings interlock into the four-petal shippo shape), colour `pattern_color`.
- `(i + j)` odd: a filled dot, colour `pattern_accent`. These points are the centres of the
  petal-shaped gaps.

```cpp
// Dear ImGui draw list; min/max: the canvas rectangle in screen pixels; scale: DPI scale.
void draw_shippo(ImDrawList* draw, ImVec2 min, ImVec2 max, float scale)
{
    float step = 30.0f * scale;
    int columns = (int)((max.x - min.x) / step) + 2;
    int rows = (int)((max.y - min.y) / step) + 2;
    draw->PushClipRect(min, max, true);
    for (int j = -1; j <= rows; j++)
    {
        for (int i = -1; i <= columns; i++)
        {
            ImVec2 center(min.x + (float)i * step, min.y + (float)j * step);
            if ((i + j) % 2 == 0)
            {
                draw->AddCircle(center, step, IM_COL32(0x35, 0x3B, 0x5C, 255), 0, 1.5f * scale);
            }
            else
            {
                draw->AddCircleFilled(center, 2.5f * scale, IM_COL32(0xFF, 0xB6, 0x27, 255));
            }
        }
    }
    draw->PopClipRect();
}
```

`(i + j) % 2` with negative `i` gives -1 for odd sums in C++; `== 0` still tests "even"
correctly.

Fill the area with `viewer` first, then the pattern, then the content (with its shadow) on
top.
