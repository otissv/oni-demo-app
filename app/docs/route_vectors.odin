package oni_docs

import "core:fmt"
import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import g "../globlas"

@(private)
VECTOR_DOCS_CREATE :: `import o "oni"
import w "oni/widgets"
import set "oni/set"

// During initialization; store the handle in Persistent.app.
commands := [?]o.Vector_Path_Command{
	{kind = .Move, points = {0 = {20, 90}}},
	{kind = .Cubic, points = {{55, 5}, {145, 5}, {180, 90}}},
	{kind = .Line, points = {0 = {100, 65}}},
	{kind = .Close},
}
app.path, app.path_error = o.Vector_Create_Path(commands[:])
// A non-None error means creation failed; present it in your UI.

// During teardown, before engine shutdown:
// _ = o.Vector_Destroy_Path(app.path)`

@(private)
VECTOR_DOCS_DRAW :: `w.Vector({
	config = {
		id = "curve",
		viewport = {0, 0, 200, 100},
		width = set.Width(400),
		height = set.Height(200),
		fit = .Contain,
	},
	draw = proc(_: w.Vector_State, canvas: w.Vector_Canvas) {
		app.path_error = o.Draw_Vector_Path(
			app.path, o.Solid_Paint({56, 189, 248, 255}),
			canvas.transform,
		)
	},
	on_error = proc(error: o.Vector_Error, _: []o.Svg_Diagnostic) {
		app.path_error = error
	},
})`

@(private)
VECTOR_DOCS_PAINT :: `stops := []o.Vector_Gradient_Stop{
	{offset = 0, color = {56, 189, 248, 255}},
	{offset = 1, color = {99, 102, 241, 255}},
}
paint := o.Linear_Paint({
	x1 = 0, y1 = 0, x2 = 1, y2 = 1,
	units = .Object_Bounding_Box,
	stops = stops,
})
err := o.Draw_Vector_Path(app.path, paint, canvas.transform)
// Inspect err before recording another operation.
stroke_error := o.Draw_Vector_Path(
	app.path, o.Solid_Paint({15, 23, 42, 255}), canvas.transform,
	op = .Stroke,
	stroke = {width = 3, cap = .Round, join = .Round, miter_limit = 4},
)`

@(private)
VECTOR_DOCS_CONFIG := [?]Doc_Prop_Row {
	{"config.viewport", "o.Rect", "Required: finite x/y and positive w/h"},
	{"config.fit", "w.Vector_Fit", ".Contain"},
	{"config", "w.Vector_Config embeds o.Widget_Config", "Shared sizing, chrome, focus and layout"},
	{"config.unmount", "bool", "false"},
	{"config.can_interactive_during_mount", "bool", "false"},
	{"draw", "proc(w.Vector_State, w.Vector_Canvas)", "nil; Draw pass only"},
	{"on_error", "proc(o.Vector_Error, []o.Svg_Diagnostic)", "nil; borrowed diagnostics"},
	{"child", "proc(w.Vector_State)", "nil; runs in both passes"},
	{"on_mount / on_unmount", "proc(w.Vector_State) -> o.Mount", "nil"},
	{"on_scroll", "proc(scroll_x, scroll_y: f32)", "nil"},
	{"on_focus / on_blur", "proc(w.Vector_Event)", "nil"},
	{"on_mouse_* / on_click / on_contextmenu", "proc(w.Vector_Event)", "nil; rectangle event dispatch"},
	{"on_key_pressed / on_key_down / on_key_released", "proc(w.Vector_Event)", "nil"},
}

@(private)
graphics_docs_fit_rows := [?]Doc_Prop_Row {
	{"Contain", "Preserve aspect ratio", "Fit fully inside; default"},
	{"Cover", "Preserve aspect ratio", "Fill the box and crop overflow"},
	{"Fill", "Independent x/y scale", "Stretch to fill the box"},
	{"None", "Intrinsic size", "Center without scaling; clip overflow"},
	{"Scale_Down", "Intrinsic size or Contain", "Use the smaller result"},
}

@(private)
vector_docs_draw :: proc(_: w.Vector_State, canvas: w.Vector_Canvas) {
	stops := []o.Vector_Gradient_Stop {
		{offset = 0, color = {56, 189, 248, 255}},
		{offset = 1, color = {99, 102, 241, 255}},
	}
	paint := o.Linear_Paint({x1 = 0, y1 = 0, x2 = 1, y2 = 1, units = .Object_Bounding_Box, stops = stops})
	err := o.Draw_Vector_Path(g.app.vector_docs_path, paint, canvas.transform)

	if err == .None {
		err = o.Draw_Vector_Path(g.app.vector_docs_path, o.Solid_Paint({56, 189, 248, 255}), canvas.transform,
			op = .Stroke, stroke = {width = 2, cap = .Round, join = .Round, miter_limit = 4})
	}

	g.app.vector_docs_error = err
}

@(private)
vector_docs_on_error :: proc(error: o.Vector_Error, _: []o.Svg_Diagnostic) {
	g.app.vector_docs_error = error
}

@(private)
vector_docs_preview :: proc(_: w.Rectangle_State) {
	w.Vector({
		config = {id = "vectors_docs_curve", viewport = {0, 0, 200, 100},
			width = set.Width(400), height = set.Height(200), fit = .Contain},
		draw = vector_docs_draw,
		on_error = vector_docs_on_error,
	})
}

