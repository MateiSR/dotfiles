return {
	bg = "{{colors.surface.default.hex}}",
	raised = "{{colors.surface_container.default.hex}}",
	line = "{{colors.outline_variant.default.hex}}",
	selection = "{{colors.terminal_selection_bg.default.hex}}",
	faint = "{{colors.terminal_bright_black.default.hex}}",
	muted = "{{colors.on_surface_variant.default.hex}}",
	soft = "{{colors.terminal_normal_white.default.hex}}",
	fg = "{{colors.on_surface.default.hex}}",
	red = "{{colors.terminal_normal_red.default.hex}}",
	green = "{{colors.terminal_normal_green.default.hex}}",
	yellow = "{{colors.yellow_source.default.hex}}",
	magenta = "{{colors.terminal_normal_magenta.default.hex}}",
	cyan = "{{colors.terminal_normal_cyan.default.hex}}",
	diff_add = "{{colors.terminal_normal_green.default.hex | set_saturation: 35 | set_lightness: 13}}",
	diff_delete = "{{colors.terminal_normal_red.default.hex | set_saturation: 35 | set_lightness: 15}}",
<* if {{ colors.primary.default.saturation }} *>
	accent = "{{colors.primary.default.hex}}",
	diff_change = "{{colors.primary.default.hex | set_saturation: 30 | set_lightness: 15}}",
	diff_text = "{{colors.primary.default.hex | set_saturation: 40 | set_lightness: 28}}",
<* else *>
	accent = "{{colors.terminal_normal_blue.default.hex}}",
	diff_change = "{{colors.terminal_normal_blue.default.hex | set_saturation: 30 | set_lightness: 15}}",
	diff_text = "{{colors.terminal_normal_blue.default.hex | set_saturation: 40 | set_lightness: 28}}",
<* endif *>
}
