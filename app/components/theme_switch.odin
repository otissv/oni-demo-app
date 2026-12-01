package components

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import g "../globlas"
import "core:strings"

@(private)
THEME_SUN_SVG :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M12 3v2.25m6.364.386-1.591 1.591M21 12h-2.25m-.386 6.364-1.591-1.591M12 18.75V21m-4.773-4.227-1.591 1.591M5.25 12H3m4.227-4.773L5.636 5.636M15.75 12a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0Z"/>
</svg>`

@(private)
THEME_MOON_SVG :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M21.752 15.002A9.72 9.72 0 0 1 18 15.75c-5.385 0-9.75-4.365-9.75-9.75 0-1.33.266-2.597.748-3.752A9.753 9.753 0 0 0 3 11.25C3 16.635 7.365 21 12.75 21a9.753 9.753 0 0 0 9.002-5.998Z"/>
</svg>`

@(private)
theme_switch_open: bool

@(private)
theme_switch_row_scratch: struct {
	row_id, icon_id, label_id, label: string,
	asset:                          o.Svg_Asset,
	color_target:                    o.Svg_Element_Handle,
}

@(private)
theme_switch_sun: o.Svg_Asset

@(private)
theme_switch_moon: o.Svg_Asset

@(private)
theme_switch_sun_handle: o.Svg_Load_Handle

@(private)
theme_switch_moon_handle: o.Svg_Load_Handle

@(private)
theme_switch_sun_admit: bool

@(private)
theme_switch_moon_admit: bool

@(private)
theme_switch_sun_color_target: o.Svg_Element_Handle

@(private)
theme_switch_moon_color_target: o.Svg_Element_Handle

/*
Frees theme icon assets and the heap-owned select value string.
*/
Theme_Switch_Shutdown :: proc() {
	if theme_switch_sun_admit {
		o.Unload_Svg_Load(theme_switch_sun_handle)
		theme_switch_sun_handle = {}
		theme_switch_sun_admit = false
	} else if theme_switch_sun != nil {
		o.Destroy_Svg_Asset(theme_switch_sun)
	}

	if theme_switch_moon_admit {
		o.Unload_Svg_Load(theme_switch_moon_handle)
		theme_switch_moon_handle = {}
		theme_switch_moon_admit = false
	} else if theme_switch_moon != nil {
		o.Destroy_Svg_Asset(theme_switch_moon)
	}

	theme_switch_sun = nil
	theme_switch_moon = nil
	theme_switch_sun_color_target = {}
	theme_switch_moon_color_target = {}

	if g.app == nil do return

	if g.app.theme_mode_owned && g.app.theme_mode != "" {
		delete(g.app.theme_mode)
		g.app.theme_mode = ""
		g.app.theme_mode_owned = false
	}
}

@(private)
theme_switch_color_target :: proc(asset: o.Svg_Asset, stored: ^o.Svg_Element_Handle) {
	if stored^ != {} || asset == nil do return

	handle, ok := o.Svg_Lookup_Element(asset, "theme_icon")

	if ok {
		stored^ = handle
	}
}

@(private)
theme_switch_poll_handle :: proc(
	handle: o.Svg_Load_Handle,
	asset: ^o.Svg_Asset,
	color_target: ^o.Svg_Element_Handle,
) {
	if asset^ != nil do return

	switch o.Svg_Load_Status(handle) {
	case .Pending:
		o.Request_Frame()
	case .Ready:
		asset^ = o.Svg_Load_Asset(handle)

		if asset^ != nil {
			theme_switch_color_target(asset^, color_target)
			o.Request_Frame()
		}
	case .Failed:
	}
}

/*
Polls async SVG icon loads after Admit_Svg_File (production GPU path).
*/
Theme_Switch_Icons_Poll :: proc() {
	if theme_switch_sun_admit {
		theme_switch_poll_handle(theme_switch_sun_handle, &theme_switch_sun, &theme_switch_sun_color_target)
	}

	if theme_switch_moon_admit {
		theme_switch_poll_handle(theme_switch_moon_handle, &theme_switch_moon, &theme_switch_moon_color_target)
	}
}

