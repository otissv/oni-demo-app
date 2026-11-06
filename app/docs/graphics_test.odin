#+test
package oni_docs

import "core:testing"
import o "../../oni"
import g "../globlas"

@(test)
graphics_resources_survive_reinitialization_and_release_on_reset :: proc(t: ^testing.T) {
	engine := new(o.State)
	defer free(engine)
	theme := new(o.Theme)
	defer free(theme)
	app: g.Global_State
	o.Bind(engine, theme)
	g.app = &app
	defer {
		graphics_resources_shutdown()
		o.Shutdown()
		o.Bind(nil, nil)
		g.app = nil
	}

	for _ in 0 ..< 3 {
		graphics_resources_init()
		testing.expect_value(t, app.vector_docs_error, o.Vector_Error.None)
		testing.expect(t, app.svg_docs_result.ok)
		testing.expect(t, app.svg_docs_asset != nil)
		path, asset := app.vector_docs_path, app.svg_docs_asset
		graphics_resources_init()
		testing.expect_value(t, app.vector_docs_path, path)
		testing.expect_value(t, app.svg_docs_asset, asset)

		body, found := o.Svg_Lookup_Element(asset, "body")
		testing.expect(t, found)
		instance, result := o.Prepare_Svg_Instance(asset, []o.Svg_Override{{
			target = body, property = .Fill, paint = o.Solid_Paint({240, 160, 40, 255}),
		}})
		testing.expect(t, result.ok && instance != nil)
		o.Destroy_Svg_Instance(instance)
		o.Destroy_Svg_Load_Result(&result)

		graphics_resources_shutdown()
		testing.expect(t, app.svg_docs_asset == nil)
		testing.expect_value(t, o.Get_Vector_Stats().live_paths, 0)
		graphics_resources_shutdown()
	}
}

@(private)
graphics_test_ui :: proc() {
	o.Begin_Screen()
	docs_route()
	o.End_Screen()
}

@(test)
graphics_routes_layout_and_record_their_live_previews :: proc(t: ^testing.T) {
	engine := new(o.State)
	defer free(engine)
	app := new(g.Global_State)
	defer free(app)
	app.theme = {palette = o.palette, color = .FOREGROUND, background = .BACKGROUND}
	g.app = app
	o.Bind(engine, &app.theme)
	engine.dpi = {logical_w = 1200, logical_h = 900, scale = 1}
	engine.view = o.view_default()
	o.batch_current().vertex_capacity = 64 * 1024
	o.batch_current().index_capacity = 64 * 1024 * 6
	previous_section := active_docs_section
	defer {
		active_docs_section = previous_section
		graphics_resources_shutdown()
		o.Shutdown()
		o.Bind(nil, nil)
		g.app = nil
	}
	graphics_resources_init()

	for section in ([]Docs_Section{.Vectors, .Svg, .Vectors}) {
		active_docs_section = section
		o.Begin_Frame()
		o.Render(graphics_test_ui)
		previews := 0

		for node in engine.ui.layout.nodes {
			if node.vector.active {
				previews += 1
				testing.expect(t, node.vector.dst.w > 0 && node.vector.dst.h > 0, "Preview must have a fitted rectangle")
				testing.expect_value(t, node.vector.error, o.Vector_Error.None)
			}
		}

		testing.expect_value(t, previews, 1 if section == .Vectors else 2)
		testing.expect_value(t, app.vector_docs_error, o.Vector_Error.None)
		testing.expect_value(t, app.svg_docs_error, o.Vector_Error.None)
		testing.expect(t, o.Get_Vector_Stats().path_cache_bytes > 0, "Preview must record tessellated geometry")
	}

	active_docs_section = .Vectors
	o.Begin_Frame()
	o.Render(proc() {
		if o.ui_pass() == .Draw {
			active_docs_section = .Svg
		}

		graphics_test_ui()
	})
	testing.expect_value(t, docs_frame_section, Docs_Section.Vectors)
	testing.expect(t, engine.frame_dirty, "Navigation during Draw must request the next frame")
	o.Begin_Frame()
	o.Render(graphics_test_ui)
	testing.expect_value(t, docs_frame_section, Docs_Section.Svg)
}
