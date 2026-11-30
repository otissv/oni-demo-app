package main

import app "../../app"
import docs "../../app/docs"
import g "../../app/globlas"
import o "../../oni"
import "core:fmt"
import "core:slice"
import "core:time"
import sdl "vendor:sdl3"

Mode :: enum { Main, Idle, Hover, Burst, Image }
@(private)
mode: Mode
@(private)
cpu_ms: f64

@(private)
require :: proc(ok: bool) {
	if !ok {

		panic("File-drop benchmark verification failed")
	}
}

@(private)
profile_ui :: proc() {
	if mode == .Main {
		app.main_ui()

		return
	}

	o.Begin_Screen()
	docs.Widget_File_Drop()
	o.End_Screen()
}

@(private)
profile_draw :: proc() {
	start := time.tick_now()
	o.Render(profile_ui)
	cpu_ms = time.duration_milliseconds(time.tick_since(start))
}

@(private)
push :: proc(kind: sdl.EventType, path: cstring = nil) {
	rect: o.Rect
	for node in o.state.ui.layout.nodes {
		if node.ui_id in o.state.file_drop.targets {
			rect = node.rect

			break
		}
	}
	w, h: i32
	require(sdl.GetWindowSize(o.state.window, &w, &h))
	dpi := o.state.dpi
	x := (rect.x + rect.w * 0.5) * dpi.scale * f32(w) / f32(dpi.drawable_w)
	y := (rect.y + rect.h * 0.5) * dpi.scale * f32(h) / f32(dpi.drawable_h)
	event := sdl.Event{drop = {commonEvent = {type = kind}, windowID = sdl.GetWindowID(o.state.window), x = x, y = y, data = path}}
	require(sdl.PushEvent(&event))
}

main :: proc() {
	app.app_init_window()
	app.app_init()
	require(app.app_should_run())
	g.app.settings_path = "/tmp/oni-file-drop-profile-settings.kdl"
	defer app.app_shutdown()
	app.app_update()
	o.Set_Debug_Overlay(false)
	_ = sdl.SetWindowAlwaysOnTop(o.state.window, true)
	_ = sdl.RaiseWindow(o.state.window)
	immediate := sdl.WindowSupportsGPUPresentMode(o.state.gpu, o.state.window, .IMMEDIATE)
	if immediate {
		require(sdl.SetGPUSwapchainParameters(o.state.gpu, o.state.window, .SDR, .IMMEDIATE))
	}
	fmt.printf("immediate=%v debug=%v\n", immediate, ODIN_DEBUG)

	for next_mode in Mode {
		mode = next_mode
		for _ in 0 ..< 8 {
			o.Run_Frame(nil, profile_draw, nil)
			free_all(context.temp_allocator)
		}
		samples, cpu: [80]f64
		for i in 0 ..< len(samples) {
			if mode == .Hover {
				push(.DROP_POSITION)
			} else if mode == .Burst && i % 20 == 0 {
				push(.DROP_BEGIN)
				for _ in 0 ..< 512 { push(.DROP_FILE, "/tmp/metadata-only.txt") }
				push(.DROP_COMPLETE)
			} else if mode == .Image && i == 0 {
				push(.DROP_BEGIN)
				push(.DROP_FILE, "build/file_drop_profile/preview.bmp")
				push(.DROP_COMPLETE)
			}
			start := time.tick_now()
			o.Run_Frame(nil, profile_draw, nil)
			samples[i] = time.duration_milliseconds(time.tick_since(start))
			cpu[i] = cpu_ms
			free_all(context.temp_allocator)
		}
		sum: f64
		for sample in samples { sum += sample }
		slice.sort(samples[:])
		slice.sort(cpu[:])
		stats := o.Get_Render_Stats()
		fmt.printf("mode=%v fps=%.1f frame_avg=%.3f p95=%.3f max=%.3f cpu_p95=%.3f draws=%d\n", mode, 80_000 / sum, sum / 80, samples[75], samples[79], cpu[75], stats.draw_calls)
		if immediate {
			require(samples[79] < 1000.0 / 60)
		} else {
			require(cpu[75] < 1000.0 / 60)
		}
		if mode == .Burst { require(g.app.file_drop_docs.count == 512) }
		if mode == .Image {
			require(g.app.file_drop_docs.preview_requested)
			require(o.Texture_Status(g.app.file_drop_docs.preview) == .Ready)
		}
		if mode != .Main {
			push(.DROP_COMPLETE)
		}
	}
}
