local E, L = unpack(ElvUI)
local FUN = E:GetModule('ElvUI_FunStuff')

FUN.availLayouts = {
	hellokitty = {
		name = '|cffDF4CBCHello Kitty|r',
		profileName = 'Hello Kitty v'..FUN.version,
		setupMethod = 'SetupHelloKitty',
		installMessage = '|cffDF4CBCHello Kitty|r: |cff00FF00'..L["Profile Imported"]..'|r',
	},
	tukui = {
		name = '|cffFF8000Tukui|r',
		profileName = 'Tukui v'..FUN.version,
		setupMethod = 'SetupTukuiProfile',
		installMessage = '|cffff8000Tukui|r: |cff00FF00'..L["Profile Imported"]..'|r',
	},
}

local function ApplyProfile(data)
	local layout = FUN.availLayouts[data.layout]
	-- Resolve the method when requested, after all layout modules have loaded.
	FUN[layout.setupMethod](FUN, data.newProfile)
	if data.onComplete then
		data.onComplete(layout, data.newProfile)
	end
end

E.PopupDialogs.FUN_PROFILE_WARNING = {
	button1 = L["Apply Changes"],
	button2 = L["CANCEL"],
	OnAccept = function(_, data)
		if data and FUN.availLayouts[data.layout] then
			ApplyProfile(data)
		end
	end,
	whileDead = 1,
	hideOnEscape = false,
	showAlert = true,
}

function FUN:RequestProfile(layoutKey, newProfile, onComplete)
	local layout = self.availLayouts[layoutKey]
	if not layout then return end

	local profileName = newProfile and layout.profileName or E.data:GetCurrentProfile()
	local exists = not newProfile
	if newProfile then
		for _, name in pairs(E.data:GetProfiles()) do
			if name == profileName then
				exists = true
				break
			end
		end
	end

	-- Keep the pending choice separate from the installer's mutable selection.
	local data = { layout = layoutKey, newProfile = newProfile, onComplete = onComplete }
	if exists then
		if newProfile then
			E.PopupDialogs.FUN_PROFILE_WARNING.text = format(L["Apply this full layout to profile |cffFFD100%s|r?\n\nThis replaces matching settings and frame positions and changes some character settings. Other profile settings may remain."], profileName)
		else
			E.PopupDialogs.FUN_PROFILE_WARNING.text = L["Apply the Hello Kitty theme to your current profile?\n\nThis changes colors and chat textures and enables dancing kitties. Frame positions and character settings stay unchanged."]
		end
		E:StaticPopup_Show('FUN_PROFILE_WARNING', nil, nil, data)
	else
		ApplyProfile(data)
	end
end
