package globals

import o "../../oni"
import w "../../oni/widgets"

Routes :: enum {
	Docs,
	About,
	Layout,
	Artboard,
	Widgets,
	Components,
	Shortcuts,
}

/*
Product classification and frame pacing.

Edit `APP_TYPE` / `FRAME_MODE` below — not `exports.odin`, not `settings.kdl`.
Both are required; omitting `FRAME_MODE` is a compile error.
*/
App_Type :: enum {
	Application,
	Game,
}

// Application → tool shortcuts; Game → game shortcuts.
APP_TYPE :: App_Type.Application

// Engine-wide pacing (required). Continuous | On_Demand | Focused
FRAME_MODE :: o.Frame_Mode.Continuous

Menubar_Docs_Menu :: enum { NONE, FILE, EDIT, VIEW, PROFILES }
Menubar_Docs_Profile :: enum { PERSONAL, WORK }
Menubar_Docs_Action :: enum { NONE, NEW_TAB, NEW_WINDOW, EMAIL, COPY_LINK, PRINT, UNDO }

/*
App-local state kept in Persistent and rebound for leaf packages.

Storage lives in package app (`Persistent.app`); `app` is a pointer rebound
in `bind()` so components/routes can read it without importing `app`.
*/
Global_State :: struct {
	menubar_docs_menu:          Menubar_Docs_Menu,
	menubar_docs_toolbar:       bool,
	menubar_docs_profile:       Menubar_Docs_Profile,
	menubar_docs_action:        Menubar_Docs_Action,
	theme:                     o.Theme,
	image_texture:             o.Texture_Handle,
	frame_dt:                  f32,
	Route:                     Routes,
	settings_path:             string,
	shortcuts_table:           w.Shortcuts_Table_Session,
	graphics_docs_initialized: bool,
	vector_docs_path:          o.Vector_Path_Handle,
	vector_docs_error:         o.Vector_Error,
	svg_docs_asset:            o.Svg_Asset,
	svg_docs_result:           o.Svg_Load_Result,
	svg_docs_error:            o.Vector_Error,
	file_dialog_docs_open_path: string,
	file_dialog_docs_save_path: string,
	folder_pick_docs_path:     string,
}

app: ^Global_State
