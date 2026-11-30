# RAM investigation — 2026-11-12

The debug overlay's `Anon/file/shared` values are Linux `RssAnon`, `RssFile` and `RssShmem`, read from `/proc/self/status`. They are components of the displayed resident RAM, not three additional engine allocations. Anonymous memory includes application/driver heaps and allocator retention; file memory includes resident executable and library mappings; shared memory includes shared and driver mappings. GPU estimates can overlap resident RAM and must not be added to it. RSS alone does not establish a leak; proportional set size (PSS) from `/proc/<pid>/smaps_rollup` accounts for shared pages proportionally.

## Measured causes

The existing running `game_hot_reload` process (PID 435967) measured 343.50 MiB RSS during inspection. Grouping `/proc/435967/smaps` by mapping found 82.01 MiB RSS for `libnvidia-gpucomp.so.620.70.06` (22.14 MiB PSS), 24.86 MiB for `libnvidia-glcore.so.620.70.06` (11.33 MiB PSS), and 15.78 MiB for `libVkLayer_khronos_validation.so`. These are graphics compiler/driver and debug validation overhead. Do not describe file-backed RSS as leaked widget heap or disable validation to disguise memory consumption. Production already passes `ODIN_DEBUG=false` to GPU device creation.

Four loaded hot-reload generations (`app_0.so` through `app_3.so`) each contributed about 8.6–8.7 MiB RSS. `host_lifecycle.odin:perform_reload` retains old APIs/libraries until shutdown; the retained mappings accumulate across reloads. Persistent state can contain procedure pointers and references into old DLLs, so blindly unloading old generations is unsafe. This retention is unchanged by this fix. A fresh process removes historical generations; a production build has no hot-reload DLL history.

The running process also had 50.24 MiB of unnamed mappings, 45.23 MiB of heap and 17.34 MiB mapped through `/dev/nvidiactl`. These mapping totals describe residency, not attribution to particular Odin allocations. The screenshot and process inspection were taken at different times; their totals should not be treated as the same sample.

## Fixes

Decision 1, small initial atlas: reduce `ATLAS_DEFAULT_SIZE` from 2048 to 512. A 2048² RGBA atlas retained 16 MiB of CPU pixels and requested another 16 MiB on the GPU despite the screenshot reporting only 0.21 MiB occupied. A 512² sheet uses 1 MiB per copy. Existing eviction, repack, growth, overflow and shutdown paths remain responsible for residency. The maximum remains 8192; glyph capacity grows when needed.

Smaller initial sheets exposed a growth gap: a glyph wider than the next doubled sheet failed even when it fit within the device limit. `font_atlas_try_grow` now computes a sufficient size by capped doubling before allocating and repacks once. Ordinary pressure still doubles. A regression test requests a 1200×32 region from the default sheet and verifies growth to 2048 without allocating an overflow sheet. Existing cap and survivor tests cover bounded growth and glyph retention.

Decision 2, small initial batches: reduce `BATCH_INITIAL_VERT_CAPACITY` from 65536 to 4096. Both frame slots previously requested 15.50 MiB combined before drawing any UI; they now start at 0.97 MiB combined. Existing geometric growth handles larger scenes. This change reduces requested GPU capacity; its effect on RSS depends on the driver's memory placement and must not be claimed as an additional measured RAM saving.

The memory regression checks enforce a 1 MiB initial CPU/GPU atlas and a combined initial batch GPU budget below 1 MiB. Cleanup remains on the existing resource teardown paths; no new runtime allocations or persistent state fields were introduced.

## Controlled before/after measurement

A separate debug executable rendered the consumer's `app.main_ui` for 120 frames with the debug overlay enabled, then printed `Get_Render_Stats().memory`, `/proc/self/status` and `/proc/self/smaps_rollup`. Both builds used the same UI, settings, GPU and compiler flags, with one fresh process each. This isolates the resource-sizing change from old DLL generations. The temporary harness and raw outputs are under ignored `build/memory_profile/` (`main.odin`, `before.log`, `after.log`).

| Metric | Before (MiB) | After (MiB) |
| --- | ---: | ---: |
| Process resident RAM | 295.02 | 280.27 |
| Process peak resident RAM | 343.57 | 299.09 |
| Anonymous resident RAM | 83.25 | 68.61 |
| File resident RAM | 189.69 | 189.59 |
| Shared resident RAM | 22.08 | 22.08 |
| PSS | 165.04 | 150.16 |
| Atlas CPU pixels | 16.00 | 1.00 |
| Atlas estimated GPU allocation | 16.00 | 1.00 |
| Batch estimated GPU capacity | 15.50 | 0.97 |

This run saved 14.74 MiB resident RAM, 14.88 MiB PSS and 44.48 MiB peak RAM. Driver and file-backed memory remains substantial; these single-run results are not a guarantee for every route, DPI, font workload or GPU. The comparison preceded the large-glyph growth fix, which does not execute for this ordinary UI workload. No live process was restarted or patched as part of profiling.

