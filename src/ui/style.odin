package ui

import rl "vendor:raylib"

COLOR_BACKGROUND :: rl.Color{28, 39, 64, 255}
COLOR_BACKGROUND_OVERLAY :: rl.Color{28, 39, 64, 153}
COLOR_SURFACE :: rl.Color{52, 67, 92, 255}
COLOR_SURFACE_OVERLAY :: rl.Color{52, 67, 92, 153}
COLOR_SURFACE_FOCUSED :: rl.Color{70, 90, 120, 255}
COLOR_SURFACE_PRESSED :: rl.Color{242, 174, 72, 255}
COLOR_SURFACE_DISABLED :: rl.Color{65, 74, 91, 255}
COLOR_BORDER :: rl.Color{113, 132, 160, 255}
COLOR_ACCENT :: rl.Color{255, 200, 87, 255}
COLOR_TEXT :: rl.Color{247, 241, 222, 255}
COLOR_TEXT_PRESSED :: rl.Color{28, 39, 64, 255}
COLOR_TEXT_MUTED :: rl.Color{170, 181, 198, 255}
COLOR_DANGER :: rl.Color{239, 98, 98, 255}

FONT_SIZE_SMALL :: 16
FONT_SIZE_BODY :: 20
FONT_SIZE_TITLE :: 32

SPACE_SMALL :: 8
SPACE_MEDIUM :: 16
SPACE_LARGE :: 24
SPACE_XLARGE :: 32

BUTTON_HEIGHT :: 44

apply_raygui_style :: proc() {
	rl.GuiSetFont(rl.GetFontDefault())

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.BACKGROUND_COLOR), i32(rl.ColorToInt(COLOR_BACKGROUND)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), FONT_SIZE_BODY)
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SPACING), 1)

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BASE_COLOR_NORMAL), i32(rl.ColorToInt(COLOR_SURFACE)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BORDER_COLOR_NORMAL), i32(rl.ColorToInt(COLOR_BORDER)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.TEXT_COLOR_NORMAL), i32(rl.ColorToInt(COLOR_TEXT)))

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BASE_COLOR_FOCUSED), i32(rl.ColorToInt(COLOR_SURFACE_FOCUSED)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BORDER_COLOR_FOCUSED), i32(rl.ColorToInt(COLOR_ACCENT)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.TEXT_COLOR_FOCUSED), i32(rl.ColorToInt(COLOR_TEXT)))

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BASE_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_SURFACE_PRESSED)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BORDER_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_ACCENT)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.TEXT_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_TEXT_PRESSED)))

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BASE_COLOR_DISABLED), i32(rl.ColorToInt(COLOR_SURFACE_DISABLED)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BORDER_COLOR_DISABLED), i32(rl.ColorToInt(COLOR_BORDER)))
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.TEXT_COLOR_DISABLED), i32(rl.ColorToInt(COLOR_TEXT_MUTED)))

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.BORDER_WIDTH), 2)
	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiControlProperty.TEXT_PADDING), 10)

	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.BASE_COLOR_NORMAL), i32(rl.ColorToInt(COLOR_SURFACE)))
	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.TEXT_COLOR_NORMAL), i32(rl.ColorToInt(COLOR_TEXT)))
	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.BASE_COLOR_FOCUSED), i32(rl.ColorToInt(COLOR_TEXT)))
	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.BASE_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_TEXT)))
	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.TEXT_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_SURFACE_PRESSED)))
	rl.GuiSetStyle(rl.GuiControl.SLIDER, i32(rl.GuiControlProperty.BORDER_COLOR_FOCUSED), i32(rl.ColorToInt(COLOR_TEXT)))

	rl.GuiSetStyle(rl.GuiControl.LABEL, i32(rl.GuiControlProperty.TEXT_COLOR_PRESSED), i32(rl.ColorToInt(COLOR_SURFACE_PRESSED)))
}
