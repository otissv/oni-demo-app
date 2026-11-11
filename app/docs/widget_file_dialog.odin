package oni_docs

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import ui "../ui"
import g "../globlas"
import "core:fmt"
import "core:strings"

@(private)
file_dialog_docs_open_status: o.File_Dialog_Status

@(private)
file_dialog_docs_save_status: o.File_Dialog_Status

@(private)
file_dialog_docs_open_error: o.File_Dialog_Error

@(private)
file_dialog_docs_save_error: o.File_Dialog_Error

@(private)
FILE_DIALOG_DOCS_USAGE_IMPORT :: `import o "oni"`

@(private)
FILE_DIALOG_DOCS_OPEN_CALL :: `result := o.Open_File_Dialog({
	title = "Open document",
	location = "documents/",
	filters = []o.File_Dialog_Filter{
		{name = "Text documents", pattern = "txt;md"},
		{name = "All files", pattern = "*"},
	},
})
defer o.Destroy_File_Dialog_Result(&result)

switch result.status {
case .Selected:
	next, err := strings.clone(result.paths[0])
	if err == nil {
		delete(app.open_path)
		app.open_path = next
	}
case .Cancelled:
case .Failed:
	o.Error_Reportf("Open failed (%v): %v", result.error_code, result.error)
}`

@(private)
FILE_DIALOG_DOCS_SAVE_CALL :: `result := o.Save_File_Dialog({
	title = "Save document",
	location = "documents/untitled.txt",
	filters = []o.File_Dialog_Filter{
		{name = "Text documents", pattern = "txt"},
		{name = "All files", pattern = "*"},
	},
})
defer o.Destroy_File_Dialog_Result(&result)
// Selected path only — the app owns writing, extension policy and replacement.`

@(private)
FILE_DIALOG_DOCS_OPTIONS := [?]Doc_Prop_Row {
	{"title", "string", `"" — native default`},
	{"location", "string", `"" — directory ends with separator`},
	{"accept_label", "string", `"" — native default`},
	{"cancel_label", "string", `"" — native default`},
	{"filters", "[]File_Dialog_Filter", "nil — open/save only"},
	{"allow_many", "bool", "false — open only; save rejects true"},
}

@(private)
FILE_DIALOG_DOCS_RESULT := [?]Doc_Prop_Row {
	{"status", "File_Dialog_Status", "Selected | Cancelled | Failed"},
	{"paths", "[]string", "owned; destroy with result"},
	{"selected_filter", "int", "0-based or -1"},
	{"error_code", "File_Dialog_Error", ".None on success/cancel"},
	{"error", "string", "owned diagnostic when allocated"},
}

@(private)
FILE_DIALOG_DOCS_FNS := [?]Doc_Prop_Row {
	{"Open_File_Dialog", "(File_Dialog_Options, Allocator) -> File_Dialog_Result", "modal open"},
	{"Save_File_Dialog", "(File_Dialog_Options, Allocator) -> File_Dialog_Result", "modal save path"},
	{"Destroy_File_Dialog_Result", "(^File_Dialog_Result)", "always; idempotent"},
}

@(private)
file_dialog_docs_retain :: proc(slot: ^string, path: string) {
	delete(slot^)
	slot^ = ""
	if len(path) == 0 {
		return
	}

	cloned, err := strings.clone(path)
	if err != nil {
		return
	}

	slot^ = cloned
}

@(private)
file_dialog_docs_status_text :: proc(status: o.File_Dialog_Status, err: o.File_Dialog_Error, path: string) -> string {
	switch status {
	case .Selected:
		return path != "" ? path : "(empty selection)"
	case .Cancelled:
		return "Cancelled — previous path unchanged"
	case .Failed:
		return fmt.tprintf("Failed (%v)", err)
	}

	return "No dialog yet"
}

@(private)
file_dialog_docs_on_open :: proc(_: ui.Button_Event) {
	result := o.Open_File_Dialog({
		title = "Open document",
		location = "documents/",
		filters = {
			{name = "Text documents", pattern = "txt;md"},
			{name = "All files", pattern = "*"},
		},
	})
	defer o.Destroy_File_Dialog_Result(&result)
	file_dialog_docs_open_status = result.status
	file_dialog_docs_open_error = result.error_code
	if result.status == .Selected && len(result.paths) > 0 {
		file_dialog_docs_retain(&g.app.file_dialog_docs_open_path, result.paths[0])
	}
}

@(private)
file_dialog_docs_on_save :: proc(_: ui.Button_Event) {
	result := o.Save_File_Dialog({
		title = "Save document",
		location = "documents/untitled.txt",
		filters = {
			{name = "Text documents", pattern = "txt"},
			{name = "All files", pattern = "*"},
		},
	})
	defer o.Destroy_File_Dialog_Result(&result)
	file_dialog_docs_save_status = result.status
	file_dialog_docs_save_error = result.error_code
	if result.status == .Selected && len(result.paths) > 0 {
		file_dialog_docs_retain(&g.app.file_dialog_docs_save_path, result.paths[0])
	}
}

