package components

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import g "../globlas"
import ui "../ui"

@(private)
theme_switch_apply :: proc(preset: o.Palette_Preset) {
	if g.app == nil do return

	g.app.theme_preset = preset
	o.Theme_Apply_Preset(&g.app.theme, preset)
	o.Request_Frame()
}

@(private)
theme_switch_on_light :: proc(_: ui.Button_Event) {
	theme_switch_apply(.Light)
}

@(private)
theme_switch_on_dark :: proc(_: ui.Button_Event) {
	theme_switch_apply(.Dark)
}

/*
Runtime light / dark preset toggle for the docs shell nav bar.
*/
Theme_Switch :: proc() {
	w.Rectangle({
		config = {
			id = "theme_switch",
			direction = set.Direction(.HORIZONTAL),
			gap_x = set.Gap_X(6),
			justify = set.Justify(o.Justify_Pos{x = .END, y = .CENTER}),
			flex = set.Flex(1),
		},
		child = proc(_: w.Rectangle_State) {
			active := g.app.theme_preset == .Light
			ui.Button({
				id = "theme_light",
				variant = active ? .ACTIVE : .GHOST,
				size = .SMALL,
				on_click = theme_switch_on_light,
				child = proc(_: ui.Button_state) {
					w.Text({config = {id = "theme_light_label", text = "Light", wrap = set.Wrap(.NONE)}})
				},
			})
			ui.Button({
				id = "theme_dark",
				variant = !active ? .ACTIVE : .GHOST,
				size = .SMALL,
				on_click = theme_switch_on_dark,
				child = proc(_: ui.Button_state) {
					w.Text({config = {id = "theme_dark_label", text = "Dark", wrap = set.Wrap(.NONE)}})
				},
			})
		},
	})
}