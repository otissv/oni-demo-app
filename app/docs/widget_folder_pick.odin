package oni_docs

import o "../../oni"
import set "../../oni/set"
import w "../../oni/widgets"
import ui "../ui"
import g "../globlas"
import "core:fmt"
import "core:strings"

@(private)
folder_pick_docs_status: o.File_Dialog_Status

@(private)
folder_pick_docs_error: o.File_Dialog_Error

@(private)
FOLDER_PICK_DOCS_USAGE_IMPORT :: `import o "oni"`

@(private)
FOLDER_PICK_DOCS_CALL :: `result := o.Pick_Folder({
	title = "Choose folder",
	location = "documents/",
	allow_many = true,
})
defer o.Destroy_File_Dialog_Result(&result)

switch result.status {
case .Selected:
	next, err := strings.clone(result.paths[0])
	if err == nil {
		delete(app.folder_path)
		app.folder_path = next
	}
case .Cancelled:
case .Failed:
	o.Error_Reportf("Folder pick failed (%v): %v", result.error_code, result.error)
}`

@(private)
FOLDER_PICK_DOCS_OPTIONS := [?]Doc_Prop_Row {
	{"title", "string", `"" — native default`},
	{"location", "string", `"" — always a directory`},
	{"accept_label", "string", `"" — native default`},
	{"cancel_label", "string", `"" — native default`},
	{"filters", "[]File_Dialog_Filter", "must be empty"},
	{"allow_many", "bool", "false — multi-folder when true"},
}

@(private)
FOLDER_PICK_DOCS_FNS := [?]Doc_Prop_Row {
	{"Pick_Folder", "(File_Dialog_Options, Allocator) -> File_Dialog_Result", "modal folder pick"},
	{"Destroy_File_Dialog_Result", "(^File_Dialog_Result)", "always; idempotent"},
}

@(private)
folder_pick_docs_retain :: proc(path: string) {
	delete(g.app.folder_pick_docs_path)
	g.app.folder_pick_docs_path = ""
	if len(path) == 0 {
		return
	}

	cloned, err := strings.clone(path)
	if err != nil {
		return
	}

	g.app.folder_pick_docs_path = cloned
}

@(private)
folder_pick_docs_on_pick :: proc(_: ui.Button_Event) {
	result := o.Pick_Folder({
		title = "Choose folder",
		location = "documents/",
	})
	defer o.Destroy_File_Dialog_Result(&result)
	folder_pick_docs_status = result.status
	folder_pick_docs_error = result.error_code
	if result.status == .Selected && len(result.paths) > 0 {
		folder_pick_docs_retain(result.paths[0])
	}
}

@(private)
folder_pick_docs_preview :: proc(_: w.Rectangle_State) {
	doc_ui_button("folder_pick_docs_btn", "Pick folder…", on_click = folder_pick_docs_on_pick)
	w.Text_Input({
		config = {
			id = "folder_pick_docs_path",
			text = g.app.folder_pick_docs_path,
			width = set.Width(.GROW),
			placeholder = "Selected folder path",
		},
		on_change = proc(_: w.Text_Input_Event, text: string) {
			delete(g.app.folder_pick_docs_path)
			g.app.folder_pick_docs_path = text
		},
	})
	status: string
	switch folder_pick_docs_status {
	case .Selected:
		status = g.app.folder_pick_docs_path != "" ? g.app.folder_pick_docs_path : "(empty selection)"
	case .Cancelled:
		status = "Cancelled — previous folder unchanged"
	case .Failed:
		status = fmt.tprintf("Failed (%v)", folder_pick_docs_error)
	case:
		status = "No dialog yet"
	}
	doc_muted("folder_pick_docs_status", status)
}

@(private)
folder_pick_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("folder_pick_docs_title", "Folder pick")
	doc_lede(
		"folder_pick_docs_lede",
		"Native modal folder picker via o.Pick_Folder. Selects directories only — no filesystem mutation. Same modal, ownership and thread contract as file open/save. See also File open / save docs and oni/docs/NATIVE_DIALOGS.md.",
	)

	doc_section(
		"folder_pick_docs_usage",
		"Usage",
		"Invoke from a Button on_click. Clone retained paths into Persistent.app and Destroy_File_Dialog_Result every time, including cancel and failure. Folder pickers reject file filters rather than ignoring them.",
		proc(_: w.Rectangle_State) {
			doc_code("folder_pick_docs_usage_import", FOLDER_PICK_DOCS_USAGE_IMPORT)
			doc_code("folder_pick_docs_call", FOLDER_PICK_DOCS_CALL)
		},
	)

	doc_section(
		"folder_pick_docs_basic",
		"Basic",
		"location is always interpreted as a directory. allow_many may return several folders when the backend supports it.",
		proc(_: w.Rectangle_State) {
			doc_preview("folder_pick_docs_preview_wrap", folder_pick_docs_preview)
		},
	)

	doc_section(
		"folder_pick_docs_api",
		"API reference",
		"Shares File_Dialog_Options / File_Dialog_Result with open and save. Filters must be empty.",
		proc(_: w.Rectangle_State) {
			doc_h3("folder_pick_docs_api_fns_h3", "Functions")
			doc_table("folder_pick_docs_api_fns", FOLDER_PICK_DOCS_FNS[:])
			doc_h3("folder_pick_docs_api_options_h3", "File_Dialog_Options")
			doc_table("folder_pick_docs_api_options", FOLDER_PICK_DOCS_OPTIONS[:])
		},
	)
}

Widget_Folder_Pick :: proc() {
	doc_page("folder_pick_docs", folder_pick_docs_body)
}
