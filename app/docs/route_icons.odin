package oni_docs

import "core:fmt"
import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"

@(private)
ICONS_DOCS_USAGE :: `import o "oni"
import w "oni/widgets"
import set "oni/set"

source := ` + "`" + `<svg id="theme_icon" ... stroke="currentColor">...</svg>` + "`" + `
asset, result := o.Load_Svg_Memory(source)
defer o.Destroy_Svg_Load_Result(&result)

root, ok := o.Svg_Lookup_Element(asset, "theme_icon")
fg := o.theme_color(o.Color.FOREGROUND)
overrides := []o.Svg_Override{{
	target = root,
	property = .Color,
	color = fg,
}}

w.Svg({
	config = {
		id = "nav_icon",
		asset = asset,
		width = set.Width(24),
		height = set.Height(24),
		fit = .Contain,
		overrides = overrides,
	},
})`

@(private)
icons_docs_gallery_scratch: struct {
	size_px: f32,
	index:   int,
}

@(private)
icons_docs_tile_label_child :: proc(_: w.Rectangle_State) {
	scratch := icons_docs_gallery_scratch
	slots := Icons_Docs_Slots()

	if scratch.index < 0 || scratch.index >= len(slots) do return

	size_key := int(scratch.size_px)

	w.Text({
		config = {
			id = fmt.tprintf("icons_docs_tile_label_%d_%d", size_key, scratch.index),
			text = slots[scratch.index].label,
			wrap = set.Wrap(.NONE),
			font_size = set.F32(13),
			color = set.Colors(o.Color.MUTED_FOREGROUND),
		},
	})
}

@(private)
icons_docs_tile_glyph_child :: proc(_: w.Rectangle_State) {
	scratch := icons_docs_gallery_scratch
	slots := Icons_Docs_Slots()

	if scratch.index < 0 || scratch.index >= len(slots) do return

	slot := slots[scratch.index]
	size_key := int(scratch.size_px)

	if slot.asset == nil {
		w.Text({
			config = {
				id = fmt.tprintf("icons_docs_placeholder_%d_%d", size_key, scratch.index),
				text = "…",
				wrap = set.Wrap(.NONE),
				color = set.Colors(o.Color.MUTED_FOREGROUND),
			},
		})

		return
	}

	w.Svg({
		config = {
			id = fmt.tprintf("icons_docs_glyph_%d_%d", size_key, scratch.index),
			asset = slot.asset,
			width = set.Width(scratch.size_px),
			height = set.Height(scratch.size_px),
			fit = .Contain,
			overrides = Icons_Docs_Foreground_Overrides(slot.color_target, scratch.index),
		},
	})
}

@(private)
icons_docs_tile :: proc() {
	scratch := icons_docs_gallery_scratch

	size_key := int(scratch.size_px)

	w.Rectangle({
		config = {
			id = fmt.tprintf("icons_docs_tile_%d_%d", size_key, scratch.index),
			direction = set.Direction(.VERTICAL),
			gap_y = set.Gap_Y(8),
			padding = set.Padding(o.Pd_pos{x = 12, y = 12}),
			radius = set.Radius(8),
			border = set.Border(1),
			border_color = set.Border_color(o.Color.BORDER),
			background = set.Background(o.Color.MUTED),
			justify = set.Justify(o.Justify_Pos{x = .CENTER, y = .CENTER}),
			width = set.Width(112),
			height = set.Height(112),
			overflow_x = set.Overflow_X(.HIDDEN),
			overflow_y = set.Overflow_Y(.HIDDEN),
		},
		child = icons_docs_tile_content,
	})
}

@(private)
icons_docs_tile_content :: proc(state: w.Rectangle_State) {
	icons_docs_tile_glyph_child(state)
	icons_docs_tile_label_child(state)
}

@(private)
icons_docs_gallery_row_child :: proc(_: w.Rectangle_State) {
	slots := Icons_Docs_Slots()

	for i in 0 ..< len(slots) {
		icons_docs_gallery_scratch.index = i
		icons_docs_tile()
	}
}

