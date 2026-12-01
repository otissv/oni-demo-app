package oni_docs

import o "../../oni"

@(private)
ICONS_DOCS_SLOT_COUNT :: 5

@(private)
Icons_Docs_Slot :: struct {
	label:        string,
	source:       string,
	asset:        o.Svg_Asset,
	handle:       o.Svg_Load_Handle,
	color_target: o.Svg_Element_Handle,
	admit:        bool,
}

@(private)
ICONS_DOCS_SUN :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M12 3v2.25m6.364.386-1.591 1.591M21 12h-2.25m-.386 6.364-1.591-1.591M12 18.75V21m-4.773-4.227-1.591 1.591M5.25 12H3m4.227-4.773L5.636 5.636M15.75 12a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0Z"/>
</svg>`

@(private)
ICONS_DOCS_MOON :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M21.752 15.002A9.72 9.72 0 0 1 18 15.75c-5.385 0-9.75-4.365-9.75-9.75 0-1.33.266-2.597.748-3.752A9.753 9.753 0 0 0 3 11.25C3 16.635 7.365 21 12.75 21a9.753 9.753 0 0 0 9.002-5.998Z"/>
</svg>`

@(private)
ICONS_DOCS_HOME :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="m2.25 12 8.954-8.955c.44-.439 1.152-.439 1.591 0L21.75 12M4.5 9.75v10.125c0 .621.504 1.125 1.125 1.125H9.75v-4.875c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125V21h4.125c.621 0 1.125-.504 1.125-1.125V9.75M8.25 21h8.25"/>
</svg>`

@(private)
ICONS_DOCS_USER :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 6a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0ZM4.501 20.118a7.5 7.5 0 0 1 14.998 0A17.933 17.933 0 0 1 12 21.75c-2.676 0-5.216-.584-7.499-1.632Z"/>
</svg>`

@(private)
ICONS_DOCS_HEART :: `<svg id="theme_icon" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
  <path stroke-linecap="round" stroke-linejoin="round" d="M21 8.25c0-2.485-2.099-4.5-4.688-4.5-1.935 0-3.597 1.126-4.312 2.733-.715-1.607-2.377-2.733-4.313-2.733C5.1 3.75 3 5.765 3 8.25c0 7.22 9 12 9 12s9-4.78 9-12Z"/>
</svg>`

@(private)
icons_docs_slots: [ICONS_DOCS_SLOT_COUNT]Icons_Docs_Slot

@(private)
icons_docs_initialized: bool

/*
Total bundled icon slots on the demo page.
*/
Icons_Docs_Slot_Count :: proc() -> int {
	return ICONS_DOCS_SLOT_COUNT
}

/*
Number of icon slots with a ready SVG asset (for status text).
*/
Icons_Docs_Ready_Count :: proc() -> int {
	ready := 0

	for &slot in icons_docs_slots {
		if slot.asset != nil {
			ready += 1
		}
	}

	return ready
}

@(private)
icons_docs_color_target :: proc(slot: ^Icons_Docs_Slot) {
	if slot.color_target != {} || slot.asset == nil do return

	handle, ok := o.Svg_Lookup_Element(slot.asset, "theme_icon")

	if ok {
		slot.color_target = handle
	}
}

@(private)
icons_docs_poll_slot :: proc(slot: ^Icons_Docs_Slot) {
	if slot.asset != nil do return

	if slot.admit {
		switch o.Svg_Load_Status(slot.handle) {
		case .Pending:
			o.Request_Frame()
		case .Ready:
			slot.asset = o.Svg_Load_Asset(slot.handle)

			if slot.asset != nil {
				icons_docs_color_target(slot)
				o.Request_Frame()
			}
		case .Failed:
		}

		return
	}

	asset, result := o.Load_Svg_Memory(slot.source)
	defer o.Destroy_Svg_Load_Result(&result)

	if result.ok {
		slot.asset = asset
		icons_docs_color_target(slot)
	}
}

@(private)
icons_docs_admit_slot :: proc(slot: ^Icons_Docs_Slot) {
	if slot.admit || slot.asset != nil do return

	handle, ok := o.Admit_Svg_Memory(slot.source)

	if ok {
		slot.handle = handle
		slot.admit = true
		o.Request_Frame()
	}
}

icons_resources_init :: proc() {
	if icons_docs_initialized do return

	icons_docs_initialized = true
	icons_docs_slots = {
		0 = {label = "Sun", source = ICONS_DOCS_SUN},
		1 = {label = "Moon", source = ICONS_DOCS_MOON},
		2 = {label = "Home", source = ICONS_DOCS_HOME},
		3 = {label = "User", source = ICONS_DOCS_USER},
		4 = {label = "Heart", source = ICONS_DOCS_HEART},
	}

	for &slot in icons_docs_slots {
		if o.Async_Asset_Load_Ready() {
			icons_docs_admit_slot(&slot)
		} else {
			icons_docs_poll_slot(&slot)
		}
	}
}

icons_resources_poll :: proc() {
	if !icons_docs_initialized do return

	for &slot in icons_docs_slots {
		if o.Async_Asset_Load_Ready() && !slot.admit && slot.asset == nil {
			icons_docs_admit_slot(&slot)
		}

		icons_docs_poll_slot(&slot)
	}
}

icons_resources_shutdown :: proc() {
	if !icons_docs_initialized do return

	for &slot in icons_docs_slots {
		if slot.admit {
			o.Unload_Svg_Load(slot.handle)
		} else if slot.asset != nil {
			o.Destroy_Svg_Asset(slot.asset)
		}

		slot = {}
	}

	icons_docs_initialized = false
}

/*
Borrowed slice of demo icon slots (valid while docs resources are initialized).
*/
Icons_Docs_Slots :: proc() -> []Icons_Docs_Slot {
	if !icons_docs_initialized do return nil

	return icons_docs_slots[:]
}

@(private)
icons_docs_override_scratch: [ICONS_DOCS_SLOT_COUNT]o.Svg_Override

/*
Foreground `Color` override for Heroicons that stroke with currentColor.
*/
Icons_Docs_Foreground_Overrides :: proc(
	target: o.Svg_Element_Handle,
	slot_index: int,
) -> []o.Svg_Override {
	if target == {} do return nil

	if slot_index < 0 || slot_index >= ICONS_DOCS_SLOT_COUNT do return nil

	fg := o.theme_color(o.Color.FOREGROUND)
	icons_docs_override_scratch[slot_index] = {
		target = target,
		property = .Color,
		color = fg,
	}

	return icons_docs_override_scratch[slot_index : slot_index + 1]
}