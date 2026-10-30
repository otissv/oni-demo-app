package oni_docs

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import "core:fmt"

@(private)
accordion_demo_single: [3]string

@(private)
accordion_demo_single_count: int

@(private)
accordion_demo_multiple: [3]string

@(private)
accordion_demo_multiple_count: int

@(private)
ACCORDION_DOCS_USAGE :: `open_items: [3]string
open_count: int

w.Accordion({
	config = {id = "faq", value = open_items[:open_count]},
	on_value_change = proc(value: []string) {
		// Copy into app-owned storage; value is frame-temporary.
		open_count = copy(open_items[:], value)
	},
	child = proc(_: w.Accordion_State) {
		w.Accordion_Item({
			config = {id = "shipping", value = "shipping"},
			child = proc(_: w.Accordion_Item_State) {
				w.Accordion_Trigger({
					config = {id = "shipping-trigger"},
					child = proc(_: w.Accordion_Trigger_State) {
						w.Text({config = {text = "Shipping options"}})
					},
				})
				w.Accordion_Content({
					config = {id = "shipping-content"},
					child = proc(_: w.Accordion_Content_State) {
						w.Text({config = {text = "Standard or express delivery."}})
					},
				})
			},
		})
	},
})`

@(private)
ACCORDION_DOCS_CONFIG := [?]Doc_Prop_Row {
	{"value", "[]string", "nil — all items closed"},
	{"multiple", "bool", "false — at most one open item"},
	{"prevent_collapse", "bool", "false — allow closing the last open item"},
	{"disabled", "Cfg(Style_Bool)", "set.Disabled(true) disables all triggers"},
	{"unmount", "bool (all part configs)", "false"},
	{"can_interactive_during_mount", "bool (all part configs)", "false"},
}

@(private)
ACCORDION_DOCS_PARTS := [?]Doc_Prop_Row {
	{"Accordion", "Accordion_Config + child(Accordion_State)", "Rectangle lifecycle and event props"},
	{"on_value_change", "proc(value: []string)", "Proposed selection; frame-temporary slice"},
	{"Accordion_Item", "Accordion_Item_Config + child(Accordion_Item_State)", "Collapsible lifecycle and event props"},
	{"Item config.value", "string", "Required, nonempty, unique within root"},
	{"Item config.disabled", "Cfg(Style_Bool)", "set.Disabled(true) disables this item"},
	{"Accordion_Trigger", "Accordion_Trigger_Props", "Collapsible_Trigger props; custom child content"},
	{"Accordion_Content", "Accordion_Content_Props", "Collapsible_Content props; custom child content"},
	{"Content config.force_mount", "bool", "false; true retains closed content as HIDDEN"},
	{"Accordion_Is_Open", "proc() -> bool", "Rendered item state; false outside an item"},
}

@(private)
accordion_docs_parts :: proc(
	state: w.Accordion_Item_State,
	label: proc(w.Accordion_Trigger_State),
	body: proc(w.Accordion_Content_State),
) {
	w.Accordion_Trigger({
		config = {
			id = fmt.tprintf("%s/trigger", state.config.id),
			width = set.Width(.GROW),
			padding = set.Padding(o.Pd_struct{x = 8, y = 14}),
			direction = set.Direction(.HORIZONTAL),
			justify = set.Justify(o.Justify_Pos{x = .SPACE_BETWEEN, y = .CENTER}),
		},
		child = label,
	})
	w.Accordion_Content({
		config = {
			id = fmt.tprintf("%s/content", state.config.id),
			width = set.Width(.GROW),
			padding = set.Padding(o.Pd_struct{l = 8, r = 8, b = 16}),
		},
		child = body,
	})
}

@(private)
accordion_docs_indicator :: proc() {
	w.Text({config = {text = w.Accordion_Is_Open() ? "−" : "+", color = set.Colors(.MUTED_FOREGROUND)}})
}

@(private)
accordion_docs_shipping :: proc(state: w.Accordion_Item_State) {
	accordion_docs_parts(state, proc(_: w.Accordion_Trigger_State) {
		w.Text({config = {text = "What are your shipping options?"}})
		accordion_docs_indicator()
	}, proc(_: w.Accordion_Content_State) {
		w.Text({config = {text = "Choose standard delivery or express delivery at checkout.", font_size = set.F32(14)}})
	})
}

@(private)
accordion_docs_returns :: proc(state: w.Accordion_Item_State) {
	accordion_docs_parts(state, proc(_: w.Accordion_Trigger_State) {
		w.Text({config = {text = "What is your return policy?"}})
		accordion_docs_indicator()
	}, proc(_: w.Accordion_Content_State) {
		w.Text({config = {text = "Contact support to arrange a return within 30 days.", font_size = set.F32(14)}})
	})
}

