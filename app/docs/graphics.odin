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
	g.app.svg_docs_asset, g.app.svg_docs_result = o.Load_Svg_Memory(SVG_DOCS_SOURCE)
}

graphics_resources_shutdown :: proc() {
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

	o.Destroy_Svg_Asset(g.app.svg_docs_asset)
	o.Destroy_Svg_Load_Result(&g.app.svg_docs_result)
	g.app.vector_docs_path = {}
	g.app.vector_docs_error = .None
	g.app.svg_docs_asset = nil
	g.app.svg_docs_error = .None
	g.app.graphics_docs_initialized = false
}