## Validation

The changed constant assertions failed before the sizing change. The real-GPU large-glyph test failed before the growth fix. The consumer passes `odin check app -no-entry-point -vet -strict-style -collection:libs=oni/libs`. The code-guidelines scan reports no findings and no cleanup changes; its report is `oni/.refactor/reports/2026-11-12-code-guidelines-f2d27d.md`. `bash oni/scripts/test_all.sh --gpu-backend vulkan` passed all five packages with tracking-allocator leak checks: colors 55, tengu 190, vector 140, oni 1322 and widgets 519, for 2226 tests total. `git diff --check` passed in both repositories.

The initial sandbox-only test run could not initialize SDL video; those failures do not validate GPU behavior. GPU verification runs outside the sandbox with access to the host display and devices. Raw full-suite output is `build/memory_profile/tests-gpu.log`.

Rebuild and start a fresh app process to apply the smaller startup allocations. Existing atlases and batch buffers retain their previous capacities across ordinary hot reload; old DLL mappings are released when the host exits. The user's running app was left untouched. No commits were created.

## Inspection of the user's actual release process — 2026-11-12 17:19 UTC

Inspected PID 855600, executable `/home/ninja/Projects/oni-app/build/production/oni-app`, launched as `./build/production/oni-app`. This is the running production process, not the temporary debug harness above. No hot-reload app DLLs or Khronos validation library are mapped. Earlier explanations involving accumulated DLL generations and validation do not apply to this process.

`/proc/855600/status` reported 254.84 MiB RSS: 63.18 MiB anonymous, 167.84 MiB file and 23.83 MiB shared; peak RSS was 269.85 MiB. The screenshot's 251.7 MiB was an earlier sample. A second read during inspection returned identical RSS and category counters; this short observation does not establish long-term stability.

Grouping every `smaps` mapping by its actual pathname gives the following disjoint breakdown. Library rows include their anonymous writable pages; do not add the separate 63.18 MiB anonymous total to this table.

| Mapping group | RSS (MiB) | PSS reported by smaps (MiB) |
| --- | ---: | ---: |
| NVIDIA libraries | 117.879 | 39.098 |
| Intel Vulkan driver (`libvulkan_intel.so`) | 13.496 | 6.992 |
| Release executable | 8.746 | 8.746 |
| Unnamed anonymous mappings | 33.969 | 33.969 |
| Process heap | 16.766 | 16.766 |
| Main thread stack | 2.309 | 2.309 |
| NVIDIA device mappings (`/dev/nvidiactl`, etc.) reported by smaps | 16.480 | 16.477 |
| Other libraries and files, including SDL, FreeType, HarfBuzz and the font file | 21.371 | 9.232 |
| Additional residency counted in status, not attributed by smaps | 23.828 | Unavailable |

The NVIDIA library group includes 82.012 MiB RSS for `libnvidia-gpucomp.so.620.70.06`, 26.730 MiB for `libnvidia-glcore.so.620.70.06` and 7.488 MiB for `libnvidia-glvkspirv.so.620.70.06`, plus smaller NVIDIA libraries. The Intel Vulkan library is also mapped; the snapshot establishes residency but does not establish why the loader kept it or whether excluding it would preserve the intended adapter selection.

The 63.18 MiB anonymous counter divides exactly into 33.97 MiB unnamed mappings, 16.77 MiB heap, 2.31 MiB main stack and 10.13 MiB anonymous pages within executable/library/device mappings. These are mapping classes, not allocations attributed to engine procedures: Odin and graphics-driver allocations can share the process heap and unnamed mappings. Exact call-site ownership requires allocation tracing or an instrumented reproduction; `/proc` cannot provide it. The overlay's texture and arena counters overlap these mappings and cannot be added as independent categories.

There is a material accounting limitation: `smaps_rollup` reports 231.02 MiB RSS and 133.59 MiB PSS, with 92.07 MiB private pages and 138.95 MiB shared pages. Its anonymous total agrees exactly with status; its non-anonymous total agrees with status's file total to within 4 KiB. Almost all of status's 23.83 MiB shared-memory category is absent from smaps accounting. GPU device mappings are present, including mappings reporting zero smaps RSS, but this observation does not prove which one owns the missing residency. Consequently 133.59 MiB is the proportional memory reported for the accounted mappings, not a complete measurement of the process's physical RAM cost. Do not silently discard the 23.83 MiB or attribute it to a specific allocation.

Raw `status`, `smaps`, `smaps_rollup`, `maps` and a parsed `summary.json` are saved under ignored `build/memory_profile/release-855600/`. Inspection read process metadata and device FD paths; it did not attach a debugger, inspect heap contents, restart the app, change driver settings or modify code.
