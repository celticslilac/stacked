# CLAUDE.md — stacked hub and Roblox Luau development workflow

## Repository overview

Open `C:\Users\tourist\Desktop\stacked` as the workspace. This is the standalone Git repo for the WindUI hub. Its remote is `https://github.com/celticslilac/stacked.git`, and the public loader reads from `main`.

### Where to work

| Path | Role |
| --- | --- |
| `core/ui.lua` | Shared WindUI theme, window defaults, and notifications. Edit this for UI changes across games. |
| `games/example.lua` | Original demo with Overview and Settings tabs. Use its optional UI argument as the pattern for future modules. |
| `loader.lua` | Public entry point. An empty PlaceId map opens the example. Add routes here as real modules are released. |
| `vendor/windui.lua` | Prebuilt WindUI from the local checkout. Its MIT license is next to it. |
| `build-dev.ps1` | Bundles WindUI, shared UI, and a selected game module into a versioned preview beside its source. |
| `engine/preview-builder/` | Interactive Rust menu that discovers modules in `develop/games/` and `games/` and calls the PowerShell bundler. |

### Local iteration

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

### Public release

The existing public entry point is:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/celticslilac/stacked/main/loader.lua"))()
```

Publish dependency changes together. For example, a change to the shared UI's API should ship alongside the game modules that call it. A separate private development repo was discussed but has not been configured as part of this work.

### Verified

- The public loader URL returned HTTP 200 after the repo rename.
- The Rust menu compiled on Windows. Release → example produced a versioned preview in `games/`. A temporary Development module built twice into `develop/games/`, incremented from v001 to v002, and its generated output stayed hidden from the game picker.
- An alternate module bundled successfully, and a missing module left the previous preview intact.
- Roblox rendering and runtime behavior still need an in-client check.

---

## Purpose and scope

Develop maintainable, evidence-driven Luau scripts for Roblox experiences to inspect and test. Treat Real as the mandatory analysis runtime.

**Required sequence:** scope → collect source/decompile → read and trace → design → implement → validate → document. Never skip analysis to produce speculative game-specific code.

## 1. Establish context

- Identify the requested feature, target place, build/version, execution context (client, server, shared module), and acceptance criteria.
- Inspect the repository and existing source exports before collecting anything new. Prefer original source over reconstructed code.
- Record whether Roblox Studio, Real, or only offline files are available. Never pretend to have runtime access.
- Read the relevant API documentation before using an unfamiliar function. Real APIs are not standard Roblox APIs.

## 2. Collect source and decompiles

Use Real's documented analysis functions where supported, the source are [Real API index](https://docs.projectreal.gg/llms.txt) if you need to check for any Real's related API then guide the user to run it

| API | Role in analysis |
|---|---|
| `getscripts()` | Candidate scripts in the instance cache; not an exhaustive source tree. |
| `getrunningscripts()` | Candidates associated with live execution threads. |
| `getloadedmodules()` | Modules currently loaded. |
| `decompile(scriptInstance)` | Reconstructed source when usable bytecode exists; may return nil. |
| `getscripthash(scriptInstance)` | Optional bytecode fingerprint for identifying changed inputs. |
| `writefile`, `readfile`, `listfiles` | Manage analysis artifacts in Real's workspace. |

For each selected script, record its full instance path, class, collection date, build identifier, source provenance, and collection status. Preserve raw decompiles unchanged; put annotations in separate files. Handle nil results and errors individually. Do not execute collected source or require unknown modules simply to inspect them. Never treat a missing decompile as proof that a script does not exist. Server-only source must come from any log from iterated tested server-side project access, not assumptions based on the client.

### 2.1 User's own scripts

The user has their own scripts for dumping scripts, and verify dumps so you can skip the steps of you doing the decompilation.
the scripts user has are 002_dump_scripts.luau, 003_verify_dump.luau intruct user to execute these files upon on working on new game.

## 3. Read the game's scripts before implementation

1. Locate the entry point for the requested feature if the user has requested.
2. Read the complete relevant functions and their callers, not only keyword matches.
3. Follow module imports, configuration, shared types, and public interfaces until the relevant dependency chain is understood.
4. Trace initialization, state transitions, inputs, outputs, events, cleanup, and error paths.
5. Map the client/server boundary. For owned projects, inspect both sides of any network contract and preserve server authority.
6. Compare reconstructed code against original source or controlled runtime observations where available. Decompiled names, control flow, and inferred types may be inaccurate.

Maintain an evidence table in `analysis/<place-id>-findings.md`:

| Claim | Source path and lines | Confidence | Validation needed |
|---|---|---|---|
| Example: controller initializes after UI is mounted | `Controller.luau:20-40` | inferred | Real App's Execution Test |

Use confidence labels `confirmed`, `inferred`, and `unknown`. Mark hypotheses explicitly. Do not invent instance paths, function signatures, event payloads, or server behavior.

## 4. Design the implementation

- Define a small implementation plan tied to the evidence table and acceptance criteria.
- Prefer existing public modules and Roblox services; introduce runtime-specific adapters only when necessary.
- Identify dependencies, lifecycle, failure modes, and client/server responsibilities.
- For a new networked feature, define the contract in owned source and validate permissions, input types, ranges, and rate limits on the server.
- If evidence is insufficient, collect the missing source or implement a clearly labeled mock rather than guessing.

## 5. Develop Luau scripts

- Use `--!strict` for new modules where practical, explicit types, descriptive names, and small functions.
- Separate configuration, feature logic, UI, and lifecycle management.
- Use `game:GetService()` for standard services; use bounded waits and handle missing instances.
- Prefer event-driven updates over busy loops. Use cancellation for tasks and disconnect event connections on teardown.
- Make start/stop operations idempotent. Handle respawn, repeated initialization, and missing dependencies.
- Keep secrets and authoritative game state on the server. Never embed credentials or send source to external destinations without authorization.
- Avoid unnecessary global state, dynamic code execution, and broad error suppression. Log actionable failures.
- Preserve existing project conventions and minimize unrelated changes.

Suggested module interface for a local feature or test harness:

```luau
--!strict
local Feature = {}
local running = false
local connections: {RBXScriptConnection} = {}

