package oni_docs

import "core:fmt"
import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import g "../globlas"

@(private)
SVG_DOCS_LOAD :: `import o "oni"
import w "oni/widgets"
import set "oni/set"

// Initialization: retain the asset in Persistent.app.
asset, result := o.Load_Svg_File("assets/landscape.svg")
defer o.Destroy_Svg_Load_Result(&result)
if !result.ok {
	// Read result.error and result.diagnostics here.
	return
}
app.icon = asset

// Alternatively load UTF-8 source with o.Load_Svg_Memory(source).
// Teardown, before freeing app state:
// o.Destroy_Svg_Asset(app.icon)`

@(private)
SVG_DOCS_WIDGET :: `w.Svg({
	config = {
		id = "landscape",
		asset = app.icon,
		width = set.Width(360),
		height = set.Height(180),
		fit = .Contain,
	},
	on_error = proc(error: o.Vector_Error, diagnostics: []o.Svg_Diagnostic) {
		app.svg_error = error
		// diagnostics is borrowed: copy anything you retain.
	},
})`

@(private)
SVG_DOCS_OVERRIDE :: `body, found := o.Svg_Lookup_Element(app.icon, "body")
if found {
	w.Svg({
		config = {
			id = "landscape-tinted",
			asset = app.icon,
			width = set.Width(240),
			height = set.Height(120),
			overrides = []o.Svg_Override{{
				target = body,
				property = .Fill,
				paint = o.Solid_Paint({240, 160, 40, 255}),
			}},
		},
	})
}`

@(private)
SVG_DOCS_RELOAD :: `result := o.Reload_Svg_File(app.icon, "assets/landscape.svg")
defer o.Destroy_Svg_Load_Result(&result)
if result.ok {
	// Reacquire element and occurrence handles for the new revision.
	app.body, app.has_body = o.Svg_Lookup_Element(app.icon, "body")
}
// A failed reload preserves the previous asset revision.
// Request a frame when the change happens outside the normal UI tick.
o.Request_Frame()`

@(private)
SVG_DOCS_CONFIG := [?]Doc_Prop_Row {
	{"config.asset", "o.Svg_Asset", "nil; app-owned asset required"},
	{"config.overrides", "[]o.Svg_Override", "nil; per-instance edits"},
	{"config.fit", "w.Vector_Fit", ".Contain"},
	{"config.aspect_ratio", "o.Cfg(o.Style_F32)", "unset; preferred widget width / height"},
	{"config", "w.Svg_Config embeds o.Widget_Config", "Shared sizing, chrome, focus and layout"},
	{"config.unmount", "bool", "false"},
	{"config.can_interactive_during_mount", "bool", "false"},
	{"child", "proc(w.Svg_State)", "nil; composable children"},
	{"on_error", "proc(o.Vector_Error, []o.Svg_Diagnostic)", "nil; borrowed diagnostics"},
	{"on_mount / on_unmount", "proc(w.Svg_State) -> o.Mount", "nil"},
	{"on_scroll", "proc(scroll_x, scroll_y: f32)", "nil"},
	{"on_focus / on_blur", "proc(w.Svg_Event)", "nil"},
	{"on_mouse_* / on_click / on_contextmenu", "proc(w.Svg_Event)", "nil; rectangle event dispatch"},
	{"on_key_pressed / on_key_down / on_key_released", "proc(w.Svg_Event)", "nil"},
}

@(private)
SVG_DOCS_OVERRIDE_ROWS := [?]Doc_Prop_Row {
	{"Transform", "transform: o.Vector_Transform", "Replace local affine matrix [a,b,c,d,e,f]"},
	{"Fill / Stroke", "paint: o.Vector_Paint", "Replace selected paint"},
	{"Color", "color: o.RGBA", "Set inherited color for currentColor"},
	{"Opacity / Fill_Opacity / Stroke_Opacity", "opacity: f64", "Finite value in [0,1]"},
	{"Stroke_Settings", "stroke: o.Vector_Stroke", "Shapes only; complete stroke settings"},
	{"Path", "commands: []o.Vector_Path_Command", "Shapes only; replace geometry"},
}

@(private)
svg_docs_on_error :: proc(error: o.Vector_Error, _: []o.Svg_Diagnostic) {
	g.app.svg_docs_error = error
}

