# StackedHub

StackedHub is a WindUI scaffold with an original demo that runs in a Roblox client supporting `game:HttpGet` and `loadstring`. The demo only changes its own UI state.

## Try the demo

After publishing the standalone repository to `celticslilac/StackedHub` on `main`, run:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/celticslilac/StackedHub/main/games/example.lua"))()
```

Alternatively, fetch `loader.lua` from the same base URL. With an empty place map, the loader opens the demo from any place. Once the map contains game modules, the loader uses `game.PlaceId` and reports unsupported places. The example stays directly loadable in either case.

## Files

- `loader.lua` maps place IDs to modules and passes the base URL to the selected module.
- `core/ui.lua` loads WindUI and centralizes shared window defaults and notifications.
- `games/example.lua` creates demo tabs, controls, and callbacks. Use its structure as the starting point for future game modules.
- `vendor/windui.lua` is the prebuilt WindUI bundle from the local checkout's `dist/main.lua`. Its MIT notice is in `vendor/WindUI-LICENSE.txt`.

For a different repository or branch, update the default base URLs in the loader and standalone example. Both also accept a base URL as their first argument.
