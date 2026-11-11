package oni_docs

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"

@(private)
tooltip_demo_open := false

@(private)
TOOLTIP_DOCS_USAGE_IMPORT :: `import w "oni/widgets"
import set "oni/set"`

@(private)
TOOLTIP_DOCS_USAGE_CALL :: `w.Tooltip({
	config = {id = "help", open = open, show_delay = 0.5},
	on_open_change = proc(next: bool) { open = next },
	child = proc(_: w.Tooltip_State) {
		w.Tooltip_Trigger({
			config = {id = "help_trigger"},
			child = proc(_: w.Tooltip_Trigger_State) {
				w.Text({config = {id = "help_trigger_label", text = "Hover me"}})
			},
		})
		w.Tooltip_Content({
			config = {width = set.Width(f32(200)), padding = set.Padding(f32(8))},
			child = proc(_: w.Tooltip_Content_Props_State) {
				w.Text({config = {id = "help_body", text = "Tooltip content"}})
			},
		})
	},
})`

@(private)
TOOLTIP_DOCS_PROPS := [?]Doc_Prop_Row {
	{"config", "Tooltip_Config (Widget_Config + open + show_delay)", "{}"},
	{"config.open", "bool", "false"},
	{"config.show_delay", "f32", "0.7 (seconds)"},
	{"config.disabled", "Cfg(Style_Bool)", "unset"},
	{"on_open_change", "proc(open: bool)", "nil"},
	{"child", "proc(Tooltip_State)", "nil"},
}

@(private)
TOOLTIP_TRIGGER_DOCS_PROPS := [?]Doc_Prop_Row {
	{"config", "Tooltip_Trigger_Config (= Widget_Config)", "{}"},
	{"child", "proc(Tooltip_Trigger_State)", "nil"},
}

@(private)
TOOLTIP_CONTENT_DOCS_PROPS := [?]Doc_Prop_Row {
	{"config", "Tooltip_Content_Props_Config (Widget_Config + placement)", "{}"},
	{"config.anchor_align", "Tooltip_Align", ".START"},
	{"config.match_trigger_width", "bool", "false"},
	{"config.anchor_gap", "f32", "4"},
	{"config.viewport_margin", "f32", "8"},
	{"child", "proc(Tooltip_Content_Props_State)", "nil"},
}

@(private)
tooltip_docs_child :: proc(_: w.Tooltip_State) {
	w.Tooltip_Trigger({
		config = {
			id = "tooltip-demo-trigger",
			border = set.Border(f32(1)),
			width = set.Width(.FIT),
			padding = set.Padding(o.Pd_struct{x = 8, y = 6}),
		},
		child = proc(_: w.Tooltip_Trigger_State) {
			w.Text({config = {id = "tooltip-demo-trigger-label", text = "Hover for tooltip"}})
		},
	})
	w.Tooltip_Content({
		config = {
			width = set.Width(f32(220)),
			padding = set.Padding(f32(10)),
			gap_y = set.Gap_Y(u16(4)),
			direction = set.Direction(.VERTICAL),
			border = set.Border(f32(1)),
			background = set.Background(o.Color.BACKGROUND),
		},
		child = proc(_: w.Tooltip_Content_Props_State) {
			w.Text({config = {id = "tooltip-demo-title", text = "Tooltip"}})
			w.Text(
				{
					config = {
						id = "tooltip-demo-body",
						text = "Shown after show_delay; only one tooltip active at a time.",
						color = set.Colors(o.Color.MUTED_FOREGROUND),
					},
				},
			)
		},
	})
}

@(private)
tooltip_docs_preview :: proc(_: w.Rectangle_State) {
	w.Tooltip({
		config = {id = "tooltip-demo", open = tooltip_demo_open, show_delay = 0.4},
		on_open_change = proc(open: bool) {
			tooltip_demo_open = open
		},
		child = tooltip_docs_child,
	})
}

@(private)
tooltip_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("tooltip_docs_title", "Tooltip")
	doc_lede(
		"tooltip_docs_lede",
		"Hover-triggered floating hint: Tooltip_Trigger plus anchored Tooltip_Content in .POPOVER space.",
	)

	doc_preview("tooltip_docs_preview_wrap", tooltip_docs_preview)

	doc_section(
		"tooltip_docs_usage",
		"Usage",
		"Own open state and compose Trigger + Content inside the root child.",
		proc(_: w.Rectangle_State) {
			doc_code("tooltip_docs_usage_import", TOOLTIP_DOCS_USAGE_IMPORT)
			doc_code("tooltip_docs_usage_call", TOOLTIP_DOCS_USAGE_CALL)
		},
	)

	doc_section(
		"tooltip_docs_composition",
		"Composition",
		"Tooltip → Tooltip_Trigger + Tooltip_Content. Hover opens after show_delay; click does not toggle. One tooltip is active globally.",
		proc(_: w.Rectangle_State) {
			doc_code(
				"tooltip_docs_composition_tree",
				`Tooltip
├── Tooltip_Trigger
└── Tooltip_Content`,
			)
		},
	)

	doc_section(
		"tooltip_docs_api",
		"API Reference",
		"w.Tooltip, w.Tooltip_Trigger, and w.Tooltip_Content in oni/widgets/tooltip*.odin.",
		proc(_: w.Rectangle_State) {
			doc_h3("tooltip_docs_api_root_h3", "Tooltip props")
			doc_table("tooltip_docs_root_props", TOOLTIP_DOCS_PROPS[:])
			doc_h3("tooltip_docs_api_trigger_h3", "Tooltip_Trigger props")
			doc_table("tooltip_docs_trigger_props", TOOLTIP_TRIGGER_DOCS_PROPS[:])
			doc_h3("tooltip_docs_api_content_h3", "Tooltip_Content props")
			doc_table("tooltip_docs_content_props", TOOLTIP_CONTENT_DOCS_PROPS[:])
		},
	)
}

Widget_Tooltip :: proc() {
	doc_page("tooltip_docs", tooltip_docs_body)
}