@(private)
icons_docs_gallery :: proc(size_px: f32) {
	icons_docs_gallery_scratch.size_px = size_px

	w.Rectangle({
		config = {
			id = fmt.tprintf("icons_docs_row_%d", int(size_px)),
			width = set.Width(o.Dim_struct{percent = 100}),
			direction = set.Direction(.HORIZONTAL_WRAP),
			gap_x = set.Gap_X(12),
			gap_y = set.Gap_Y(12),
			overflow_x = set.Overflow_X(.HIDDEN),
			overflow_y = set.Overflow_Y(.HIDDEN),
		},
		child = icons_docs_gallery_row_child,
	})
}

@(private)
icons_docs_gallery_preview_inner :: proc(_: w.Rectangle_State) {
	icons_docs_gallery(48)
}

@(private)
icons_docs_gallery_preview :: proc(_: w.Rectangle_State) {
	w.Rectangle({
		config = {
			id = "icons_docs_hero_gallery_wrap",
			width = set.Width(o.Dim_struct{percent = 100}),
			overflow_x = set.Overflow_X(.HIDDEN),
			overflow_y = set.Overflow_Y(.HIDDEN),
		},
		child = icons_docs_gallery_preview_inner,
	})
}

@(private)
icons_docs_sizes_col_child :: proc(_: w.Rectangle_State) {
	w.Text({
		config = {
			id = "icons_docs_sizes_24",
			text = "24 px",
			font_size = set.F32(13),
			color = set.Colors(o.Color.MUTED_FOREGROUND),
		},
	})
	icons_docs_gallery(24)
	w.Text({
		config = {
			id = "icons_docs_sizes_40",
			text = "40 px",
			font_size = set.F32(13),
			color = set.Colors(o.Color.MUTED_FOREGROUND),
		},
	})
	icons_docs_gallery(40)
}

@(private)
icons_docs_sizes_preview :: proc(_: w.Rectangle_State) {
	w.Rectangle({
		config = {
			id = "icons_docs_sizes_col",
			width = set.Width(o.Dim_struct{percent = 100}),
			direction = set.Direction(.VERTICAL),
			gap_y = set.Gap_Y(16),
			overflow_x = set.Overflow_X(.HIDDEN),
			overflow_y = set.Overflow_Y(.HIDDEN),
		},
		child = icons_docs_sizes_col_child,
	})
}

@(private)
icons_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("icons_docs_title", "Icons")
	doc_lede(
		"icons_docs_lede",
		"Heroicons outline SVGs used in the shell and UI demos. Outline icons stroke with currentColor; set an inherited Color override from the active theme foreground so they stay visible on light and dark palettes.",
	)
	doc_preview("icons_docs_gallery_preview", icons_docs_gallery_preview)
	doc_muted(
		"icons_docs_status",
		fmt.tprintf(
			"Loaded %d / %d icons",
			Icons_Docs_Ready_Count(),
			Icons_Docs_Slot_Count(),
		),
	)
	doc_section(
		"icons_docs_loading",
		"Load and tint",
		"Admit or load SVG source once, retain the asset in app state, and poll Svg_Load_Status in app_tick when using the async loader. Give the root svg element a stable id (theme_icon here) so you can drive currentColor through a Color override each frame.",
		proc(_: w.Rectangle_State) {
			doc_code("icons_docs_usage_code", ICONS_DOCS_USAGE)
		},
	)
	doc_section(
		"icons_docs_gallery",
		"Gallery",
		"Bundled MIT Heroicons (Sun and Moon power the nav theme select; Home, User, and Heart are additional outline samples). Files also live under assets/icons/heroicons/24/outline/ for disk loads.",
		proc(_: w.Rectangle_State) {
			doc_preview("icons_docs_sizes_preview", icons_docs_sizes_preview)
		},
	)
	doc_section(
		"icons_docs_nav",
		"Theme switch",
		"The docs nav bar uses the same pattern: w.Svg beside Select options with foreground overrides. Switch Light or Dark to confirm icons track the palette.",
		nil,
	)
}

icons_route :: proc() {
	icons_resources_init()
	doc_page("icons_docs", icons_docs_body)
}