@(private)
accordion_docs_items :: proc(state: w.Accordion_State) {
	w.Accordion_Item({
		config = {
			id = fmt.tprintf("%s/shipping", state.config.id),
			value = "shipping",
			width = set.Width(.GROW),
			border = set.Border(o.Bd{b = 1}),
			border_color = set.Border_color(.BORDER),
		},
		child = accordion_docs_shipping,
	})
	w.Accordion_Item({
		config = {
			id = fmt.tprintf("%s/returns", state.config.id),
			value = "returns",
			width = set.Width(.GROW),
			border = set.Border(o.Bd{b = 1}),
			border_color = set.Border_color(.BORDER),
		},
		child = accordion_docs_returns,
	})
	w.Accordion_Item({
		config = {id = fmt.tprintf("%s/disabled", state.config.id), value = "disabled", disabled = set.Disabled(true), width = set.Width(.GROW)},
		child = proc(state: w.Accordion_Item_State) {
			accordion_docs_parts(state, proc(_: w.Accordion_Trigger_State) {
				w.Text({config = {text = "Disabled item", color = set.Colors(.MUTED_FOREGROUND)}})
			}, nil)
		},
	})
}

@(private)
accordion_docs_single :: proc(_: w.Rectangle_State) {
	w.Accordion({
		config = {id = "accordion-single", width = set.Width(f32(480)), value = accordion_demo_single[:accordion_demo_single_count]},
		on_value_change = proc(value: []string) {
			accordion_demo_single_count = copy(accordion_demo_single[:], value)
		},
		child = accordion_docs_items,
	})
}

@(private)
accordion_docs_multiple :: proc(_: w.Rectangle_State) {
	w.Accordion({
		config = {id = "accordion-multiple", width = set.Width(f32(480)), multiple = true, value = accordion_demo_multiple[:accordion_demo_multiple_count]},
		on_value_change = proc(value: []string) {
			accordion_demo_multiple_count = copy(accordion_demo_multiple[:], value)
		},
		child = accordion_docs_items,
	})
}

@(private)
accordion_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("accordion-title", "Accordion")
	doc_muted("accordion-intro", "A vertical group of controlled, composable disclosure items. Built from Rectangle and Collapsible; nest arbitrary widgets inside each trigger and panel.")
	doc_preview("accordion-single-preview", accordion_docs_single)
	doc_section("accordion-usage", "Usage", "Import oni/widgets as w. The caller owns selection and passes it every frame; these examples keep their values private to this documentation file. Each Item has a stable config.id and a unique config.value; compose Trigger and Content inside its child.", proc(_: w.Rectangle_State) {
		doc_code("accordion-usage-code", ACCORDION_DOCS_USAGE)
	})
	doc_section("accordion-multiple-section", "Multiple and disabled items", "Set config.multiple = true to expand several items. Root config.disabled disables every item; Item config.disabled disables just that item, without hiding its existing open content. Disabled triggers are skipped by Tab and arrow navigation.", proc(_: w.Rectangle_State) {
		doc_preview("accordion-multiple-preview", accordion_docs_multiple)
	})
	doc_section("accordion-controlled", "Controlled selection and memory", "on_value_change proposes the next selection; it never writes config.value. Copy the temporary slice into app-owned storage before retaining it. String storage remains caller-owned: dynamically generated item values must outlive the stored selection. The current tree keeps its selection snapshot until the next frame, even if a callback rejects a change or updates the original array.", nil)
	doc_section("accordion-policy", "Selection policy", "Single mode uses the first nonempty value. Multiple mode removes duplicate and empty values while preserving order. Unknown values are retained so dynamically mounted items can become active later. Duplicate Item values represent the same selection and must be avoided. Empty-valued or orphan Items remain closed and disabled. config.prevent_collapse blocks closing the last selected value, but does not choose an initial value; initialize config.value yourself when an open item is required.", nil)
	doc_section("accordion-keyboard", "Keyboard and nesting", "Tab visits every enabled trigger. Enter or Space toggles the focused item. Up and Down move focus with wrapping; Home and End select the first or last enabled trigger without expanding it. Nested Accordion roots own their selection and navigation independently. Triggers support custom text and icons; Accordion_Is_Open returns the current item's rendered state. The native SDL widget has no browser DOM or ARIA attributes.", nil)
	doc_section("accordion-content", "Content and lifecycle", "Closed panels leave layout by default. config.force_mount retains a closed panel as HIDDEN, including its layout space. Content inherits Collapsible lifecycle behavior. Root state and events alias Rectangle; Item state and events alias Collapsible, including state.open. Trigger and Content expose the full corresponding Collapsible props, lifecycle hooks and events. Keep the child declaration order identical across Layout and Draw, and place interactive controls in Content rather than inside Trigger.", nil)
	doc_section("accordion-api", "API Reference", "Config contains data; child and event callbacks belong on props. Apply normal set.* style overrides on any part's config. All four parts have separate widget kinds for layout inspection.", proc(_: w.Rectangle_State) {
		doc_table("accordion-config-table", ACCORDION_DOCS_CONFIG[:])
		doc_table("accordion-parts-table", ACCORDION_DOCS_PARTS[:])
		doc_table("accordion-style-table", DOC_WIDGET_CONFIG[:])
	})
}

Widget_Accordion :: proc() {
	doc_page("accordion-docs", accordion_docs_body)
}
