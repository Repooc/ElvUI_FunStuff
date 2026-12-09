local E = unpack(ElvUI)
local UF = E:GetModule('UnitFrames')
local AB = E:GetModule('ActionBars')

local _G = _G
local pairs, pcall = pairs, pcall
local tinsert = tinsert

local DoEmote = DoEmote
local GetCVar, SetCVar = GetCVar, SetCVar
local InCombatLockdown, IsInInstance = InCombatLockdown, IsInInstance
local NUM_PET_ACTION_SLOTS = NUM_PET_ACTION_SLOTS
local PlayMusic, StopMusic = PlayMusic, StopMusic

local function IsRestricted()
	return InCombatLockdown() or IsInInstance()
end

-- Keep the effect outdoors and stop when entering combat or an instance.
local combatWatcher = CreateFrame('Frame')
combatWatcher:SetScript('OnEvent', function()
	if IsRestricted() then E:StopHarlemShake() end
end)

local function CanAnimate(object)
	-- Protected targets cannot reliably stop once combat lockdown begins.
	if not object or object:IsForbidden() or object:IsProtected() then return false end
	if object.HasSecretValues and object:HasSecretValues() then return false end
	if object.HasAnySecretAspect and object:HasAnySecretAspect() then return false end
	return true
end

local function CanShake(object)
	return CanAnimate(object) and object:IsShown()
end

function E:StopHarlemShake()
	if not self.isMassiveShaking then return end
	self.isMassiveShaking = nil
	combatWatcher:UnregisterEvent('PLAYER_REGEN_DISABLED')
	combatWatcher:UnregisterEvent('PLAYER_ENTERING_WORLD')
	combatWatcher:UnregisterEvent('ZONE_CHANGED_NEW_AREA')

	if self.massiveShakeIntroTimer then
		self:CancelTimer(self.massiveShakeIntroTimer)
		self.massiveShakeIntroTimer = nil
	end
	if self.massiveShakeTimer then
		self:CancelTimer(self.massiveShakeTimer)
		self.massiveShakeTimer = nil
	end

	-- Restore user settings before touching frames, whose restrictions may change.
	StopMusic()
	SetCVar('Sound_EnableAllSound', self.oldEnableAllSound)
	SetCVar('Sound_EnableMusic', self.oldEnableMusic)
	self.oldEnableAllSound, self.oldEnableMusic = nil, nil

	local popup, objects = self.harlemShakePopup, self.massiveShakeObjects
	self.harlemShakePopup, self.massiveShakeObjects = nil, nil
	if popup and popup.which == 'FUN_HARLEM_SHAKE' then
		pcall(self.StopShakeHorizontal, self, popup)
		self:StaticPopup_Hide('FUN_HARLEM_SHAKE')
	end
	for _, object in pairs(objects) do
		-- Try to stop existing animations even if the target gained restrictions.
		pcall(self.StopShake, self, object)
	end
	DoEmote('Dance')
end

function E:DoTheHarlemShake()
	self.massiveShakeIntroTimer = nil
	if not self.isMassiveShaking then return end
	if IsRestricted() then self:StopHarlemShake() return end

	for _, object in pairs(self.massiveShakeObjects) do
		-- Restrictions can change after the eligibility check.
		if CanShake(object) then pcall(self.Shake, self, object) end
	end
	self.massiveShakeTimer = self:ScheduleTimer('StopHarlemShake', 42.5)
end

function E:BeginHarlemShake(popup)
	if self.isMassiveShaking or IsRestricted() or not CanShake(popup) or popup.which ~= 'FUN_HARLEM_SHAKE' then return end
	local objects = {}
	local function AddObject(object)
		if CanShake(object) then tinsert(objects, object) end
	end
	AddObject(_G.GameTooltip)
	AddObject(_G.Minimap)
	AddObject(_G.ObjectiveTrackerFrame)
	AddObject(_G.LeftChatPanel)
	AddObject(_G.LeftChatToggleButton)
	AddObject(_G.RightChatPanel)
	AddObject(_G.RightChatToggleButton)
	AddObject(_G.ElvUI_HonorBarHolder)
	AddObject(_G.ElvUI_ExperienceBarHolder)
	AddObject(_G.ElvUI_ReputationBarHolder)

	for _, object in pairs(UF.units) do AddObject(object) end
	for _, header in pairs(UF.headers) do AddObject(header) end
	for _, bar in pairs(AB.handledBars) do
		for _, button in ipairs(bar.buttons) do AddObject(button) end
	end
	local stanceBar = _G.ElvUI_StanceBar
	if stanceBar then
		for _, button in ipairs(stanceBar.buttons) do AddObject(button) end
	end
	for i = 1, NUM_PET_ACTION_SLOTS do AddObject(_G['PetActionButton'..i]) end

	-- Mark the intro active too, so repeated requests cannot replace saved CVars.
	self.isMassiveShaking = true
	self.harlemShakePopup = popup
	self.oldEnableAllSound = GetCVar('Sound_EnableAllSound')
	self.oldEnableMusic = GetCVar('Sound_EnableMusic')
	self.massiveShakeObjects = objects
	combatWatcher:RegisterEvent('PLAYER_REGEN_DISABLED')
	combatWatcher:RegisterEvent('PLAYER_ENTERING_WORLD')
	combatWatcher:RegisterEvent('ZONE_CHANGED_NEW_AREA')
	if not pcall(self.ShakeHorizontal, self, popup) then
		self:StopHarlemShake()
		return
	end

	DoEmote('Dance')
	SetCVar('Sound_EnableAllSound', 1)
	SetCVar('Sound_EnableMusic', 1)
	PlayMusic(self.Media.Sounds.HarlemShake)
	self.massiveShakeIntroTimer = self:ScheduleTimer('DoTheHarlemShake', 15.5)
	return true -- Keep the popup open; its button can stop the intro or main effect.
end

function E:HarlemShakeToggle()
	if self.isMassiveShaking then
		self:StopHarlemShake()
	elseif not IsRestricted() then
		self:StaticPopup_Show('FUN_HARLEM_SHAKE')
	end
end