@(private)
file_dialog_docs_open_preview :: proc(_: w.Rectangle_State) {
	doc_ui_button("file_dialog_docs_open_btn", "Open file…", on_click = file_dialog_docs_on_open)
	w.Text_Input({
		config = {
			id = "file_dialog_docs_open_path",
			text = g.app.file_dialog_docs_open_path,
			width = set.Width(.GROW),
			placeholder = "Selected open path",
		},
		on_change = proc(_: w.Text_Input_Event, text: string) {
			delete(g.app.file_dialog_docs_open_path)
			g.app.file_dialog_docs_open_path = text
		},
	})
	doc_muted(
		"file_dialog_docs_open_status",
		file_dialog_docs_status_text(
			file_dialog_docs_open_status,
			file_dialog_docs_open_error,
			g.app.file_dialog_docs_open_path,
		),
	)
}

@(private)
file_dialog_docs_save_preview :: proc(_: w.Rectangle_State) {
	doc_ui_button("file_dialog_docs_save_btn", "Save as…", on_click = file_dialog_docs_on_save)
	w.Text_Input({
		config = {
			id = "file_dialog_docs_save_path",
			text = g.app.file_dialog_docs_save_path,
			width = set.Width(.GROW),
			placeholder = "Selected save path",
		},
		on_change = proc(_: w.Text_Input_Event, text: string) {
			delete(g.app.file_dialog_docs_save_path)
			g.app.file_dialog_docs_save_path = text
		},
	})
	doc_muted(
		"file_dialog_docs_save_status",
		file_dialog_docs_status_text(
			file_dialog_docs_save_status,
			file_dialog_docs_save_error,
			g.app.file_dialog_docs_save_path,
		),
	)
}

@(private)
file_dialog_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("file_dialog_docs_title", "File open / save")
	doc_lede(
		"file_dialog_docs_lede",
		"Native modal path pickers via o.Open_File_Dialog and o.Save_File_Dialog. They select paths only — no file I/O. Call from a Button on_click (or other deliberate main-thread input), never from Layout. Always Destroy_File_Dialog_Result.",
	)

	doc_section(
		"file_dialog_docs_usage",
		"Usage",
		"Compose a controlled Text_Input with a neighboring Button. Both write app-owned path state. Clone selected paths before retaining them; delete the previous clone on replace or shutdown.",
		proc(_: w.Rectangle_State) {
			doc_code("file_dialog_docs_usage_import", FILE_DIALOG_DOCS_USAGE_IMPORT)
			doc_code("file_dialog_docs_open_call", FILE_DIALOG_DOCS_OPEN_CALL)
		},
	)

	doc_section(
		"file_dialog_docs_open",
		"Open file",
		"Filters are native UI hints (semicolon-separated extensions or *). allow_many may return several paths. Cancellation leaves app state unchanged.",
		proc(_: w.Rectangle_State) {
			doc_preview("file_dialog_docs_open_preview_wrap", file_dialog_docs_open_preview)
		},
	)

	doc_section(
		"file_dialog_docs_save",
		"Save path",
		"Save picks a destination path only. The app owns writing, extension policy and safe replacement. allow_many is rejected.",
		proc(_: w.Rectangle_State) {
			doc_preview("file_dialog_docs_save_preview_wrap", file_dialog_docs_save_preview)
			doc_code("file_dialog_docs_save_call", FILE_DIALOG_DOCS_SAVE_CALL)
		},
	)

	doc_section(
		"file_dialog_docs_contract",
		"Modal contract",
		"Requires initialized SDL video and the SDL main thread. The engine window is the modal parent when bound. Tick, draw and hot reload pause until return; queued keyboard/mouse/gamepad input is discarded afterward. Nested dialogs fail with Busy. Full details: oni/docs/NATIVE_DIALOGS.md.",
		nil,
	)

	doc_section(
		"file_dialog_docs_api",
		"API reference",
		"Engine entry points in oni/platform_file_dialog.odin; PascalCase aliases in oni/api.odin.",
		proc(_: w.Rectangle_State) {
			doc_h3("file_dialog_docs_api_fns_h3", "Functions")
			doc_table("file_dialog_docs_api_fns", FILE_DIALOG_DOCS_FNS[:])
			doc_h3("file_dialog_docs_api_options_h3", "File_Dialog_Options")
			doc_table("file_dialog_docs_api_options", FILE_DIALOG_DOCS_OPTIONS[:])
			doc_h3("file_dialog_docs_api_result_h3", "File_Dialog_Result")
			doc_table("file_dialog_docs_api_result", FILE_DIALOG_DOCS_RESULT[:])
		},
	)
}

Widget_File_Dialog :: proc() {
	doc_page("file_dialog_docs", file_dialog_docs_body)
}
