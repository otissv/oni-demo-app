package oni_docs

import o "../../oni"
import g "../globlas"

@(private)
SVG_DOCS_SOURCE :: `<svg xmlns="http://www.w3.org/2000/svg" width="240" height="120" viewBox="0 0 240 120">
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#38bdf8"/>
      <stop offset="1" stop-color="#6366f1"/>
    </linearGradient>
  </defs>
  <rect id="body" x="4" y="4" width="232" height="112" rx="20" fill="url(#sky)"/>
  <circle cx="180" cy="36" r="14" fill="#fde68a"/>
  <path d="M20 100 L85 30 L135 85 L165 60 L220 100 Z" fill="#ffffff" fill-opacity="0.85"/>
</svg>`

graphics_resources_init :: proc() {
	if g.app.graphics_docs_initialized {

		return
	}

	g.app.graphics_docs_initialized = true
	commands := [?]o.Vector_Path_Command {
		{kind = .Move, points = {0 = {20, 90}}},
		{kind = .Cubic, points = {{55, 5}, {145, 5}, {180, 90}}},
		{kind = .Line, points = {0 = {100, 65}}},
		{kind = .Close},
	}
	g.app.vector_docs_path, g.app.vector_docs_error = o.Vector_Create_Path(commands[:])

	if o.Async_Asset_Load_Ready() {
		handle, admitted := o.Admit_Svg_Memory(SVG_DOCS_SOURCE)
		if admitted {
			g.app.svg_docs_handle = handle
			g.app.svg_docs_admit = true
			g.app.svg_docs_result.ok = true
			o.Request_Frame()
		}
	}

	if !g.app.svg_docs_admit {
		g.app.svg_docs_asset, g.app.svg_docs_result = o.Load_Svg_Memory(SVG_DOCS_SOURCE)
	}

	if o.Async_Asset_Load_Ready() && !g.app.image_texture_loaded {
		tex, ok := o.Load_Texture("assets/oni-2.avif")
		if ok {
			g.app.image_texture = tex
			g.app.image_texture_loaded = true
			o.Request_Frame()
		}
	}
}

graphics_resources_poll :: proc() {
	if g.app == nil || !g.app.graphics_docs_initialized {
		return
	}

	if g.app.svg_docs_admit {
		switch o.Svg_Load_Status(g.app.svg_docs_handle) {
		case .Pending:
			o.Request_Frame()
		case .Ready:
			if g.app.svg_docs_asset == nil {
				g.app.svg_docs_asset = o.Svg_Load_Asset(g.app.svg_docs_handle)
				g.app.svg_docs_result.ok = g.app.svg_docs_asset != nil
				g.app.svg_docs_error = .None
			}
		case .Failed:
			if g.app.svg_docs_result.ok {
				g.app.svg_docs_result.ok = false
			}
		}
	}

	if g.app.image_texture_loaded && o.Texture_Status(g.app.image_texture) == .Pending {
		o.Request_Frame()
	}
}

graphics_resources_await_ready :: proc() {
	if g.app == nil || !g.app.graphics_docs_initialized {
		return
	}

	if !g.app.svg_docs_admit && g.app.svg_docs_asset != nil {
		return
	}

	if g.app.svg_docs_admit {
		o.assets_io_wait_idle()
		graphics_resources_poll()
	}
}

graphics_resources_shutdown :: proc() {
	icons_resources_shutdown()
	file_drop_docs_shutdown()
	delete(g.app.file_dialog_docs_open_path)
	delete(g.app.file_dialog_docs_save_path)
	delete(g.app.folder_pick_docs_path)
	g.app.file_dialog_docs_open_path = ""
	g.app.file_dialog_docs_save_path = ""
	g.app.folder_pick_docs_path = ""

	if !g.app.graphics_docs_initialized {
		return
	}

	if g.app.vector_docs_path != {} {
		_ = o.Vector_Destroy_Path(g.app.vector_docs_path)
	}

	if g.app.svg_docs_admit {
		o.Unload_Svg_Load(g.app.svg_docs_handle)
		g.app.svg_docs_handle = {}
		g.app.svg_docs_admit = false
	} else if g.app.svg_docs_asset != nil {
		o.Destroy_Svg_Asset(g.app.svg_docs_asset)
		o.Destroy_Svg_Load_Result(&g.app.svg_docs_result)
	}

	if g.app.image_texture_loaded {
		o.Unload_Texture(g.app.image_texture)
		g.app.image_texture = {}
		g.app.image_texture_loaded = false
	}

	g.app.vector_docs_path = {}
	g.app.vector_docs_error = .None
	g.app.svg_docs_asset = nil
	g.app.svg_docs_result = {}
	g.app.svg_docs_error = .None
	g.app.graphics_docs_initialized = false
}
