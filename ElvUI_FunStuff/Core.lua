local E, L = unpack(ElvUI)
local EP = LibStub('LibElvUIPlugin-1.0')
local AddOnName, Engine = ...

local FUN = E:NewModule(AddOnName, 'AceHook-3.0', 'AceEvent-3.0')
_G[AddOnName] = Engine

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata or GetAddOnMetadata

FUN.Configs = {}
FUN.Title = GetAddOnMetadata(AddOnName, 'Title')
FUN.RequiredVersion = 13.78

function FUN:ParseVersionString()
	local version = GetAddOnMetadata(AddOnName, 'Version')
	local prevVersion = GetAddOnMetadata(AddOnName, 'X-PreviousVersion')
	if strfind(version, 'project%-version') then
		return prevVersion, prevVersion..'-git', nil, true
	else
		local release, extra = strmatch(version, '^v?([%d.]+)(.*)')
		-- Keep version identifiers intact, including patch numbers and trailing zeros.
		return release, release..extra, extra ~= ''
	end
end

FUN.version, FUN.versionString, FUN.versionDev, FUN.versionGit = FUN:ParseVersionString()

E.PopupDialogs.FUN_HARLEM_SHAKE = {
	text = L["ElvUI needs to perform database optimizations please be patient."],
	button1 = OKAY,
	OnAccept = function(popup)
		if E.isMassiveShaking then
			E:StopHarlemShake()
		else
			return E:BeginHarlemShake(popup)
		end
	end,
	OnHide = function(popup)
		if E.harlemShakePopup == popup then E:StopHarlemShake() end
	end,
	whileDead = 1,
}

E.PopupDialogs.FUN_CONFIG_RL = {
	text = L["You have selected an option that will need a reload before the profile is fully installed.\n\nYou can continue to finish the installer now or you can click \"Reload Now\" so the changes take effect then finish the rest of the installer after the reload.\n\nAfter the reload finishes, you need to either click \"Skip Process\" or continue with the rest of the installer until the end and click \"Finished\"."],
	button1 = L["RELOAD NOW"],
	button2 = L["HIDE"],
	OnAccept = ReloadUI,
	whileDead = 1,
	hideOnEscape = true,
	showAlert = true,
}

function FUN:Print(...)
	(E.db and _G[E.db.general.messageRedirect] or _G.DEFAULT_CHAT_FRAME):AddMessage(strjoin('', '|cff1784d1[|r|cFF16C3F2Fun|rStuff|cff1784d1]|r ', ...)) -- I put DEFAULT_CHAT_FRAME as a fail safe.
end

local function GetOptions()
	for _, func in pairs(FUN.Configs) do
		func()
	end
end

local function LoadCommands()
	E:RegisterChatCommand('harlemshake', 'HarlemShakeToggle')
end

function FUN:UpdateOptions()
	FUN.db = E.db.fun
	FUN:UpdateDancingKittys()
	FUN:UpdateTukuiPanels()
	FUN:UpdateLines('top')
	FUN:UpdateLines('bottom')
end

local function VersionCheck()
	if E.version < FUN.RequiredVersion then
		FUN:Print(format('|cffbf0008%s|r', L["This plugin requires a higher version of ElvUI, please check for an update and reload your ui."]))
		return true
	end
end

local function UpdateClassColorEntries()
	E:UpdateClassColor(E.db.fun.lines.top.horizontal.borderColor)
	E:UpdateClassColor(E.db.fun.lines.top.horizontal.backdropColor)

	E:UpdateClassColor(E.db.fun.lines.top.left.borderColor)
	E:UpdateClassColor(E.db.fun.lines.top.left.backdropColor)
	E:UpdateClassColor(E.db.fun.lines.top.left.cube.borderColor)
	E:UpdateClassColor(E.db.fun.lines.top.left.cube.backdropColor)

	E:UpdateClassColor(E.db.fun.lines.top.right.borderColor)
	E:UpdateClassColor(E.db.fun.lines.top.right.backdropColor)
	E:UpdateClassColor(E.db.fun.lines.top.right.cube.borderColor)
	E:UpdateClassColor(E.db.fun.lines.top.right.cube.backdropColor)

	E:UpdateClassColor(E.db.fun.lines.bottom.horizontal.borderColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.horizontal.backdropColor)

	E:UpdateClassColor(E.db.fun.lines.bottom.left.borderColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.left.backdropColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.left.cube.borderColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.left.cube.backdropColor)

	E:UpdateClassColor(E.db.fun.lines.bottom.right.borderColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.right.backdropColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.right.cube.borderColor)
	E:UpdateClassColor(E.db.fun.lines.bottom.right.cube.backdropColor)
end

function FUN:Initialize()
	if VersionCheck() then return end

	EP:RegisterPlugin(AddOnName, GetOptions)
	LoadCommands()
	UpdateClassColorEntries()

	FUN:InitializeHelloKitty()
	FUN:InitializeTukui()
	FUN:UpdateOptions()
	hooksecurefunc(E, 'UpdateDB', FUN.UpdateOptions)

	if not E.private.fun.install_complete then
		E.PluginInstaller:Queue(FUN.installTable)
	end

	if not FUNDB then
		_G.FUNDB = {}
	end
end

E.Libs.EP:HookInitialize(FUN, FUN.Initialize)
