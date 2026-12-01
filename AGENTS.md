# AGENTS.md

Oni is an immediate-mode, props-declared UI toolkit on SDL3 + SDL_GPU with engine-retained interaction state. Widgets are **controlled** (app owns domain values via props down / events up) and **fully composable** (nest via `child` / `Children`, not monolithic). It is a **framework package** that a consumer project imports (typically as `./oni`). Tengu is a standalone animation package under `libs/tengu` with no Oni dependency.

## Consumer layout

```
<project>/                 # user-owned
  main.odin                # hot-reload host (see oni/templates/main.odin)
  release/main.odin        # production host (see oni/templates/release/main.odin)
  app/                     # app sources — DLL in dev, static in release (see oni/templates/app/)
  assets/                  # runtime assets (fonts, textures)
  build/hot_reload/        # app.so + logs (generated)
  build/production/        # release binary + staged assets (generated)
  game_hot_reload          # host binary (generated)
  oni/                     # this framework
```

## Framework layout (`oni/`)

| Path | Role |
|------|------|
| `*.odin`, `widgets/`, `set/` | Engine: GPU, layout, draw, fonts, UI frame, hot-reload lifecycle |
| `api.odin` | Public PascalCase aliases for the engine API |
| `shaders/` | UI shaders (SPIR-V embedded via `#load`) |
| `assets/fonts/` | Engine default Inter faces (`#directory`; fallback when settings.kdl has no faces) |
| `libs/colors`, `libs/tengu` | Standalone libs via `-collection:libs=...` |
| `templates/main.odin` | Starter hot-reload host |
| `templates/release/main.odin` | Starter production host (static link) |
| `templates/app/` | Starter app (routes, components, theme, exports) |
| `fixtures/` | Test-only assets (fonts) |
| `scripts/build_hot_reload.sh` | Dev: build, run, watch, stop (operates on the **parent** project) |
| `scripts/build_production.sh` | Release: optimized static binary + staged assets / package |
| `scripts/lib_build.sh` | Shared deps / shader helpers for build scripts |
| `scripts/test_all.sh` | Package test runner (debug + leak checks) |
| `scripts/test_build_production.sh` | Production build contract checks |
| `odin_collections.sh` | Shared `-collection:libs=oni/libs` flags |

## Build & run

From the consumer project (or anywhere; the script resolves the project as the parent of `oni/`):

**Development (hot reload):**

```bash
./oni/scripts/build_hot_reload.sh run      # build app.so + host, start, watch app/ + oni/ + main.odin
./oni/scripts/build_hot_reload.sh build    # rebuild app.so only (hot-reloads if running)
./oni/scripts/build_hot_reload.sh restart  # fresh window
./oni/scripts/build_hot_reload.sh stop
```

Flags: `-vet -strict-style -debug`. In-app: **F5** force reload, **F6** force restart.

**Production (static release):**

```bash
./oni/scripts/build_production.sh build    # optimized exe + assets into build/production/
./oni/scripts/build_production.sh run
./oni/scripts/build_production.sh smoke   # run ONI_SMOKE_FRAMES then exit (default 3)
./oni/scripts/build_production.sh package
./oni/scripts/build_production.sh clean
./oni/scripts/test_build_production.sh
```

Flags: `-vet -strict-style -o:speed -disable-assert` (no `-debug`, no DLL). Creates `release/main.odin` from the template when missing. Override binary name with `ONI_APP_NAME`. Bundles non-GPU shared libs into `build/production/lib/` with `$ORIGIN/lib` rpath (Vulkan ICD stays on the OS). `#+test` sources are excluded from this build.

Override project root if needed: `ONI_PROJECT_ROOT=/path/to/project ./oni/scripts/build_hot_reload.sh run`.

Needs `odin`, `glslc`, SDL3 (dual-source GPU; see `oni/third_party/sdl3/`), SDL3_image, FreeType, HarfBuzz; Linux watch needs `inotify-tools`. Build the pinned patched SDL into `oni/build/sdl3` with `./oni/third_party/sdl3/build_sdl3.sh` (auto-linked via `odin_collections.sh`).

## Tests

Run from anywhere (the script `cd`s to the framework root):

```bash
./oni/scripts/test_all.sh                  # all packages: colors, tengu, oni, widgets
./oni/scripts/test_all.sh colors tengu     # subset
./oni/scripts/test_all.sh --asan           # AddressSanitizer (+ leak detection)
./oni/scripts/test_all.sh --valgrind       # re-run kept binaries under Valgrind
./oni/scripts/test_all.sh --report-memory  # always print per-test memory usage
odin test . -debug                         # engine package only (manual; from oni/)
```

Always enabled by `test_all.sh`: `-vet -strict-style -debug -keep-executable`, plus Odin tracking-allocator defines that report leaks and fail the suite on bad memory. Binaries land under `oni/build/test/` (gitignored). `oni` / `widgets` link FreeType + HarfBuzz. Font tests use `fixtures/fonts/` (not the consumer `assets/`).

