local E, L = unpack(ElvUI)
local LCG = E.Libs.CustomGlow

local FUN = E:GetModule('ElvUI_FunStuff')
FUN.lines = {
	top = {},
	bottom = {},
}

local function VerifyColorTable(data)
	if data.r > 1 or data.r < 0 then data.r = 1 end
	if data.g > 1 or data.g < 0 then data.g = 1 end
	if data.b > 1 or data.b < 0 then data.b = 1 end
	if data.a and (data.a > 1 or data.a < 0) then data.a = 1 end
end

local function GetColorTable(data)
	if not data.r or not data.g or not data.b then
		error('GetColorTable: Could not unpack color values.')
	end

	VerifyColorTable(data)

	local r, g, b, a = data.r, data.g, data.b, data.a
	return { r, g, b, a }
end

local MixinTable = {}
do
	local frames, proc = {}, { xOffset = 3, yOffset = 3 }
	function MixinTable:ShowGlow()
		local line = self.line
		local db = self.db[line].customGlow

		local style = db.useStyle and db.style or self.db.customGlow.style
		local glow = LCG.startList[style]
		if frames[self] and frames[self] ~= style then
			self:HideGlow()
		end

		if glow then
			local color = db.useColor and db.color or self.db.customGlow.color

			local checkedColor = GetColorTable(color)

			if style == 'Proc Glow' then -- this uses an options table
				proc.color = checkedColor
				proc.duration = db.duration
				proc.startAnim = db.startAnimation
				proc.frameLevel = db.frameLevel

				glow(self, proc)
			else
				local pixel, cast = style == 'Pixel Glow', style == 'Autocast Shine'
				local arg3, arg4, arg6, arg9, arg11

				if pixel or cast then arg3, arg4 = db.lines, db.speed else arg3 = db.speed end
				if pixel then arg6, arg11 = db.size, db.frameLevel elseif cast then arg9 = db.frameLevel end

				glow(self, checkedColor, arg3, arg4, nil, arg6, nil, nil, arg9, nil, arg11)
			end

			frames[self] = style
		end
	end

	function MixinTable:HideGlow(style)
		local line = self.line
		local db = self.db[line].customGlow
		-- Settings may already belong to a different profile or glow style.
		style = style or frames[self] or db.useStyle and db.style or self.db.customGlow.style

		local glow = LCG.stopList[style]

		if glow then
			glow(self)

			frames[self] = nil
		end
	end

	function FUN:StopAllGlows()
		for button in next, frames do
			button:HideGlow()
		end
	end
end

local function CreateBottomTukuiPanels()
	if _G.TukuiBottomLine then return end

	local TukuiBottomLine = CreateFrame('Frame', 'TukuiBottomLine', E.UIParent)
	TukuiBottomLine:SetTemplate('Default')
	TukuiBottomLine:SetSize(2, 2)
	TukuiBottomLine:Point('BOTTOMLEFT', 18, 30)
	TukuiBottomLine:Point('BOTTOMRIGHT', -18, 30)
	TukuiBottomLine:SetFrameStrata('BACKGROUND')
	TukuiBottomLine:SetFrameLevel(0)
	-- TukuiBottomLine:CreateShadow(2)

	local TukuiBottomLeftVerticalLine = CreateFrame('Frame', 'TukuiBottomLeftVerticalLine', TukuiBottomLine)
	TukuiBottomLeftVerticalLine:SetTemplate('Default')
	TukuiBottomLeftVerticalLine:SetSize(2, E.db.chat.panelHeight or 180)
	TukuiBottomLeftVerticalLine:Point('BOTTOMRIGHT', TukuiBottomLine, 'BOTTOMLEFT', 0, 0)
	TukuiBottomLeftVerticalLine:SetFrameLevel(0)
	TukuiBottomLeftVerticalLine:SetFrameStrata('BACKGROUND')
	TukuiBottomLeftVerticalLine:SetAlpha(1)
	-- TukuiBottomLeftVerticalLine:CreateShadow(2)

	local TukuiBottomRightVerticalLine = CreateFrame('Frame', 'TukuiBottomRightVerticalLine', TukuiBottomLine)
	TukuiBottomRightVerticalLine:SetTemplate('Default')
	TukuiBottomRightVerticalLine:SetSize(2, E.db.chat.separateSizes and E.db.chat.panelHeightRight or E.db.chat.panelHeight or 180)
	TukuiBottomRightVerticalLine:Point('BOTTOMLEFT', TukuiBottomLine, 'BOTTOMRIGHT', 0, 0)
	TukuiBottomRightVerticalLine:SetFrameLevel(0)
	TukuiBottomRightVerticalLine:SetFrameStrata('BACKGROUND')
	TukuiBottomRightVerticalLine:SetAlpha(1)
	-- TukuiBottomRightVerticalLine:CreateShadow(2)

	local TukuiCubeBottomLeft = CreateFrame('Frame', 'TukuiCubeBottomLeft', TukuiBottomLeftVerticalLine)
	TukuiCubeBottomLeft:SetTemplate('Default')
	TukuiCubeBottomLeft:SetSize(10, 10)
	TukuiCubeBottomLeft:Point('BOTTOM', TukuiBottomLeftVerticalLine, 'TOP', 0, E.PixelMode and 0 or E.Border)
	TukuiCubeBottomLeft:EnableMouse(true)
	TukuiCubeBottomLeft:SetFrameLevel(0)
	-- TukuiCubeBottomLeft:CreateShadow(2)
	TukuiCubeBottomLeft:SetScript('OnMouseDown', function(_, Button)
		if (Button == 'LeftButton') then
			ToggleFrame(_G['ChatMenu'])
		end
	end)

	local TukuiCubeBottomRight = CreateFrame('Frame', 'TukuiCubeBottomRight', TukuiBottomRightVerticalLine)
	TukuiCubeBottomRight:SetTemplate('Default')
	TukuiCubeBottomRight:SetSize(10, 10)
	TukuiCubeBottomRight:Point('BOTTOM', TukuiBottomRightVerticalLine, 'TOP', 0, E.PixelMode and 0 or E.Border)
	TukuiCubeBottomRight:EnableMouse(true)
	TukuiCubeBottomRight:SetFrameLevel(0)
	-- TukuiCubeBottomRight:CreateShadow(2)
	TukuiCubeBottomRight:SetScript('OnMouseDown', function(_, button)
		if (button == 'LeftButton') then
			ToggleCharacter('ReputationFrame')
		end
	end)
