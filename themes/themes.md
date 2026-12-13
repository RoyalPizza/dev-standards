# Themes

Colour themes for desktop apps (C++ with Dear ImGui). All come from Hanko
(`D:\royal-git\hanko`, `src/gui/theme.cpp`).

- **Default: [Matsuri](matsuri.md).** Use it for new apps unless the owner says otherwise.
- Why these look the way they do, and what to aim for when making a new look:
  [visual-taste.md](visual-taste.md).
- Offer the others in Settings when an app has a settings window; save the choice by its key.

![Matsuri, Graphite, Daylight, Washi](all-themes.png)

## Structure

Every theme is one palette of roles, mapped onto Dear ImGui the same way. The role list, the
`ImGuiCol_` mapping, the shapes and the toolbar handling are in
[matsuri.md](matsuri.md#dear-imgui-mapping); they apply to every theme. Differences:

- Light themes start from `ImGui::StyleColorsLight()` and set `FrameBorderSize` 1 (white
  fields on light grey need an edge). Window button hover there: black at alpha 20.
- Only Matsuri has coloured tools, the shippo pattern, the textbook font and a title. The
  others use Segoe UI (`segoeui.ttf`, Yu Gothic `YuGothR.ttc` merged in for Japanese) and plain
  toolbar icons in the text colour; the active tool uses `ButtonActive`.
- All are flat-toolbar themes (except Classic).
- `tab` and `tab_selected` blank: tabs use `panel`, the open tab uses `viewer`, hovered tabs
  use `frame_hover`.
- Shared: font size 17, `FramePadding` (8, 5), `ItemSpacing` (8, 6), `WindowPadding` (14, 14),
  modal dim 35%, close-button hover `#C42B1C`, sizes scaled by DPI.

## Palettes

`0xRRGGBB`. Key: the name saved in settings.

| Role | Matsuri | Graphite | Daylight | Washi |
| --- | --- | --- | --- | --- |
| key | `matsuri` | `graphite` | `daylight` | `washi` |
| light | no | no | yes | yes |
| `window` | `#1E2235` | `#202020` | `#F3F3F3` | `#F4EFE6` |
| `panel` | `#262B42` | `#1A1A1A` | `#FBFBFB` | `#FAF7F1` |
| `title_bar` | `#161A2B` | `#1A1A1A` | `#EBEBEB` | `#EBE3D5` |
| `frame` | `#323856` | `#2D2D2D` | `#FFFFFF` | `#FFFDF9` |
| `frame_hover` | `#3D4466` | `#383838` | `#EDEDED` | `#EFE7DA` |
| `border` | `#3A4062` | `#303030` | `#DCDCDC` | `#DCD2C2` |
| `text` | `#F6EEDF` | `#E6E6E6` | `#1B1B1B` | `#2B2622` |
| `text_disabled` | `#8D93B0` | `#8C8C8C` | `#8A8A8A` | `#8F857A` |
| `accent` | `#FF5A3C` | `#4C8DF6` | `#0067C0` | `#B8292F` |
| `accent_soft` | `#5B3048` | `#2E3F5C` | `#D6E6F7` | `#F1D6D2` |
| `viewer` (canvas) | `#2A2F4A` | `#2B2B2B` | `#E3E3E3` | `#DDD4C5` |
| `tab` | `#363D63` | - | - | - |
| `tab_selected` | `#505A8F` | - | - | - |
| `hint` | `#C9CCE0` | `#A0A0A0` | `#707070` | `#7A6F62` |
| shadow alpha | 140 | 120 | 45 | 50 |
| rounding | 8 | 6 | 6 | 4 |

- **Graphite**: neutral dark grey, blue accent. Calm, for long sessions.
- **Daylight**: light grey like Windows 11 apps, Windows' own blue accent.
- **Washi** (和紙, Japanese paper): warm off-white paper, the red of a seal as the accent.
- **Classic**: Dear ImGui's stock dark style (`StyleColorsDark()`, rounding 3), canvas
  `#46464A`, hint `#C8C8C8`, shadow alpha 90. Kept only as the "before themes" look; don't pick
  it for new apps.
