# Other people's work in this game

Unchanged copies unless noted. The full licence texts are in [licences/](licences).

| What | Where | From | Version | Licence |
|---|---|---|---|---|
| Trove, Signal | `src/shared/Vendor/Trove.luau`, `Signal.luau` | [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | commit 5437776752 | MIT |
| spr | `src/shared/Vendor/Spr.luau` | [Fraktality/spr](https://github.com/Fraktality/spr) | commit 665be1721c | MIT |
| ProfileStore | `src/server/Vendor/ProfileStore.luau` | [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | commit 45c9847cbc | Apache-2.0 |

**Sounds.** `src/client/Sound/Library.luau` plays sounds by *Pro Sound Effects* (Roblox user 7462895450) from the Creator Store, by id. Nothing is copied into this repository. Pages: `create.roblox.com/store/asset/<id>`.
The sounds of the map (`src/client/World/MapSounds.luau`, `BreakSounds.luau`) are by the same maker, found by title in the public Creator Store search on 30 December 2026.

**Built into Roblox**, used by path or name: particle textures under `rbxasset://textures/particles/`, the fonts Denk One, Titillium Web and Roboto Mono.

## tools/viewer (development tool, not part of the game)

| What | Where | Licence | Notice |
|---|---|---|---|
| stb_truetype 1.28, stb_image 2.34, stb_image_write 1.19, by Sean Barrett and contributors (https://github.com/nothings/stb) | `tools/viewer/render/vendor/` | MIT or public domain | at the end of each file |
| Fonts from Google Fonts (https://github.com/google/fonts) | `tools/viewer/fonts/` | SIL OFL 1.1, Apache 2.0, Ubuntu Font Licence 1.0 | `tools/viewer/fonts/NOTICES.txt` names every font's authors; the licence texts are beside it |
| Class and member names from the Roblox type definitions of luau-lsp (https://github.com/JohnnyMorganz/luau-lsp, MIT) | `tools/viewer/lib/api.json`, made by `gen_api.py` | MIT | names and types only, no code |

Anything added later gets a line here, with the page where it was seen and its licence.
