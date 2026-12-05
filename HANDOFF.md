# stacked handoff

Open `C:\Users\tourist\Desktop\stacked` as the workspace. This is the standalone Git repo for the WindUI hub. Its remote is `https://github.com/celticslilac/stacked.git`, and the public loader reads from `main`.

## Where to work

| Path | Role |
| --- | --- |
| `core/ui.lua` | Shared WindUI theme, window defaults, and notifications. Edit this for UI changes across games. |
| `games/example.lua` | Original demo with Overview and Settings tabs. Use its optional UI argument as the pattern for future modules. |
| `loader.lua` | Public entry point. An empty PlaceId map opens the example. Add routes here as real modules are released. |
| `vendor/windui.lua` | Prebuilt WindUI from the local checkout. Its MIT license is next to it. |
| `build-dev.ps1` | Bundles WindUI, shared UI, and a selected game module into a versioned preview beside its source. |
| `engine/preview-builder/` | Interactive Rust menu that discovers modules in `develop/games/` and `games/` and calls the PowerShell bundler. |

## Local iteration

From the repo root, run:

```powershell
cargo run --manifest-path engine/preview-builder/Cargo.toml
```

Choose a source, then choose a module:

- **Development** reads drafts from `develop/games/` and writes outputs such as `develop/games/my-game-preview-v001.lua`.
- **Release** reads modules from `games/` and writes outputs such as `games/example-preview-v001.lua`.

Preview numbers increment independently for each game and source folder. Each build keeps earlier previews. Generated files are ignored by Git and hidden from the menu. The old root-level `dev-preview.lua` has been retired.

Paste the newest preview into the Roblox client. The build embeds the local files and WindUI icon packs, so no GitHub push is needed. If Cargo is missing in an existing PowerShell session after installation, open a new terminal.

To build a draft directly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build-dev.ps1 -Source Develop -Game my-game
```

Without arguments, the PowerShell script bundles the Release example. Follow the demo's `local baseUrl, ui = ...` convention so new modules can use the local bundle and public loader. When a draft is ready, release the source module under `games/` and register its PlaceId in `loader.lua` if it should be routable.

## Public release

The existing public entry point is:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/celticslilac/stacked/main/loader.lua"))()
```

Publish dependency changes together. For example, a change to the shared UI's API should ship alongside the game modules that call it. A separate private development repo was discussed but has not been configured as part of this work.

## Verified

- The public loader URL returned HTTP 200 after the repo rename.
- The Rust menu compiled on Windows. Release → example produced a versioned preview in `games/`. A temporary Development module built twice into `develop/games/`, incremented from v001 to v002, and its generated output stayed hidden from the game picker.
- An alternate module bundled successfully, and a missing module left the previous preview intact.
- Roblox rendering and runtime behavior still need an in-client check.
