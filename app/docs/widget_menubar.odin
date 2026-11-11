package oni_docs

import g "../globlas"
import set "../../oni/set"
import w "../../oni/widgets"

@(private)
menubar_docs_value :: proc() -> string {
	switch g.app.menubar_docs_menu {
	case .NONE: return ""
	case .FILE: return "file"
	case .EDIT: return "edit"
	case .VIEW: return "view"
	case .PROFILES: return "profiles"
	}

	return ""
}

@(private)
menubar_docs_set_value :: proc(value: string) {
	switch value {
	case "file": g.app.menubar_docs_menu = .FILE
	case "edit": g.app.menubar_docs_menu = .EDIT
	case "view": g.app.menubar_docs_menu = .VIEW
	case "profiles": g.app.menubar_docs_menu = .PROFILES
	case: g.app.menubar_docs_menu = .NONE
	}
}

@(private)
menubar_docs_action_label :: proc() -> string {
	switch g.app.menubar_docs_action {
	case .NONE: return "Choose a command from the menu."
	case .NEW_TAB: return "New Tab"
	case .NEW_WINDOW: return "New Window"
	case .EMAIL: return "Share by Email"
	case .COPY_LINK: return "Copy Link"
	case .PRINT: return "Print"
	case .UNDO: return "Undo"
	}

	return ""
}

@(private)
menubar_docs_preview :: proc(_: w.Rectangle_State) {
	w.Menubar({
		config = {id = "docs_menubar", value = menubar_docs_value()},
		on_value_change = menubar_docs_set_value,
		child = proc(_: w.Menubar_State) {
			w.Menubar_Menu({config = {value = "file"}, child = proc(_: w.Menubar_Menu_State) {
				w.Menubar_Trigger({config = {id = "docs_menu_file", text_value = "File"}})
				w.Menubar_Content({child = proc(_: w.Menubar_Content_State) {
					w.Menubar_Group({child = proc(_: w.Menubar_Group_State) {
						w.Menubar_Item({config = {id = "docs_menu_new", text_value = "New Tab"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
							g.app.menubar_docs_action = .NEW_TAB
							return true
						}, child = proc(_: w.Menubar_Item_State) {
							w.Text({config = {text = "New Tab", width = set.Width(.FIT)}})
							w.Menubar_Shortcut({config = {text = "Ctrl+T"}})
						}})
						w.Menubar_Item({config = {text_value = "New Window"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
							g.app.menubar_docs_action = .NEW_WINDOW
							return true
						}})
						w.Menubar_Item({config = {text_value = "New Private Window", disabled = set.Disabled(true)}})
					}})
					w.Menubar_Separator({})
					w.Menubar_Sub({config = {id = "docs_menu_share"}, child = proc(_: w.Menubar_Sub_State) {
						w.Menubar_Sub_Trigger({config = {text_value = "Share"}})
						w.Menubar_Sub_Content({child = proc(_: w.Menubar_Content_State) {
							w.Menubar_Item({config = {text_value = "Email"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
								g.app.menubar_docs_action = .EMAIL
								return true
							}})
							w.Menubar_Item({config = {text_value = "Copy Link"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
								g.app.menubar_docs_action = .COPY_LINK
								return true
							}})
						}})
					}})
					w.Menubar_Separator({})
					w.Menubar_Item({config = {text_value = "Print"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
						g.app.menubar_docs_action = .PRINT
						return true
					}})
				}})
			}})
			w.Menubar_Menu({config = {value = "edit"}, child = proc(_: w.Menubar_Menu_State) {
				w.Menubar_Trigger({config = {text_value = "Edit"}})
				w.Menubar_Content({child = proc(_: w.Menubar_Content_State) {
					w.Menubar_Item({config = {text_value = "Undo"}, on_select = proc(_: w.Menubar_Item_Event) -> bool {
						g.app.menubar_docs_action = .UNDO
						return true
					}})
					w.Menubar_Item({config = {text_value = "Redo", disabled = set.Disabled(true)}})
				}})
			}})
			w.Menubar_Menu({config = {value = "view"}, child = proc(_: w.Menubar_Menu_State) {
				w.Menubar_Trigger({config = {text_value = "View"}})
				w.Menubar_Content({child = proc(_: w.Menubar_Content_State) {
					w.Menubar_Checkbox_Item({config = {text_value = "Show Toolbar", checked = g.app.menubar_docs_toolbar, close_on_select = set.Bool(false)}, on_checked_change = proc(checked: bool) {
						g.app.menubar_docs_toolbar = checked
					}})
				}})
			}})
			w.Menubar_Menu({config = {value = "profiles"}, child = proc(_: w.Menubar_Menu_State) {
				w.Menubar_Trigger({config = {text_value = "Profiles"}})
				w.Menubar_Content({child = proc(_: w.Menubar_Content_State) {
					w.Menubar_Label({config = {text = "Switch Profile"}})
					w.Menubar_Radio_Group({config = {value = g.app.menubar_docs_profile == .WORK ? "work" : "personal"}, on_value_change = proc(value: string) {
						g.app.menubar_docs_profile = value == "work" ? .WORK : .PERSONAL
					}, child = proc(_: w.Menubar_Radio_Group_State) {
						w.Menubar_Radio_Item({config = {value = "personal", text_value = "Personal"}})
						w.Menubar_Radio_Item({config = {value = "work", text_value = "Work"}})
					}})
				}})
			}})
		},
	})
	w.Text({config = {text = menubar_docs_action_label()}})
}

@(private)
menubar_docs_body :: proc(_: w.Rectangle_State) {
	doc_title("menubar_docs_title", "Menubar")
	doc_lede("menubar_docs_lede", "A persistent command bar with composable menus, checkboxes, radio groups, and nested submenus.")
	doc_preview("menubar_docs_preview", menubar_docs_preview)
	doc_section("menubar_docs_usage", "Usage", "The app owns config.value: an empty string closes the bar. Update the value in on_value_change. Always declare Trigger and Content together; Content controls its own visibility.", proc(_: w.Rectangle_State) {
		doc_code("menubar_docs_usage_code", `w.Menubar({
    config = {id = "commands", value = app.menu},
    on_value_change = proc(value: string) { app.menu = value },
    child = proc(_: w.Menubar_State) {
        w.Menubar_Menu({config = {value = "file"}, child = proc(_: w.Menubar_Menu_State) {
            w.Menubar_Trigger({config = {text_value = "File"}})
            w.Menubar_Content({child = proc(_: w.Menubar_Content_State) {
                w.Menubar_Item({config = {text_value = "Save"}, on_select = save})
            }})
        }})
    },
})`)
	})
	doc_section("menubar_docs_keyboard", "Keyboard", "Left and Right move between top menus. Up and Down open a menu or move between enabled items. Home and End jump to the edges. Enter and Space select. Type to search. Escape closes one level and returns focus; Tab leaves the bar.", nil)
	doc_section("menubar_docs_selection", "Selection", "on_select returns true to accept an action or false to cancel it. Items close the menu by default; set close_on_select = set.Bool(false) to keep it open. Checkbox checked values and radio group values remain app-owned. Shortcut is a visual hint: register executable commands through the engine shortcuts API.", nil)
	doc_section("menubar_docs_layout", "Placement and styling", "Use normal Widget_Config overrides on each visual part. Content supports anchor_align, anchor_gap, and viewport_margin. Submenus flip to remain inside the viewport. Set navigation_direction = .RTL on the root for reversed layout and arrow navigation. loop = .OFF disables wrapping.", nil)
}

Widget_Menubar :: proc() {
	doc_page("menubar_docs", menubar_docs_body)
}