@(private)
theme_switch_ensure_icons :: proc() {
	if theme_switch_sun != nil && theme_switch_moon != nil do return

	if o.Async_Asset_Load_Ready() {
		if !theme_switch_sun_admit {
			handle, ok := o.Admit_Svg_Memory(THEME_SUN_SVG)

			if ok {
				theme_switch_sun_handle = handle
				theme_switch_sun_admit = true
				o.Request_Frame()
			}
		}

		if !theme_switch_moon_admit {
			handle, ok := o.Admit_Svg_Memory(THEME_MOON_SVG)

			if ok {
				theme_switch_moon_handle = handle
				theme_switch_moon_admit = true
				o.Request_Frame()
			}
		}

		Theme_Switch_Icons_Poll()

		return
	}

	if theme_switch_sun == nil {
		sun, sun_result := o.Load_Svg_Memory(THEME_SUN_SVG)
		defer o.Destroy_Svg_Load_Result(&sun_result)

		if sun_result.ok {
			theme_switch_sun = sun
			theme_switch_color_target(theme_switch_sun, &theme_switch_sun_color_target)
		}
	}

	if theme_switch_moon == nil {
		moon, moon_result := o.Load_Svg_Memory(THEME_MOON_SVG)
		defer o.Destroy_Svg_Load_Result(&moon_result)

		if moon_result.ok {
			theme_switch_moon = moon
			theme_switch_color_target(theme_switch_moon, &theme_switch_moon_color_target)
		}
	}
}

@(private)
theme_switch_system_preset :: proc() -> o.Palette_Preset {
	// Resolved palette when mode is "system" until platform appearance is wired.
	return .Dark
}

@(private)
theme_switch_mode_value :: proc() -> string {
	if g.app == nil do return "dark"

	if g.app.theme_mode != "" do return g.app.theme_mode

	if g.app.theme_preset == .Light do return "light"

	return "dark"
}

@(private)
theme_switch_preset_for_mode :: proc(mode: string) -> o.Palette_Preset {
	switch mode {
	case "light":
		return .Light
	case "dark":
		return .Dark
	case "system":
		return theme_switch_system_preset()
	}

	return .Dark
}

@(private)
theme_switch_apply_mode :: proc(mode: string) {
	if g.app == nil do return

	preset := theme_switch_preset_for_mode(mode)

	g.app.theme_preset = preset
	o.Theme_Apply_Preset(&g.app.theme, preset)
	o.Request_Frame()
}

@(private)
theme_switch_store_mode :: proc(value: string) {
	if g.app == nil do return

	if g.app.theme_mode_owned && g.app.theme_mode != "" {
		delete(g.app.theme_mode)
	}

	if value == "" {
		g.app.theme_mode = ""
		g.app.theme_mode_owned = false

		return
	}

	g.app.theme_mode = strings.clone(value)
	g.app.theme_mode_owned = true
}

@(private)
theme_switch_on_value :: proc(value: string) {
	theme_switch_store_mode(value)
	theme_switch_apply_mode(value)
}

@(private)
theme_switch_on_open :: proc(open: bool) {
	theme_switch_open = open
}

@(private)
theme_switch_label_for_mode :: proc(mode: string) -> string {
	switch mode {
	case "light":
		return "Light"
	case "dark":
		return "Dark"
	case "system":
		return "System"
	}

	return "Theme"
}

@(private)
theme_switch_icon_for_mode :: proc(mode: string) -> (o.Svg_Asset, o.Svg_Element_Handle) {
	switch mode {
	case "light":
		return theme_switch_sun, theme_switch_sun_color_target
	case "dark":
		return theme_switch_moon, theme_switch_moon_color_target
	}

	return nil, {}
}

@(private)
theme_switch_icon_row_child :: proc(_: w.Rectangle_State) {
	scratch := theme_switch_row_scratch

	if scratch.asset != nil {
		overrides: []o.Svg_Override

		if scratch.color_target.index != 0 {
			fg := o.theme_color(o.Color.FOREGROUND)

			overrides = []o.Svg_Override{{
				target = scratch.color_target,
				property = .Color,
				color = fg,
			}}
		}

		w.Svg({
			config = {
				id = scratch.icon_id,
				asset = scratch.asset,
				width = set.Width(18),
				height = set.Height(18),
				fit = .Contain,
				overrides = overrides,
			},
		})
	}

	w.Text({
		config = {
			id = scratch.label_id,
			text = scratch.label,
			wrap = set.Wrap(.NONE),
		},
	})
}

