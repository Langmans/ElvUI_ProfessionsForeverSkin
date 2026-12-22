# ElvUI ProfessionsForever Skin

[![CI](https://github.com/Langmans/ElvUI_ProfessionsForeverSkin/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/ElvUI_ProfessionsForeverSkin/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Langmans/ElvUI_ProfessionsForeverSkin?include_prereleases)](https://github.com/Langmans/ElvUI_ProfessionsForeverSkin/releases)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/ElvUI_ProfessionsForeverSkin/blob/main/LICENSE)

An ElvUI plugin that adds an **ElvUI** skin to **ProfessionsForever**, for WoW: Forever.

> [!NOTE]
> **Inspiration:** I use ProfessionsForever in an ElvUI interface and wanted it to look like the
> rest of it.

- **ProfessionsForever's own Theme list**: the skin shows up next to its own (Modern Dark,
  Blackout, Forever, ...). Pick "ElvUI" there; picking another skin takes it off again (the text and
  check boxes keep ElvUI's look until a reload, which ProfessionsForever offers).
- **ElvUI's look**: windows and the panels inside them on ElvUI's transparent backdrop, buttons and
  text boxes on its default one, all in ElvUI's border colour. A selected button, a focused text
  box and a button under the pointer light in ElvUI's value colour. ProfessionsForever's window
  opacity setting still applies on top of ElvUI's own.
- **ElvUI's colours, font, bars and icons**: the value colour is the accent, ElvUI's general font
  and outline the text, its status bar texture the bars, and icons are cropped as ElvUI's *Crop
  Icons* setting says. They follow ElvUI when you change them.
- **Skill bars and icons**: the skill bars flat like ElvUI's data bars, in its experience or value
  colour (or ProfessionsForever's animated art), with the selected recipe's expected skill-ups as
  a second segment in the rested colour; ElvUI's border round the icons, and the icons
  ProfessionsForever leaves uncropped cropped too. Each is a setting.
- **Eltruism**: its background pattern (Skins > ElvUI > SetTemplate) lands on the skin's
  backdrops by itself, as on every frame ElvUI templates.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadow option on,
  ProfessionsForever's windows get its shadow.

ProfessionsForever, Eltruism and WindTools are optional; without ProfessionsForever the plugin does
nothing.

## Use

Pick **ElvUI** in ProfessionsForever's options (Appearance > Theme), or click **Use the ElvUI
skin** under `/ec` > **ProfessionsForever Skin**; it switches at once. Also there: whether
ProfessionsForever takes ElvUI's font, and whether its windows get Eltruism's or WindTools' shadow.

## How it works

ProfessionsForever has no public skin API. Its skin system (its copy of ThreeLightsLib's
`Skin.lua`) is reachable through its global, `ProfessionsForever.UI`, and is built for skins that
other files add: its own EllesmereUI skin is one. The plugin adds itself the same way:

- a skin in `UI.skins` and `UI.skinOrder`, keyed by the folder name, with ElvUI's colours as its
  palette and `liveAccent` / `liveFont` for the value colour and font;
- a painter (`UI.AddPainter`) that takes ProfessionsForever's own backdrop off a frame and puts
  ElvUI's `SetTemplate` on a backdrop frame one level under it, hidden again when another skin
  paints the frame; the selected and hover states colour that backdrop; ElvUI's `HandleEditBox`
  and `HandleCheckBox` dress the game's boxes; bars take ElvUI's status bar texture;
- `UI.TrimIcon` wrapped so icons are cropped by `E.TexCoords` while the skin is in use, and cropped
  again after every `UI:ApplySkin`.

Before it adds anything it checks that every part of `ProfessionsForever.UI` it uses is there; if
an update of ProfessionsForever changes that, the skin stays out and says what is missing in the
error frame or BugSack. After ElvUI reads its media again (`E:UpdateMedia`) and after a setting
changes, the plugin takes the new colours and repaints while it is the skin.

The shadows come from [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), embedded in
`Libs\`: it reads Eltruism's and WindTools' own shadow options and makes the shadow their way.

With _DebugLog installed, `Debug.lua` logs whether the skin could register in a tab of its own under
`/dl`.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
It first fetches the `.pkgmeta` externals into `Libs\` (`lua tests/check.lua libs` does only that);
the game folder needs that `Libs\` copied in. `tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI,
ProfessionsForever, Eltruism and WindTools; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
