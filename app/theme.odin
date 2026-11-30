package app

import o "../oni"

/*
Builds the app theme with fonts from settings.kdl and the active palette preset.
*/
build_theme :: proc(preset: o.Palette_Preset = .Dark) -> o.Theme {
	s := o.Settings_Get()
	body_size := o.SETTINGS_DEFAULT_FONT_BODY_SIZE
	heading_size := o.SETTINGS_DEFAULT_FONT_HEADING_SIZE
	if s != nil {
		body_size = s.font_body_size
		heading_size = s.font_heading_size
	}

	family, family_ok := o.Settings_Register_Fonts()
	if !family_ok {
		name := o.SETTINGS_DEFAULT_FONT_FAMILY
		if s != nil do name = s.font_family
		o.Log_Errorf("build_theme: failed to register %s font family", name)
	}

	body := o.Font_With_Size(family, body_size)
	heading := o.Font_With_Size(family, heading_size)

	result := o.Theme {
		font_body = body,
		font_heading = heading,
		justify = o.Justify_Pos{x = .START, y = .START},
		direction = .HORIZONTAL,
		margin = 0,
		padding = 0,
		radius = 0,
		border = 0,
		width = 0,
		height = 0,
	}
	o.Theme_Apply_Preset(&result, preset)

	return result
}

/*
Applies a palette preset and keeps fonts from the current theme.
*/
apply_theme_preset :: proc(theme: ^o.Theme, preset: o.Palette_Preset) {
	if theme == nil do return

	o.Theme_Apply_Preset(theme, preset)
}