@(private)
svg_docs_preview :: proc(_: w.Rectangle_State) {
	w.Svg({
		config = {id = "svg_docs_landscape", asset = g.app.svg_docs_asset,
			width = set.Width(360), height = set.Height(180)},
		on_error = svg_docs_on_error,
	})
}

@(private)
svg_docs_aspect_ratio_preview :: proc(_: w.Rectangle_State) {
	w.Svg({
		config = {
			id = "svg_docs_aspect_ratio_artwork",
			asset = g.app.svg_docs_asset,
			width = set.Width(240),
			aspect_ratio = set.Aspect_Ratio(1),
			background = set.Colors(o.Color.MUTED),
			fit = .Contain,
		},
		on_error = svg_docs_on_error,
	})
}

@(private)
svg_docs_override_preview :: proc(_: w.Rectangle_State) {
	body, found := o.Svg_Lookup_Element(g.app.svg_docs_asset, "body")
	overrides: []o.Svg_Override

	if found {
		overrides = []o.Svg_Override{{target = body, property = .Fill, paint = o.Solid_Paint({240, 160, 40, 255})}}
	}

	w.Svg({
		config = {id = "svg_docs_tinted", asset = g.app.svg_docs_asset, overrides = overrides,
			width = set.Width(240), height = set.Height(120)},
		on_error = svg_docs_on_error,
	})
}