function Feature.start()
    if running then return end
    running = true
    -- Connect verified project interfaces here.
end

function Feature.stop()
    running = false
    for _, connection in connections do
        connection:Disconnect()
    end
    table.clear(connections)
end

return Feature
```

## 6. Validate and iterate

- Review changes against actual source and API documentation.
- Run the project's configured formatter, Luau analyzer, and ask the user to test from the output. Compilation alone is not proof of correct behavior.
- The user will be the one who test your output, after you're done with the development the user will use the OUTPUT lua files in Real Executor, user will provide you any error message eg. missing dependencies, malformed inputs, respawn, repeated start/stop, and cleanup.
- Check output logs, frame cost, memory growth, connection leaks, and regressions.
- On failure, record expected vs. observed behavior, return to the relevant source, revise the hypothesis, and retest.
- Never label an unexecuted test as passed. Distinguish static review, compilation, and runtime verification.

## 7. Suggested project organization

```text
CLAUDE.md
reference/
  source/            # original source snapshots, if needed
  decompiled/        # immutable reconstructed source
  manifest.json      # provenance, paths, fingerprints, collection status
analysis/
  findings.md        # evidence and uncertainties
  architecture.md    # dependency and lifecycle notes
src/                 # new or modified Luau code
tests/               # test cases and mocks
```

Adapt to the existing repository rather than creating duplicate directories. Keep private source exports out of public commits and release artifacts.

## 8. Required agent handoff

Report the feature implemented, scripts inspected, evidence supporting key decisions, changed files, runtime requirements, test results, and remaining limitations. Include exact reproduction steps for the user.

## Definition of done

- [ ] Scope and execution context established.
- [ ] Relevant source decompiles collected and read.
- [ ] Dependencies and client/server boundaries understood or explicitly marked unknown.
- [ ] Implementation follows verified interfaces and existing conventions.
- [ ] Failure handling and cleanup reviewed.
- [ ] Tests run where possible; unverified behavior disclosed.
- [ ] Source provenance and changes documented.

## Documentation references

- [Real API index](https://docs.projectreal.gg/llms.txt)
- [Real script API](https://docs.projectreal.gg/en/reference/scripts/index.md)
- [Real decompile](https://docs.projectreal.gg/en/reference/scripts/decompile.md)
- [Real filesystem API](https://docs.projectreal.gg/en/reference/filesystem/index.md)
- [Roblox Creator documentation](https://create.roblox.com/docs)
- [Luau documentation](https://luau.org/)

The Real API summaries above were checked against its published index. Individual function pages and runtime behavior were not independently verified. Recheck the installed version before relying on exact behavior.
