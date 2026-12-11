local E, L = unpack(ElvUI)
local FUN = E:GetModule('ElvUI_FunStuff')
local _G = _G
local CreateFrame = CreateFrame
-- local GetCVar, SetCVar = GetCVar, SetCVar

local function OnDragStart(frame)
	frame:StartMoving()
end

local function OnDragStop(frame)
	frame:StopMovingOrSizing()
end

local function OnUpdate(frame, elapsed)
	if frame.elapsed and frame.elapsed > 0.1 then
		frame.tex:SetTexCoord((frame.curFrame - 1) * 0.1, 0, (frame.curFrame - 1) * 0.1, 1, frame.curFrame * 0.1, 0, frame.curFrame * 0.1, 1)

		if frame.countUp then
			frame.curFrame = frame.curFrame + 1
		else
			frame.curFrame = frame.curFrame - 1
		end

		if frame.curFrame > 10 then
			frame.countUp = false
			frame.curFrame = 9
		elseif frame.curFrame < 1 then
			frame.countUp = true
			frame.curFrame = 2
		end
		frame.elapsed = 0
	else
		frame.elapsed = (frame.elapsed or 0) + elapsed
	end
end

function FUN:ToggleHelloKittySound()

end

function FUN:CreateKittys()
	if _G.HelloKittyLeft then
		return
	end
	local helloKittyLeft = CreateFrame('Frame', 'HelloKittyLeft', _G.UIParent)
	helloKittyLeft:Size(120, 128)
	helloKittyLeft:SetMovable(true)
	helloKittyLeft:EnableMouse(true)
	helloKittyLeft:RegisterForDrag('LeftButton')
	helloKittyLeft:Point('BOTTOMLEFT', _G.LeftChatPanel, 'BOTTOMRIGHT', 2, -24)
	helloKittyLeft.tex = helloKittyLeft:CreateTexture(nil, 'OVERLAY')
	helloKittyLeft.tex:SetAllPoints()
	helloKittyLeft.tex:SetTexture(E.Media.Textures.HelloKitty)
	helloKittyLeft.tex:SetTexCoord(0, 0, 0, 1, 0, 0, 0, 1)
	helloKittyLeft.curFrame = 1
	helloKittyLeft.countUp = true
	helloKittyLeft:SetClampedToScreen(true)
	helloKittyLeft:SetScript('OnDragStart', OnDragStart)
	helloKittyLeft:SetScript('OnDragStop', OnDragStop)
	helloKittyLeft:SetScript('OnUpdate', OnUpdate)

	local helloKittyRight = CreateFrame('Frame', 'HelloKittyRight', _G.UIParent)
	helloKittyRight:Size(120, 128)
	helloKittyRight:SetMovable(true)
	helloKittyRight:EnableMouse(true)
	helloKittyRight:RegisterForDrag('LeftButton')
	helloKittyRight:Point('BOTTOMRIGHT', _G.RightChatPanel, 'BOTTOMLEFT', -2, -24)
	helloKittyRight.tex = helloKittyRight:CreateTexture(nil, 'OVERLAY')
	helloKittyRight.tex:SetAllPoints()
	helloKittyRight.tex:SetTexture(E.Media.Textures.HelloKitty)
	helloKittyRight.tex:SetTexCoord(0, 0, 0, 1, 0, 0, 0, 1)
	helloKittyRight.curFrame = 10
	helloKittyRight.countUp = false
	helloKittyRight:SetClampedToScreen(true)
	helloKittyRight:SetScript('OnDragStart', OnDragStart)
	helloKittyRight:SetScript('OnDragStop', OnDragStop)
	helloKittyRight:SetScript('OnUpdate', OnUpdate)
end

-- function FUN:ToggleDancingKittys()
function FUN:UpdateDancingKittys()
	if not _G.HelloKittyLeft or not _G.HelloKittyRight then FUN:CreateKittys() end
	_G.HelloKittyLeft:SetShown(E.db.fun.hellokitty.enable)
	_G.HelloKittyRight:SetShown(E.db.fun.hellokitty.enable)
end

function FUN:InitializeHelloKitty()
	if not E.db.fun.hellokitty.enable then return end
	FUN:Print('|cffDF4CBCHello Kitty|r: |cff00FF00'..L["Enabled"]..'|r')
	FUN:CreateKittys()
end