@(private)
svg_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("svg_docs_title", "SVG")
	doc_lede("svg_docs_lede", "Import SVG artwork and display it as native vector geometry with w.Svg. Reuse one immutable asset across independent instances, with app-owned overrides for colors, transforms, strokes and paths.")
	doc_preview("svg_docs_preview", svg_docs_preview)
	doc_muted("svg_docs_status", fmt.tprintf("Load: %v; draw: %v", g.app.svg_docs_result.error, g.app.svg_docs_error))
	doc_section("svg_docs_loading", "Load an asset", "Load_Svg_File and Load_Svg_Memory synchronously validate and compile the whole document. A successful result owns an immutable asset; failure returns no asset. Check result.ok and inspect result.error even when no diagnostic strings could be allocated. Diagnostics contain category, line, column, element, property and message when available. Destroy the load result separately after reading it. Source bytes can be released immediately after loading; the asset owns its decoded storage. Load once, retain in Persistent.app and call Destroy_Svg_Asset during reset or shutdown.", proc(_: w.Rectangle_State) {
		doc_code("svg_docs_load_code", SVG_DOCS_LOAD)
	})
	doc_section("svg_docs_display", "Display in layout", "Pass the asset through config each frame. w.Svg captures a self-contained scene during Layout, measures intrinsic dimensions and paints during Draw. Sizing and positioning use standard set helpers. Put nested UI in child; input and lifecycle callbacks follow Rectangle behavior. Svg_Intrinsic_Size returns the source dimensions, including viewBox-derived sizing. The preview below uses the exact SVG source shown here.", proc(_: w.Rectangle_State) {
		doc_code("svg_docs_source", SVG_DOCS_SOURCE)
		doc_code("svg_docs_widget_code", SVG_DOCS_WIDGET)
	})
	doc_section("svg_docs_fitting", "Sizing and fitting", "The SVG viewport supplies intrinsic size and aspect ratio; one definite dimension can determine an auto dimension. SVG preserveAspectRatio is applied inside the source document, then config.fit places that result inside the widget. All fit modes are centered and clipped to the content box. Zero-sized SVG viewports draw nothing. Use logical design pixels for layout; Oni handles DPI.", proc(_: w.Rectangle_State) {
		doc_table("svg_docs_fit_table", graphics_docs_fit_rows[:])
	})
	doc_section("svg_docs_aspect_ratio", "Aspect ratio", "config.aspect_ratio overrides the widget box's intrinsic width-to-height ratio. Set width and leave height auto: a ratio of 1 gives this 240-wide SVG a 240 x 240 square box. The source SVG remains 2:1; fit = .Contain centers it with space above and below. When both dimensions are fixed, they take precedence over the ratio.", proc(_: w.Rectangle_State) {
		doc_preview("svg_docs_aspect_ratio_preview", svg_docs_aspect_ratio_preview)
		doc_code("svg_docs_aspect_ratio_code", `w.Svg({
	config = {
		id = "square-landscape",
		asset = app.icon,
		width = set.Width(240),
		aspect_ratio = set.Aspect_Ratio(1),
		background = set.Colors(o.Color.MUTED),
		fit = .Contain,
	},
})`)
	})
	doc_section("svg_docs_overrides", "Independent instance overrides", "Find an element by its SVG id and supply overrides on config. The original asset and other widgets stay unchanged. A definition target affects all uses of that element in this instance. For one specific use expansion, obtain an occurrence with Svg_Lookup_Occurrence(asset, use_sites, terminal), passing the outer-to-inner use-site handles, and set occurrence instead of target. Occurrence edits win over definition edits for the same property. Duplicate target/property pairs reject the submission. Overrides resolve after the CSS cascade and before inheritance, geometry, clipping and masks.", proc(_: w.Rectangle_State) {
		doc_preview("svg_docs_override_preview", svg_docs_override_preview)
		doc_code("svg_docs_override_code", SVG_DOCS_OVERRIDE)
		doc_table("svg_docs_overrides_table", SVG_DOCS_OVERRIDE_ROWS[:])
	})
	doc_section("svg_docs_profile", "Supported SVG profile", "Supported content includes svg, g, defs, symbol/use with local references, paths and basic shapes, linear and radial gradients, transforms, viewports, fills and strokes, geometric clipping, alpha/luminance masks and isolated group opacity. CSS supports presentation attributes, inline styles and embedded stylesheets with element, class and ID selectors, descendant and child combinators, specificity and inheritance. Common absolute lengths and percentages are accepted. The normative element, attribute, property and unit tables are in oni/docs/SVG-SUPPORTED-PROFILE.md.")
	doc_section("svg_docs_restrictions", "Import restrictions and limits", "Text, images, foreignObject, patterns, markers, filters, scripts, embedded animation and external resources are unsupported and fail loading. Convert text to paths and remove unsupported editor attributes or keep nonvisual editor data inside metadata. Unknown visual elements, attributes and CSS values fail even inside unused definitions or hidden content. DTDs, external entities, external stylesheets and external URLs are rejected. Import is bounded: defaults include 8 MiB of source, XML depth 64, reference depth 32, 100,000 elements and 64 MiB of decoded arena blocks. Svg_Load_Options provides configurable limits; renderer frame and geometry budgets still apply.")
	doc_section("svg_docs_reload", "Reload and ownership", "Reload_Svg_File and Reload_Svg_Memory replace an asset transactionally. Success changes its revision, invalidating prior element and occurrence handles; look them up again before preparing overrides. Failure retains the previous artwork. Each load or reload result remains independently owned. Layout snapshots keep their captured revision alive through Draw, including when an earlier event changes or releases the source asset.", proc(_: w.Rectangle_State) {
		doc_code("svg_docs_reload_code", SVG_DOCS_RELOAD)
	})
	doc_section("svg_docs_direct", "Direct drawing and prepared instances", "For drawing outside w.Svg, call Draw_Svg_Asset during Draw with an affine transform, opacity and optional overrides. Check its Vector_Error. Prepare_Svg_Instance returns an immutable snapshot and an independently owned diagnostic result; release both with Destroy_Svg_Instance and Destroy_Svg_Load_Result. Draw_Svg_Instance can record that snapshot repeatedly. Preparation copies active override payloads and pins unchanged source data. Recorded geometry survives subsequent instance and asset release. Reuse loaded assets and avoid loading or parsing in per-frame callbacks. Advance animations once per tick and request frames while active under on-demand pacing.")
	doc_section("svg_docs_errors", "Error handling", "Load failures are returned synchronously in Svg_Load_Result. Widget on_error reports invalid assets, fitting, instance validation and recording failures; its diagnostic slice is valid only during the callback. Copy any message needed later. Invalid targets, stale handles, duplicate overrides, nonfinite values, allocation failures and exhausted limits omit the affected submission while preserving children and later widgets. Vector_Last_Error exposes later GPU preparation failures. Keep the same widget tree in Layout and Draw when presenting errors.")
	doc_section("svg_docs_api", "Widget API", "Svg_Config carries asset, overrides, fit and shared Widget_Config data. Svg_Props carries config and procedures only; there is no draw callback because the asset supplies the artwork. Full lifecycle and instance details are in oni/docs/VECTOR.md.", proc(_: w.Rectangle_State) {
		doc_table("svg_docs_config_table", SVG_DOCS_CONFIG[:])
	})
}

svg_route :: proc() {
	doc_page("svg_docs", svg_docs_body)
}
