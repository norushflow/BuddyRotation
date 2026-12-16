local handler
local frame = {
    RegisterEvent = function() end, UnregisterEvent = function() end,
    SetScript = function(_, _, fn) handler = fn end,
}
function CreateFrame() return frame end

-- Client detection from the interface number.
local function client(interface)
    function GetBuildInfo() return "", "", "", interface end
    local ns = {}
    assert(loadfile("Client.lua"))("BuddyRotation", ns)
    return ns.client
end
assert(client(16001) == "Forever" and client(120105) == "Retail" and client(11507) == nil)

local starts = 0
local buddy = {client = "Forever", InitializeRotation = function() starts = starts + 1 end}
local function login(legacy, embedded)
    ForeverbuddyCharDB = legacy
    SlashCmdList = {BUDDYROTATION = embedded}
    assert(loadfile("Initialize.lua"))("BuddyRotation", buddy)
    handler(frame, "ADDON_LOADED", "BuddyRotation")
    handler(frame, "PLAYER_LOGIN")
end
local legacy = {rotations = {{key = "BuddyRot4"}}, rotationSerial = 4}
login(legacy, function() end)
assert(starts == 0 and buddy.char.rotations[1].key == "BuddyRot4")
legacy.rotations[2] = {key = "BuddyRot5"}
legacy.rotationSerial = 5
handler(frame, "PLAYER_LOGOUT")
login(nil)
assert(starts == 1 and #buddy.char.rotations == 2 and buddy.char.rotationSerial == 5)
table.remove(buddy.char.rotations, 1)
login({rotations = {{key = "BuddyRot4"}}})
assert(starts == 2 and #buddy.char.rotations == 1 and buddy.char.rotations[1].key == "BuddyRot5")

-- Saved 0.1.x sequences stay untouched; Retail ignores ForeverBuddy data.
buddy.client = "Retail"
BuddyRotationCharDB = {rotations = {{key = "BuddyRot1"}, {key = "NRFRot2"}}, rotationSerial = 2}
login({rotations = {{key = "BuddyRot9"}}})
assert(#buddy.char.rotations == 2)

-- NoRushFlow sequences are copied once, deletions stay deleted and its data is not changed.
BuddyRotationCharDB = {rotations = {{key = "BuddyRot1", preset = "damage"}}, rotationSerial = 1}
local source = {
    rotations = {{key = "NRFRot3", preset = "damage", steps = {{name = "A"}}},
        {key = "NRFRot4", preset = "heal", presetSig = "x", steps = {}}},
    rotationSerial = 4, rotationPresetsOff = true,
}
NoRushFlowCharDB = {Retail = {buddy = source}}
login(nil)
local rotations = buddy.char.rotations
assert(#rotations == 3 and not rotations[2].preset and rotations[3].preset == "heal")
assert(buddy.char.rotationSerial == 4 and buddy.char.rotationPresetsOff)
assert(source.rotations[1].preset == "damage" and rotations[2].steps ~= source.rotations[1].steps)
table.remove(rotations, 2)
buddy.char.rotationPresetsOff = nil
login(nil)
assert(#buddy.char.rotations == 2 and not buddy.char.rotationPresetsOff)
NoRushFlowCharDB = nil

-- NoRushFlow's per-class store is copied once per macro key into this add-on's store.
do
    BuddyRotationCharDB, BuddyRotationDB = {rotations = {}}, nil
    NoRushFlowCharDB = nil
    NoRushFlowDB = {Retail = {buddy = {rotationStore = {MAGE = {serial = 7,
        specs = {[62] = {{key = "NRFRot7", label = "A", steps = {}}}}}}}}}
    login(nil)
    local store = BuddyRotationDB.rotationStore.MAGE
    assert(#store.specs[62] == 1 and store.serial == 7 and store.specs[62][1] ~= NoRushFlowDB.Retail.buddy.rotationStore.MAGE.specs[62][1])
    table.remove(store.specs[62], 1)
    login(nil)
    assert(#store.specs[62] == 0)
    NoRushFlowDB, BuddyRotationDB = nil, nil
end

-- NoRushFlow always has priority: with it loaded this add-on claims nothing and stays dormant.
do
    local before = starts
    SlashCmdList, BuddyRotationCharDB = {}, nil
    C_AddOns = {IsAddOnLoaded = function(name) return name == "NoRushFlow" end}
    assert(loadfile("Initialize.lua"))("BuddyRotation", buddy)
    handler(frame, "ADDON_LOADED", "BuddyRotation")
    assert(not SlashCmdList.BUDDYROTATION)
    handler(frame, "PLAYER_LOGIN")
    assert(starts == before and not SlashCmdList.BUDDYROTATION)
    C_AddOns = nil
end

-- A default already handed over by NoRushFlow does not take over the slot.
BuddyRotationCharDB = {rotations = {{key = "BuddyRot1", preset = "damage"},
    {key = "NRFRot3", preset = "damage", presetSig = "x"}}}
login(nil)
assert(buddy.char.rotations[1].preset == "damage")
assert(not buddy.char.rotations[2].preset and not buddy.char.rotations[2].presetSig)

-- Both clients load every TOC file; the rotation starts under BuddyRotation names only.
local function files()
    local list = {}
    for line in io.lines("BuddyRotation.toc") do
        if line ~= "" and line:sub(1, 1) ~= "#" then list[#list + 1] = (line:gsub("\\", "/")) end
    end
    return list
end
for _, interface in ipairs({16001, 120107, 120200}) do
    function GetBuildInfo() return "", "", "", interface end
    local now, displayed = 0, 0
    local onError = function() displayed = displayed + 1 end
    UIErrorsFrame = {
        IsForbidden = function() return false end,
        IsProtected = function() return false end,
        GetScript = function() return onError end,
        SetScript = function(_, _, callback) onError = callback end,
    }
    function frame:RegisterUnitEvent() end
    function GetLocale() return "deDE" end
    function GetTime() return now end
    function InCombatLockdown() return false end
    function UnitClass() return "Mage", "MAGE" end
    function GetSpecialization() return 1 end
    function GetSpecializationInfo() return 62 end
    SlashCmdList, BuddyRotationCharDB, ForeverbuddyCharDB = {}, nil, nil
    local ns = {}
    for _, file in ipairs(files()) do
        if file ~= "Initialize.lua" then assert(loadfile(file))("BuddyRotation", ns) end
    end
    assert(ns.Style and ns.AuroraMenu(ns.Style) and ns.RotationPresets[ns.client])
    ns.char, ns.StartRotationPresets = {}, nil
    assert(ns.nativeSkin and ns.NativeMenu)
    local menu = ns.NativeMenu(ns.Style)
    assert(menu ~= ns.Style and menu.rotationTitle == "BuddyRotation", "standalone editor must use Blizzard controls")
    assert(not ns.ForeverColors and not ns.CreateForeverStyle, "shared style factory leaked into the addon")
    local font
    ns.Style.Font({SetFont = function(_, path) font = path; return true end}, "body")
    assert(font == "Interface\\AddOns\\BuddyRotation\\Media\\Inter-SemiBold.ttf", font)
    ns.InitializeRotation()
    assert(SLASH_BUDDYROTATION1 == "/buddyrotation" and SlashCmdList.BUDDYROTATION)
    assert(not SlashCmdList.NRFROTATION and not SLASH_NRFROTATION1)
    local opened = 0
    PlayerSpellsUtil = {OpenToSpellBookTab = function() opened = opened + 1 end}
    SlashCmdList.BUDDYROTATION("")
    assert(opened == 1, "/buddyrotation must open the spellbook")
    PlayerSpellsUtil = nil
    SlashCmdList.BUDDYROTATIONQUIET()
    onError(UIErrorsFrame, "UI_ERROR_MESSAGE", 1, "Nicht genug Energie")
    onError(UIErrorsFrame, "UI_INFO_MESSAGE", 2, "Info")
    now = .3
    onError(UIErrorsFrame, "UI_ERROR_MESSAGE", 1, "Nicht genug Energie")
    assert(displayed == 2)
end
print("startup ok")