Tests live as `*_test.odin` next to the package under test. Prefer `./oni/scripts/test_all.sh` over ad-hoc `odin test` so leak checks stay consistent.

## Architecture (do not reinvent)

Oni is an **immediate-mode, props-declared UI with engine-retained interaction state**: the app rebuilds the widget tree every frame from current state and declarative `*_Props` (config down; lifecycle on Layout; input `on_*` on Draw). **`*_Config` is data only** (no procs); **`*_Props` is `config` plus procedures only** — non-procedure values belong on `config`. Widgets are **controlled** and **fully composable** — not a retained object graph and not fully stateless. **App domain state** lives in `Persistent.app`; **engine UI chrome** lives in `State.widget` / `State.ui`.

Each frame, inside `present_frame`, `o.Render(main_ui)` runs the UI tree **twice**:

1. **Layout** — register nodes, measure, mount/unmount, solve flex/grid on space end
2. **Draw** — after `ui_end_layout_pass` (stack/hit/tab): hit-test / events, paint from `o.ui_layout_rect`; do not re-solve layout

Widgets branch on `o.ui_pass()`. Keep both passes’ tree structure identical for the same ids. Coordinates are logical design pixels; DPI scale is handled by the engine. The host keeps heap `Persistent` (`app/exports.odin`) across DLL swaps.

|Name|	Fit|
|-|-|
|Immediate-mode UI (IMGUI) | Core: rebuild every frame, no app-owned widget object graph|
|Controlled widgets | App owns domain values; widgets take value/config via props and report changes via `on_*`|
|Fully composable | Widgets nest via `child` / `Children`; build UIs from small widgets, not monoliths|
|Declarative configuration / props-driven	| Widgets declare look/behavior via *_Props + config (data on config; procs on props)|
|Unidirectional data flow (partial)	| App domain: props down, events up — like React’s data story, without a VDOM|
|Hybrid retained interaction state	| Engine keeps focus/scroll/caret/drags across frames — not “pure” IMGUI|

Full narrative: `oni/docs/ARCHITECTURE.md`.

**Hot reload:** App + engine state live in heap `Persistent` (`app/exports.odin`). Host keeps the pointer across DLL swaps. GPU/font/atlas live in engine state and are rebound on reload. Do not put long-lived UI state in package globals outside `Persistent` / engine state. Host CWD is the consumer project root (exe dir), so `build/hot_reload/app.so` and `assets/` resolve there.

**Product config:** Set required `APP_TYPE` and `FRAME_MODE` in `app/globlas/global.odin` (`APP_TYPE` → shortcut pack; `FRAME_MODE` → pacing). Omitting `FRAME_MODE` is a compile error. Do not edit `exports.odin` for those values; do not put them in `settings.kdl` (user prefs only: window, DPI, fonts, shortcuts). See `oni/docs/FRAME_MODES.md`.

**Coordinates:** Layout and widgets use logical design pixels; DPI scale is handled by the engine.

**App → engine:** Prefer `oni/api.odin` names (`o.Begin_Screen`, `o.Render`, `o.Load_Texture`, …). Import engine as `o`, widgets as `w`, set helpers as `set`. `Load_Texture` is non-blocking: `ok` means the request was accepted (handle may be `Pending`); use `Texture_Status` / Ready dimensions before sampling. Disk decode runs on workers; the owner commits surfaces and GPU uploads on drain (present / run_frame). Failed stays Failed until `Retry_Texture`; `Unload_Texture` releases references. **Asset batch:** `o.Submit_Asset_Batch`, `o.Load_Texture_Batch`, `o.Load_Svg_File_Batch`, `o.Load_Svg_Memory_Batch`, `o.Get_Asset_Batch_Status`, `o.Get_Asset_Item_Status`, `o.Cancel_Asset_Batch`, `o.Destroy_Asset_Batch`; async singles share the same admission (`o.Svg_Load_Status`, `o.Svg_Load_Asset`). See `oni/docs/BATCH.md`.

## Memory

Every manual allocation must have a matching cleanup path — either explicit `delete`/`free` or bulk release via an arena. run tests after changes that allocate.

**Allocators in this codebase:**

| Allocator | Lifetime | Cleanup |
|-----------|----------|---------|
| `context.temp_allocator` | Current frame / proc scratch | Wiped by the engine each frame (`free_all`); do not `delete` |
| Layout frame arena (`layout_frame_allocator()`) | One layout frame | `layout_frame_arena_reset` each frame; destroyed on shutdown |
| `context.allocator` (heap) | Until explicitly freed | `delete` for slices/maps/strings; `free` for `new` |

**Rules:**