end
CreateBottomTukuiPanels()

local function CreateLines(which)
	if not which then return end
	if FUN.lines[which].horizontal then return end

	local db = E.db.fun.lines[which]
	local isTop = which == 'top'
	local leftOffset = db.left.xOffset and (db.left.xOffset >= 0 and db.left.xOffset or -db.left.xOffset) or -18
	local rightOffset = db.right.xOffset and (db.right.xOffset <= 0 and db.right.xOffset or -db.right.xOffset) or -18
	local yOffset = db.horizontal.yOffset and ((isTop and db.horizontal.yOffset <= 0) or (not isTop and db.horizontal.yOffset >= 0)) and db.horizontal.yOffset or -db.horizontal.yOffset or (isTop and -30 or 30)

	local line = FUN.lines[which]
	local Horizontal = CreateFrame('Frame', nil, E.UIParent)
	Horizontal:SetTemplate(nil, nil, true)
	Horizontal:SetSize(2, db.horizontal.width or 2)
	Horizontal:Point(isTop and 'TOPLEFT' or 'BOTTOMLEFT', leftOffset, yOffset)
	Horizontal:Point(isTop and 'TOPRIGHT' or 'BOTTOMRIGHT', rightOffset, yOffset)
	Horizontal:SetFrameStrata('BACKGROUND')
	Horizontal:SetFrameLevel(0)
	Horizontal.line = 'horizontal'
	line.horizontal = Horizontal
	Mixin(Horizontal, MixinTable)
	-- Horizontal:CreateShadow(2)

	local LeftLine = CreateFrame('Frame', nil, Horizontal)
	LeftLine:SetTemplate(nil, nil, true)
	LeftLine:SetSize(db.left.width or 2, db.left.length or 180)
	LeftLine:Point(isTop and 'TOPRIGHT' or 'BOTTOMRIGHT', Horizontal, isTop and 'TOPLEFT' or 'BOTTOMLEFT', 0, 0)
	LeftLine:SetFrameLevel(0)
	LeftLine:SetFrameStrata('BACKGROUND')
	LeftLine:SetAlpha(1)
	LeftLine.line = 'left'
	line.left = LeftLine
	Mixin(LeftLine, MixinTable)
	-- LeftLine:CreateShadow(2)

	local LeftCube = CreateFrame('Frame', nil, LeftLine)
	LeftCube:SetTemplate(nil, nil, true)
	LeftCube:SetSize(10, 10)
	LeftCube:Point(isTop and 'TOP' or 'BOTTOM', LeftLine, isTop and 'BOTTOM' or 'TOP', 0, E.PixelMode and 0 or E.Border)
	LeftCube:EnableMouse(true)
	LeftCube:SetFrameLevel(0)
	LeftCube.line = 'left'
	line.left.cube = LeftCube
	-- LeftCube:CreateShadow(2)

	local RightLine = CreateFrame('Frame', nil, Horizontal)
	RightLine:SetTemplate(nil, nil, true)
	RightLine:SetSize(db.right.width or 2, db.right.length or 180)
	RightLine:Point(isTop and 'TOPLEFT' or 'BOTTOMLEFT', Horizontal, isTop and 'TOPRIGHT' or 'BOTTOMRIGHT', 0, 0)
	RightLine:SetFrameLevel(0)
	RightLine:SetFrameStrata('BACKGROUND')
	RightLine:SetAlpha(1)
	RightLine.line = 'right'
	line.right = RightLine
	Mixin(RightLine, MixinTable)
	-- RightLine:CreateShadow(2)

	local RightCube = CreateFrame('Frame', nil, RightLine)
	RightCube:SetTemplate(nil, nil, true)
	RightCube:SetSize(10, 10)
	RightCube:Point(isTop and 'TOP' or 'BOTTOM', RightLine, isTop and 'BOTTOM' or 'TOP', 0, E.PixelMode and 0 or E.Border)
	RightCube:EnableMouse(true)
	RightCube:SetFrameLevel(0)
	RightCube.line = 'right'
	line.right.cube = RightCube
	-- RightCube:CreateShadow(2)
