package oni_docs

import o "../../oni"
import w "../../oni/widgets"
import set "../../oni/set"
import g "../globlas"
import "core:fmt"
import "core:strings"
import "core:path/filepath"

@(private)
file_drop_docs_shutdown :: proc() {
	d := &g.app.file_drop_docs
	for &label in d.labels {
		delete(label)
		label = ""
	}
	if d.preview != {} {
		o.Unload_Texture(d.preview)
	}
	d^ = {}
}

@(private)
file_drop_docs_on_drop :: proc(event: w.File_Drop_Event) {
	d := &g.app.file_drop_docs
	if event.status != .Selected {
		d.status = event.status
		d.error = event.error_code

		return
	}

	labels: [8]string
	for path, i in event.paths[:min(len(event.paths), len(labels))] {
		end := min(len(path), 192)
		for end > 0 && end < len(path) && u8(path[end]) & 0xc0 == 0x80 {
			end -= 1
		}
		label, err := strings.clone(path[:end])

		if err != nil {
			for allocated in labels { delete(allocated) }
			d.status = .Failed
			d.error = .Allocation_Failed

			return
		}
		labels[i] = label
	}

	file_drop_docs_shutdown()
	d.labels = labels
	d.count = len(event.paths)
	d.status = .Selected
	for path in event.paths[:min(len(event.paths), len(labels))] {
		ext := filepath.ext(path)
		image := false
		for supported in ([8]string{".png", ".jpg", ".jpeg", ".webp", ".avif", ".bmp", ".tga", ".gif"}) {
			if strings.equal_fold(ext, supported) { image = true; break }
		}

		if image {
			d.preview, _ = o.Load_Texture(path)
			d.preview_requested = true

			break
		}
	}
}

@(private)
file_drop_docs_zone_content :: proc(frame: w.File_Drop_Target_State) {
	w.Text({config = {id = "file-drop-prompt", text = "Drop files here"}})
	w.Text({config = {
		id = "file-drop-hint",
		text = "Files stay on your computer. Image previews load in the background.",
	}})
	border := o.Color.BORDER

	if frame.is_drag_over { border = .PRIMARY }

	w.Rectangle({config = {id = "file-drop-indicator", width = set.Width(.GROW), height = set.Height(3), background = set.Background(border)}})
}

@(private)
FILE_DROP_USAGE :: `w.File_Drop_Target({
    config = {id = "imports", width = set.Width(.GROW), height = set.Height(160)},
    child = build_drop_contents,
    on_drop = proc(event: w.File_Drop_Event) {
        if event.status == .Selected {
            // Paths are borrowed until this callback returns.
            // Clone retained paths; use Load_Texture for an async preview.
        } else {
            // Handle event.error_code, including .Queue_Full.
        }
    },
})`

@(private)
file_drop_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("file-drop-title", "File Drop")
	doc_lede("file-drop-lede", "Drag files from your file manager into a composable drop target. Complete selections arrive together; the app owns its imported data.")
	w.File_Drop_Target({
		config = {
			id = "file-drop-imports",
			width = set.Width(.GROW),
			height = set.Height(150),
			padding = set.Padding(20),
			border = set.Border(1),
			border_color = set.Border_color(.BORDER),
			radius = set.Radius(8),
			direction = set.Direction(.VERTICAL),
			gap_y = set.Gap_Y(u16(12)),
		},
		child = file_drop_docs_zone_content,
		on_drop = file_drop_docs_on_drop,
	})

	d := &g.app.file_drop_docs
	status := "No files imported yet."

	if d.status == .Selected {
		status = fmt.tprintf("Received %d files. Showing up to eight path labels.", d.count)
	} else if d.status == .Failed {
		status = fmt.tprintf("Drop failed: %v", d.error)
	}
	doc_muted("file-drop-status", status)
	for label, i in d.labels {
		if label != "" {
			w.Text({config = {id = fmt.tprintf("file-drop-path-%d", i), text = label}})
		}
	}

	if d.preview_requested {
		switch o.Texture_Status(d.preview) {
		case .Pending:
			doc_muted("file-drop-preview-status", "Loading image…")
		case .Failed:
			doc_muted("file-drop-preview-status", "This file could not be decoded as an image.")
		case .Ready:
			w.Image({config = {id = "file-drop-preview", texture = d.preview, width = set.Width(420), height = set.Height(240), texture_fit = set.Texture_Fit(.CONTAIN)}})
		}
	}
	doc_section("file-drop-usage", "Usage", "Callbacks run during Draw. Keep the same child tree in both passes. Clone retained paths and release them on replacement or shutdown.", proc(_: w.Rectangle_State) {
		doc_code("file-drop-usage-code", FILE_DROP_USAGE)
	})
	doc_section("file-drop-policy", "Acceptance and ownership", "accept(paths) can reject a whole selection using metadata. on_drop reports .Selected or .Failed, including allocation, input, limit, queue and policy errors. The widget releases callback paths automatically. Use Take_File_Drop and Destroy_File_Drop_Result for window-level ownership instead.")
}

Widget_File_Drop :: proc() {
	doc_page("file-drop-docs", file_drop_docs_body)
}