- Pick the allocator deliberately — do not heap-allocate ephemeral data and rely on process exit
- Long-lived maps, dynamic arrays, and copied strings need `delete` (or key `delete` when removing map entries) in shutdown, unmount, or resize paths — see `ui_shutdown`, `widget_shutdown`, `layout_shutdown`
- When the layout frame arena is active (`layout_uses_frame_arena()`), arena-owned slices must not be `delete`d individually; the arena reset frees them
- Temp-allocator strings/keys that must survive a frame wipe need explicit retention (e.g. `widget_retain_key` before storing in maps)
- Hot-reload `Persistent` is `free`d in `app_shutdown`; clear or `delete` any heap fields inside it before teardown
- In tests and short-lived procs, use `defer delete(...)` / `defer free(...)` for heap allocations made in the test body


## Layout / draw pass

Layout owns sizing/positioning and Draw paints only.

Each frame the UI tree runs **twice** via `o.Render(main_ui)` (`ui.odin`):

1. **Layout** — `ui_pass() == .Layout`: register nodes, measure intrinsics, run mount/unmount lifecycle, solve flex/grid on space end
2. **Draw** — after `ui_end_layout_pass()`: same procs run again with `ui_pass() == .Draw`; read `ui_layout_rect(id)`, handle input/events, emit draw commands

Between passes `ui_end_layout_pass` runs layer/anchor solve, stack order, pointer hit, focus/tab, and shortcuts, then resets auto/static id maps so Draw regenerates the same keys.

**Widget shape** (see `widgets/button.odin`):

```odin
if o.ui_pass() == .Layout {
	// lifecycle, Children(...), register tab order — then return
	return
}
// Draw: prepare, hit-test / events, Draw_*, Children(...)
```

Rules:

- Branch on `o.ui_pass()`; do not invent a separate draw walk
- Layout pass: build the tree (`Children` / layout nodes); avoid GPU draw calls
- Draw pass: use solved rects from `o.ui_layout_rect`; do not re-solve layout
- Keep both passes’ tree structure identical for the same ids (children order, conditional widgets)
- App code calls `o.Render(...)` once; only call `ui_end_layout_pass` / `ui_end_frame` manually if you are not using `Render`
- Fully implement without backwards compatibility, legacy or temporary code
- Ensure defense-in-depth
- Cleaned up all manual memory
- Exit criteria wis when you can clearly and confidently say there are no gaps in the implementation

Frame order around this: poll input → `ui_begin_frame` → app tick → `present_frame` (`o.Render`: layout → `ui_end_layout_pass` → draw → `ui_end_frame`) → host `end_frame`.



## Widget conventions

Follow existing widgets (`oni/widgets/button.odin`). Full model: `oni/docs/ARCHITECTURE.md`.

- `*_Config`, `*_State`, `*_Event`, `*_Props` types
- **Config vs props:** `*_Config` is data only (`Widget_Config` + domain values) — never `proc` fields. `*_Props` is `config` plus procedures only (`child`, `on_*`, formatters, matchers, …). Non-procedure values belong on `config`. Use `config.disabled` / `set.Disabled`, not a props-level `disabled: bool`
- Theme base via a private `*_theme_base` proc
- Style overrides through `set.*` helpers, not raw unset fields when a set helper exists
- Stable `config.id` strings for focus / `GetElementById` / `FocusElement`
- Controlled: App owns domain values; pass them in via `config` and update through `on_*` handlers — do not hide app state inside the widget
- Fully composable: nest widgets via `child` / `Children`; prefer small composable pieces over monolithic widgets

Demo UI lives under the consumer `app/routes/` and `app/ui/` (templates ship under `templates/app/`); shared chrome under `app/components/`.

CSS ↔ style field mapping: see `oni/docs/attributes.md`. Layout is flex-like (row/column ± wrap) plus CSS-like grid for `kind = .GRID` (`layout_grid.odin` / `w.Grid`).

## Tengu

Own state; pass `dt` in **seconds**; use `*_Params(T)` structs and `Animatable(T)` adapters. Import as `libs:tengu`. See `libs/tengu/README.md` and `libs/tengu/STABILITY.md` before changing public APIs.

## Coding norms

- Match surrounding Odin style; build already enforces `-vet` and `-strict-style`
- Prefer small, focused procs; document non-obvious exported/hot-reload entry points
- Keep shaders in `shaders/`; rebuild runs `glslc` via the build script
- Do not commit `build/`, `game_hot_reload`, or compiled `.so`/`.dll`/`.dylib`
- ALways fully implement without backwards compatibility, demo or legacy code.
- New lines before and after if and return statements
- Use DRY and YAGNI

## Boundaries

- Do not replace the custom widget system with Dear ImGui or another GUI library
- Do not break the hot-reload export surface in `app/exports.odin` / `templates/app/exports.odin` without updating the host (`host_lifecycle.odin` / reloader)
- Do not add Tengu → Oni coupling; Tengu must stay standalone
- Avoid drive-by refactors outside the requested change
- Do not put a demo `app/` inside the framework repo; consumers own `app/`