end

function FUN:UpdateLines(which)
	if not which then return end

	if not FUN.lines[which].horizontal then CreateLines(which) end
	local db = E.db.fun.lines[which]
	local isTop = which == 'top'
	local leftOffset = db.left.xOffset and (db.left.xOffset >= 0 and db.left.xOffset or -db.left.xOffset) or -18
	local rightOffset = db.right.xOffset and (db.right.xOffset <= 0 and db.right.xOffset or -db.right.xOffset) or -18
	local yOffset = db.horizontal.yOffset and ((isTop and db.horizontal.yOffset <= 0) or (not isTop and db.horizontal.yOffset >= 0)) and db.horizontal.yOffset or -db.horizontal.yOffset or (isTop and -30 or 30)
	local lines = FUN.lines[which]

	lines.db = db
	lines.horizontal:ClearAllPoints()
	lines.horizontal:Point(isTop and 'TOPLEFT' or 'BOTTOMLEFT', leftOffset, yOffset)
	lines.horizontal:Point(isTop and 'TOPRIGHT' or 'BOTTOMRIGHT', rightOffset, yOffset)
	lines.horizontal:SetSize(2, db.horizontal.width or 2)
	lines.horizontal:SetBackdropBorderColor(db.horizontal.borderColor.r, db.horizontal.borderColor.g, db.horizontal.borderColor.b, db.horizontal.borderColor.a)
	lines.horizontal:SetBackdropColor(db.horizontal.backdropColor.r, db.horizontal.backdropColor.g, db.horizontal.backdropColor.b, db.horizontal.backdropColor.a)
	lines.horizontal.db = db
	if db.enable and db.horizontal.useCustomGlow then
		lines.horizontal:ShowGlow()
	else
		lines.horizontal:HideGlow()
	end

	lines.left:SetSize(db.left.width or 2, db.left.length or 180)
	lines.left:SetBackdropBorderColor(db.left.borderColor.r, db.left.borderColor.g, db.left.borderColor.b, db.left.borderColor.a)
	lines.left:SetBackdropColor(db.left.backdropColor.r, db.left.backdropColor.g, db.left.backdropColor.b, db.left.backdropColor.a)
	lines.left.db = db
	if db.enable and db.left.useCustomGlow then
		lines.left:ShowGlow()
	else
		lines.left:HideGlow()
	end

	lines.left.cube:SetSize(db.left.cube.size, db.left.cube.size)
	lines.left.cube:SetBackdropBorderColor(db.left.cube.borderColor.r, db.left.cube.borderColor.g, db.left.cube.borderColor.b, db.left.cube.borderColor.a)
	lines.left.cube:SetBackdropColor(db.left.cube.backdropColor.r, db.left.cube.backdropColor.g, db.left.cube.backdropColor.b, db.left.cube.backdropColor.a)
	lines.left.cube.db = db

	lines.right:SetSize(db.right.width or 2, db.right.length or 180)
	lines.right:SetBackdropBorderColor(db.right.borderColor.r, db.right.borderColor.g, db.right.borderColor.b, db.right.borderColor.a)
	lines.right:SetBackdropColor(db.right.backdropColor.r, db.right.backdropColor.g, db.right.backdropColor.b, db.right.backdropColor.a)
	lines.right.db = db
	if db.enable and db.right.useCustomGlow then
		lines.right:ShowGlow()
	else
		lines.right:HideGlow()
	end

	lines.right.cube:SetSize(db.right.cube.size, db.right.cube.size)
	lines.right.cube:SetBackdropBorderColor(db.right.cube.borderColor.r, db.right.cube.borderColor.g, db.right.cube.borderColor.b, db.right.cube.borderColor.a)
	lines.right.cube:SetBackdropColor(db.right.cube.backdropColor.r, db.right.cube.backdropColor.g, db.right.cube.backdropColor.b, db.right.cube.backdropColor.a)
	lines.right.cube.db = db

	lines.horizontal:SetShown(db.enable)
end

function FUN:UpdateTukuiPanels()
	if not _G.TukuiBottomLine then CreateBottomTukuiPanels() end
	local chat = E.db.chat
	_G.TukuiBottomLeftVerticalLine:SetHeight(chat.panelHeight or 180)
	_G.TukuiBottomRightVerticalLine:SetHeight(chat.separateSizes and chat.panelHeightRight or chat.panelHeight or 180)
	_G.TukuiBottomLine:SetShown(E.db.fun.tukui.enable)
end

function FUN:InitializeTukui()
	FUN:SecureHook(E:GetModule('Chat'), 'PositionChats', 'UpdateTukuiPanels')
	if not E.db.fun.tukui.enable then return end
	FUN:Print('|cffFF8000Tukui|r: |cff00FF00'..L["Enabled"]..'|r')
	FUN:UpdateTukuiPanels()
end
