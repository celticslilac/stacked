# stacked

stacked is a WindUI scaffold with an original demo that runs in a Roblox client supporting `game:HttpGet` and `loadstring`. The demo only changes its own UI state.

## Try the demo

After publishing the standalone repository to `celticslilac/stacked` on `main`, run:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/celticslilac/stacked/main/games/example.lua"))()
```

Alternatively, fetch `loader.lua` from the same base URL. With an empty place map, the loader opens the demo from any place. Once the map contains game modules, the loader uses `game.PlaceId` and reports unsupported places. The example stays directly loadable in either case.

## Files

- `loader.lua` maps place IDs to modules and passes the base URL to the selected module.
- `core/ui.lua` loads WindUI and centralizes shared window defaults and notifications.
- `games/example.lua` creates demo tabs, controls, and callbacks. Use its structure as the starting point for future game modules.
- `vendor/windui.lua` is the prebuilt WindUI bundle from the local checkout's `dist/main.lua`. Its MIT notice is in `vendor/WindUI-LICENSE.txt`.

For a different repository or branch, update the default base URLs in the loader and standalone example. Both also accept a base URL as their first argument.

## Local development

Edit draft modules in `develop/games/` and shared UI in `core/ui.lua`. From the repo root, open the terminal menu:

```powershell
cargo run --manifest-path engine/preview-builder/Cargo.toml
```

Choose **Development** for `develop/games/` or **Release** for `games/`, then select the module. You can also run the builder directly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build-dev.ps1 -Source Develop -Game my-game
```

Without arguments, the script bundles `games/example.lua`. The builder writes the preview beside the selected source, for example `develop/games/my-game-preview-v001.lua`. Each build increments the highest existing preview number for that module in that directory. Generated previews are excluded from the menu and ignored by Git.

Paste the generated file into the Roblox client and rebuild after editing. The build uses local project files and WindUI's embedded icons. Follow the example module's `local baseUrl, ui = ...` convention to use the bundled UI.
