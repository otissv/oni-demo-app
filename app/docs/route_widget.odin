package oni_docs

import c "../../app/components"
import w "../../oni/widgets"


Sidebar_Widgets_options :: enum {
	WIDGET_ACCORDION,
	WIDGET_BUTTON,
	WIDGET_CALENDAR,
	WIDGET_CHECKBOX,
	WIDGET_COLLAPSIBLE,
	WIDGET_COLOR_PICKER,
	WIDGET_CONTEXT_MENU,
	WIDGET_DATE_PICKER,
	WIDGET_DIALOG,
	WIDGET_FILE_DIALOG,
	WIDGET_FILE_DROP,
	WIDGET_FOLDER_PICK,
	WIDGET_IMAGE,
	WIDGET_LINK,
	WIDGET_MENUBAR,
	WIDGET_POPOVER,
	WIDGET_PRESERVE,
	WIDGET_PROGRESS,
	WIDGET_RADIO,
	WIDGET_RECTANGLE,
	WIDGET_RICH_TEXT,
	WIDGET_RICH_TEXT_INPUT,
	WIDGET_SELECT,
	WIDGET_SLIDER,
	WIDGET_TABLE,
	WIDGET_TABS,
	WIDGET_TEXT,
	WIDGET_TEXT_INPUT,
	WIDGET_TOOLTIP,
}

@(private)
active_widget_option: Sidebar_Widgets_options = .WIDGET_CONTEXT_MENU


widget_container := proc(state: w.Rectangle_State) {
	switch active_widget_option {
	case .WIDGET_ACCORDION:
		Widget_Accordion()
	case .WIDGET_BUTTON:
		Widget_Button()
	case .WIDGET_CALENDAR:
		Widget_Calendar()
	case .WIDGET_CHECKBOX:
		Widget_Checkbox()
	case .WIDGET_COLLAPSIBLE:
		Widget_Collapsible()
	case .WIDGET_COLOR_PICKER:
		Widget_Color_Picker()
	case .WIDGET_CONTEXT_MENU:
		Widget_Context_Menu()
	case .WIDGET_DATE_PICKER:
		Widget_Date_Picker()
	case .WIDGET_DIALOG:
		Widget_Dialog()
	case .WIDGET_FILE_DIALOG:
		Widget_File_Dialog()
	case .WIDGET_FILE_DROP:
		Widget_File_Drop()
	case .WIDGET_FOLDER_PICK:
		Widget_Folder_Pick()
	case .WIDGET_IMAGE:
		Widget_Image()
	case .WIDGET_LINK:
		Widget_Link()
	case .WIDGET_MENUBAR:
		Widget_Menubar()
	case .WIDGET_POPOVER:
		Widget_Popover()
	case .WIDGET_PRESERVE:
		Widget_Preserve()
	case .WIDGET_PROGRESS:
		Widget_Progress()
	case .WIDGET_RADIO:
		Widget_Radio()
	case .WIDGET_RECTANGLE:
		Widget_Rectangle()
	case .WIDGET_RICH_TEXT:
		Widget_Rich_Text()
	case .WIDGET_RICH_TEXT_INPUT:
		Widget_Rich_Text_Input()
	case .WIDGET_SELECT:
		Widget_Select()
	case .WIDGET_SLIDER:
		Widget_Slider()
	case .WIDGET_TABLE:
		Widget_Table()
	case .WIDGET_TABS:
		Widget_Tabs()
	case .WIDGET_TEXT:
		WidgetText()
	case .WIDGET_TEXT_INPUT:
		Widget_Text_Input()
	case .WIDGET_TOOLTIP:
		Widget_Tooltip()
	}
}

widget_sidebar := proc(state: w.Rectangle_State) {
	c.sidebar_item("widget-file-drop", "File Drop", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_FILE_DROP
	})

	c.sidebar_item("widget-accordion", "Accordion", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_ACCORDION
	})

	c.sidebar_item("widget-button", "Button", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_BUTTON
	})

	c.sidebar_item("widget-calendar", "Calendar", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_CALENDAR
	})

	c.sidebar_item("widget-checkbox", "Checkbox", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_CHECKBOX
	})

	c.sidebar_item("widget-collapsible", "Collapsible", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_COLLAPSIBLE
	})

	c.sidebar_item("widget-color-picker", "Color Picker", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_COLOR_PICKER
	})

	c.sidebar_item("widget-context-menu", "Context Menu", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_CONTEXT_MENU
	})

	c.sidebar_item("widget-date-picker", "Date Picker", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_DATE_PICKER
	})

	c.sidebar_item("widget-image", "Image", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_IMAGE
	})

	c.sidebar_item("widget-link", "Link", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_LINK
	})

	c.sidebar_item("widget-menubar", "Menubar", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_MENUBAR
	})

	c.sidebar_item("widget-popover", "Popover", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_POPOVER
	})

	c.sidebar_item("widget-dialog", "Dialog", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_DIALOG
	})

	c.sidebar_item("widget-file-dialog", "File open / save", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_FILE_DIALOG
	})

	c.sidebar_item("widget-folder-pick", "Folder pick", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_FOLDER_PICK
	})

	c.sidebar_item("widget-preserve", "Preserve", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_PRESERVE
	})

	c.sidebar_item("widget-progress", "Progress", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_PROGRESS
	})

	c.sidebar_item("widget-radio", "Radio", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_RADIO
	})

	c.sidebar_item("widget-rectangle", "Rectangle", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_RECTANGLE
	})

	c.sidebar_item("widget-rich-text", "RichText", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_RICH_TEXT
	})

	c.sidebar_item("widget-rich-text-input", "RichText Input", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_RICH_TEXT_INPUT
	})

	c.sidebar_item("widget-select", "Select", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_SELECT
	})

	c.sidebar_item("widget-slider", "Slider", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_SLIDER
	})

	c.sidebar_item("widget-table", "Table", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_TABLE
	})

	c.sidebar_item("widget-tabs", "Tabs", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_TABS
	})

	c.sidebar_item("widget-tooltip", "Tooltip", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_TOOLTIP
	})

	c.sidebar_item("widget-text", "Text", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_TEXT
	})

	c.sidebar_item("widget-text-input", "Text Input", proc() {
		active_docs_section = .Widgets
		active_widget_option = .WIDGET_TEXT_INPUT
	})
}