@(private)
theme_switch_icon_label_row :: proc(
	row_id, icon_id, label_id, label: string,
	asset: o.Svg_Asset,
	color_target: o.Svg_Element_Handle,
) {
	theme_switch_row_scratch = {
		row_id       = row_id,
		icon_id      = icon_id,
		label_id     = label_id,
		label        = label,
		asset        = asset,
		color_target = color_target,
	}

	w.Rectangle({
		config = {
			id = row_id,
			direction = set.Direction(.HORIZONTAL),
			gap_x = set.Gap_X(8),
			justify = set.Justify(o.Justify_Pos{x = .START, y = .CENTER}),
		},
		child = theme_switch_icon_row_child,
	})
}

@(private)
theme_switch_value_child :: proc(_: w.Select_Value_State) {
	mode := theme_switch_mode_value()
	label := theme_switch_label_for_mode(mode)
	asset, color_target := theme_switch_icon_for_mode(mode)

	theme_switch_icon_label_row(
		"theme_switch_value_row",
		"theme_switch_value_icon",
		"theme_switch_value_label",
		label,
		asset,
		color_target,
	)
}

@(private)
theme_switch_trigger_child :: proc(_: w.Select_Trigger_State) {
	w.Select_Value({
		config = {id = "theme_switch_value", placeholder = "Theme"},
		child = theme_switch_value_child,
	})
}

@(private)
theme_switch_select_child :: proc(_: w.Select_State) {
	w.Select_Trigger({
		config = {
			id = "theme_switch_trigger",
			width = set.Width(f32(140)),
		},
		child = theme_switch_trigger_child,
	})
}

@(private)
theme_switch_option_light :: proc(_: w.Option_State) {
	theme_switch_icon_label_row(
		"theme_switch_opt_light_row",
		"theme_switch_opt_light_icon",
		"theme_switch_opt_light_label",
		"Light",
		theme_switch_sun,
		theme_switch_sun_color_target,
	)
}

@(private)
theme_switch_option_dark :: proc(_: w.Option_State) {
	theme_switch_icon_label_row(
		"theme_switch_opt_dark_row",
		"theme_switch_opt_dark_icon",
		"theme_switch_opt_dark_label",
		"Dark",
		theme_switch_moon,
		theme_switch_moon_color_target,
	)
}

@(private)
theme_switch_option_system :: proc(_: w.Option_State) {
	w.Text({
		config = {
			id = "theme_switch_opt_system_label",
			text = "System",
			wrap = set.Wrap(.NONE),
		},
	})
}

@(private)
theme_switch_options :: proc(_: w.Option_Group_State) {
	w.Option({
		config = {id = "theme_switch_opt_light", value = "light", text = "Light"},
		child = theme_switch_option_light,
	})
	w.Option({
		config = {id = "theme_switch_opt_dark", value = "dark", text = "Dark"},
		child = theme_switch_option_dark,
	})
	w.Option({
		config = {id = "theme_switch_opt_system", value = "system", text = "System"},
		child = theme_switch_option_system,
	})
}

@(private)
theme_switch_content :: proc(_: w.Select_State) {
	w.Option_Group({
		config = {id = "theme_switch_options"},
		child = theme_switch_options,
	})
}

/*
Runtime theme preference (light / dark / system) for the docs shell nav bar.
*/
Theme_Switch :: proc() {
	theme_switch_ensure_icons()

	w.Select({
		config = {
			id = "theme_switch",
			value = theme_switch_mode_value(),
			open = theme_switch_open,
			width = set.Width(f32(140)),
		},
		on_value_change = theme_switch_on_value,
		on_open_change = theme_switch_on_open,
		child = theme_switch_select_child,
		content = theme_switch_content,
	})
}