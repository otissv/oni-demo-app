package oni_docs

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import c "../components"

Docs_Section :: enum {
	Layout,
	Widgets,
	Artboard,
	Shortcuts,
	Vectors,
	Svg,
	Icons,
}

active_docs_section: Docs_Section = .Widgets

@(private)
docs_frame_section: Docs_Section

docs_route :: proc() {
	if o.ui_pass() == .Layout {
		docs_frame_section = active_docs_section
	}

	c.View("docs_view", docs_sidebar, docs_container)

	if o.ui_pass() == .Draw && active_docs_section != docs_frame_section {
		o.Request_Frame()
	}
}

docs_sidebar :: proc(state: w.Rectangle_State) {
	w.Rectangle({
		config = {
			id = "docs-sidebar",
			width = set.Width(.GROW),
			direction = set.Direction(.VERTICAL),
			gap_y = set.Gap_Y(u16(24)),
		},
		child = proc(state: w.Rectangle_State) {
			c.sidebar_section("layout-sidebar", proc(state: w.Rectangle_State) {
				c.sidebar_heading("layout-sidebar-heading", "Layout")
				layout_sidebar(state)
			})

			c.sidebar_section("widgets-sidebar", proc(state: w.Rectangle_State) {
				c.sidebar_heading("widgets-sidebar-heading", "Widgets")
				widget_sidebar(state)
			})

			c.sidebar_section("artboard-sidebar", proc(state: w.Rectangle_State) {
				c.sidebar_heading("artboard-sidebar-heading", "Artboard")
				artboard_sidebar(state)
			})

			c.sidebar_section("graphics-sidebar", proc(_: w.Rectangle_State) {
				c.sidebar_heading("graphics-sidebar-heading", "Graphics")
				c.sidebar_item("graphics-vectors", "Vectors", proc() {
					active_docs_section = .Vectors
				})
				c.sidebar_item("graphics-svg", "SVG", proc() {
					active_docs_section = .Svg
				})
				c.sidebar_item("graphics-icons", "Icons", proc() {
					active_docs_section = .Icons
				})
			})

			c.sidebar_section("shortcuts-sidebar", proc(state: w.Rectangle_State) {
				c.sidebar_heading("shortcuts-sidebar-heading", "Shortcuts")
				shortcuts_sidebar(state)
			})
		},
	})
}

docs_container :: proc(state: w.Rectangle_State) {
	switch docs_frame_section {
	case .Layout:
		layout_container(state)
	case .Widgets:
		widget_container(state)
	case .Artboard:
		artboard_container(state)
	case .Shortcuts:
		shortcuts_container(state)
	case .Vectors:
		vectors_route()
	case .Svg:
		svg_route()
	case .Icons:
		icons_route()
	}
}