@(private)
vectors_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("vectors_docs_title", "Vectors")
	doc_lede("vectors_docs_lede", "Draw resolution-independent paths, fills, strokes and gradients inside a composable layout widget. App-owned handles and values flow into w.Vector; drawing and input callbacks report results back to the app.")
	doc_preview("vectors_docs_preview", vector_docs_preview)
	// Keep the tree identical across Layout and Draw when a draw callback reports an error.
	doc_muted("vectors_docs_status", fmt.tprintf("Preview: %v", g.app.vector_docs_error))
	doc_section("vectors_docs_create", "Create a retained path", "Create paths once after binding engine state. Vector_Create_Path validates and copies the command slice, so the source can be stack or frame scratch. Commands support Move, Line, Quadratic, Cubic, Arc and Close; curves store their controls before the endpoint in points. Keep the returned handle in Persistent.app and release it before resetting or freeing app state.", proc(_: w.Rectangle_State) {
		doc_code("vectors_docs_create_code", VECTOR_DOCS_CREATE)
	})
	doc_section("vectors_docs_widget", "Draw in a widget", "Declare a logical viewport and layout dimensions. Vector.draw runs only during Draw, after sizing and positioning have been solved. Pass canvas.transform into the path draw call to map viewport coordinates into the content box; canvas.viewport is the captured source viewport and canvas.rect is the fitted destination. The widget clips drawing to its content box. Use child for nested widgets; children run during both Layout and Draw.", proc(_: w.Rectangle_State) {
		doc_code("vectors_docs_draw_code", VECTOR_DOCS_DRAW)
	})
	doc_section("vectors_docs_paints", "Paints and strokes", "Draw_Vector_Path defaults to a solid fill, the Nonzero fill rule and opacity 1. Use rule = .Even_Odd for holes determined by crossing parity. Fill and stroke are separate calls. Strokes support width, caps, joins, miter limits, dash arrays and offsets, path_length and non_scaling. Solid_Paint, None_Paint, Current_Color_Paint, Linear_Paint and Radial_Paint share the same draw API. Pass current_color for currentColor paints; gradient stops are copied into frame data while recording.", proc(_: w.Rectangle_State) {
		doc_code("vectors_docs_paint_code", VECTOR_DOCS_PAINT)
	})
	doc_section("vectors_docs_fitting", "Sizing and fitting", "The viewport provides intrinsic width, height and aspect ratio. One definite axis can size the auto axis proportionally. Fit modes are centered inside the solved content box; Cover and None can crop. These enum values use PascalCase. Layout dimensions are logical design pixels; Oni applies DPI and artboard zoom.", proc(_: w.Rectangle_State) {
		doc_table("vectors_docs_fit_table", graphics_docs_fit_rows[:])
	})
	doc_section("vectors_docs_builders", "Path builders and composition", "For generated geometry, build an o.Vector_Path with Vector_Move_To, Vector_Line_To, Vector_Quadratic_To, Vector_Cubic_To, Vector_Arc_To and Vector_Close. Shape helpers include Vector_Rectangle, Vector_Circle, Vector_Ellipse and Vector_Polyline. Check each returned Vector_Path_Error, create a retained handle from path.commands[:], then call Vector_Destroy_Path_Data(&path) to free the independent CPU command buffer. Draw_Vector_Scene supports mesh and retained-path nodes nested in groups, clips and alpha or luminance masks. Set scene and node opacity explicitly to 1 when full opacity is intended; ordinary struct zero defaults are transparent.")
	doc_section("vectors_docs_lifetime", "Updates, ownership and performance", "Update geometry with Vector_Update_Path and check its returned error; invalid replacements leave the prior path intact. Vector_Set_Path_Morph changes an affine morph without replacing topology. Paths cache derived geometry; translation and paint changes can reuse it, while topology edits invalidate it. Reuse handles across frames. For many paths, Draw_Vector_Paths batches submissions and Vector_Prefetch_Paths or Vector_Ensure_Path_Meshes prepare shared misses. Destroy each retained path once with Vector_Destroy_Path; the CPU builder and the engine handle are separate owners. Advance animations once in the app tick, then let both UI passes read the same values. With on-demand pacing, call Request_Frame while animation is active.")
	doc_section("vectors_docs_errors", "Errors and limits", "Check every Vector_Create_Path, Vector_Update_Path and Draw_Vector_Path result. on_error reports widget viewport, fitting or submission errors; errors returned inside your draw callback are yours to handle. Vector_Last_Error reports later GPU preparation failures. Invalid or stale handles, nonfinite values, invalid geometry, allocation failures and complexity budgets reject submissions. Diagnostic slices supplied to callbacks are borrowed for that callback only. Keep any error display structurally stable across both passes. Get_Vector_Stats exposes cache, memory and frame-work counters.")
	doc_section("vectors_docs_api", "Widget API", "w.Vector_Props contains config plus procedures. Vector_Config embeds Widget_Config, so the standard set helpers, rectangle chrome, input and lifecycle apply. The standalone oni/vector package provides CPU geometry without requiring engine state. Full renderer details are in oni/docs/VECTOR.md.", proc(_: w.Rectangle_State) {
		doc_table("vectors_docs_config_table", VECTOR_DOCS_CONFIG[:])
	})
}

vectors_route :: proc() {
	doc_page("vectors_docs", vectors_docs_body)
}
