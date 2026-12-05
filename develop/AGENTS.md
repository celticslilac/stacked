# AGENTS.md — Roblox Luau development workflow

## Purpose and scope

Develop maintainable, evidence-driven Luau scripts for Roblox experiences you own or are explicitly authorized to inspect and test. Treat Real as an optional analysis runtime, not as a replacement for Roblox Studio. Do not bypass access controls, anti-cheat, server validation, or other players' privacy. Use isolated test places and test accounts.

**Required sequence:** scope → collect source/decompile → read and trace → design → implement → validate → document. Never skip analysis to produce speculative game-specific code.

## 1. Establish context

- Identify the requested feature, target place, build/version, execution context (client, server, shared module), and acceptance criteria.
- Inspect the repository and existing source exports before collecting anything new. Prefer original source over reconstructed code.
- Record whether Roblox Studio, Real, or only offline files are available. Never pretend to have runtime access.
- Read the relevant API documentation before using an unfamiliar function. Real APIs are not standard Roblox APIs.

## 2. Collect source and authorized decompiles

Use the smallest relevant set of scripts. For an owned experience, prefer Studio or the source repository. If only authorized bytecode is available, use Real's documented analysis functions where supported.

| API | Role in analysis |
|---|---|
| `getscripts()` | Candidate scripts in the instance cache; not an exhaustive source tree. |
| `getrunningscripts()` | Candidates associated with live execution threads. |
| `getloadedmodules()` | Modules currently loaded. |
| `decompile(scriptInstance)` | Reconstructed source when usable bytecode exists; may return nil. |
| `getscripthash(scriptInstance)` | Optional bytecode fingerprint for identifying changed inputs. |
| `writefile`, `readfile`, `listfiles` | Manage authorized analysis artifacts in Real's workspace. |

For each selected script, record its full instance path, class, collection date, build identifier, source provenance, and collection status. Preserve raw decompiles unchanged; put annotations in separate files. Handle nil results and errors individually. Do not execute collected source or require unknown modules simply to inspect them. Never treat a missing decompile as proof that a script does not exist. Server-only source must come from authorized server-side project access, not assumptions based on the client.

## 3. Read the game's scripts before implementation

1. Locate the entry point for the requested feature.
2. Read the complete relevant functions and their callers, not only keyword matches.
3. Follow module imports, configuration, shared types, and public interfaces until the relevant dependency chain is understood.
4. Trace initialization, state transitions, inputs, outputs, events, cleanup, and error paths.
5. Map the client/server boundary. For owned projects, inspect both sides of any network contract and preserve server authority.
6. Compare reconstructed code against original source or controlled runtime observations where available. Decompiled names, control flow, and inferred types may be inaccurate.

Maintain an evidence table in `analysis/findings.md`:

| Claim | Source path and lines | Confidence | Validation needed |
|---|---|---|---|
| Example: controller initializes after UI is mounted | `Controller.luau:20-40` | inferred | Studio test |

Use confidence labels `confirmed`, `inferred`, and `unknown`. Mark hypotheses explicitly. Do not invent instance paths, function signatures, event payloads, or server behavior.

## 4. Design the implementation

- Define a small implementation plan tied to the evidence table and acceptance criteria.
- Prefer existing public modules and Roblox services; introduce runtime-specific adapters only when necessary for authorized testing.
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
- Run the project's configured formatter, Luau analyzer, and tests when available. Compilation alone is not proof of correct behavior.
- In Studio or an authorized isolated runtime, test normal operation, missing dependencies, malformed inputs, respawn, repeated start/stop, and cleanup.
- For client/server features, use a multi-client Studio session and verify that the server rejects invalid requests.
- Check output logs, frame cost, memory growth, connection leaks, and regressions.
- On failure, record expected vs. observed behavior, return to the relevant source, revise the hypothesis, and retest.
- Never label an unexecuted test as passed. Distinguish static review, compilation, and runtime verification.

## 7. Suggested project organization

```text
AGENTS.md
reference/
  source/            # authorized original source snapshots, if needed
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

Report the feature implemented, scripts inspected, evidence supporting key decisions, changed files, runtime requirements, test results, and remaining limitations. Include exact reproduction steps for the authorized test environment. If no source or runtime was available, state that clearly.

## Definition of done

- [ ] Scope and execution context established.
- [ ] Relevant source or authorized decompiles collected and read.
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
