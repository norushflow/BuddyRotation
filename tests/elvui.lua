local ns = {}
assert(loadfile("ElvUI.lua"))("BuddyRotation", ns)

local calls = {}
local function note(name) calls[#calls + 1] = name end
local function widget(name, kind, template)
    local w = {name = name}
    function w:IsObjectType(t) return t == kind or (t == "Button" and kind == "CheckButton") end
    function w:StripTextures() note("strip " .. name) end
    function w:SetTemplate() note("plate " .. name) end
    function w:GetChildren() return unpack(self.children or {}) end
    if template then w.Left, w.Middle = {}, {} end
    return w
end
local window = widget("window", "Frame")
local slot = widget("drag", "Button")
slot.iconSlot, slot.icon = true, {}
slot.rim = {SetAlpha = function(_, value) slot.rimAlpha = value end}
window.closeButton = widget("close", "Button")
window.children = {window.closeButton, widget("save", "Button", true), widget("search", "EditBox"),
    widget("box", "Frame"), widget("icon", "Button")}
local row = widget("row", "Frame")
row.children = {widget("mo", "CheckButton"), widget("count", "Button", true)}

local function run()
    calls = {}
    ns.skinHook(window, "window")
    ns.skinHook(row, "row")
    ns.skinHook(widget("tab", "Button"), "tab")
    return table.concat(calls, ", ")
end

assert(run() == "", "without ElvUI nothing changes")
local S = {}
for _, method in ipairs({"HandleButton", "HandleCloseButton", "HandleCheckBox", "HandleEditBox"}) do
    S[method] = function(_, w) note(method:sub(7) .. " " .. w.name) end
end
local E = {Initialized = true, private = {skins = {blizzard = {enable = false}}}, GetModule = function() return S end}
ElvUI = {E}
assert(run() == "", "the Blizzard Skins option is respected")
E.private.skins.blizzard.enable = true
local got = run()
assert(got == "strip window, plate window, CloseButton close, Button save, EditBox search, strip box, "
    .. "plate box, CheckBox mo, Button count, Button tab", got)
-- Before ElvUI has initialized nothing is touched; it follows once ElvUI is ready.
local onEvent, listening
function CreateFrame()
    return {RegisterEvent = function() listening = true end, UnregisterAllEvents = function() listening = false end,
        SetScript = function(_, _, fn) onEvent = fn end}
end
E.Initialized = nil
calls = {}
ns.skinHook(widget("early", "Button"), "tab")
assert(#calls == 0 and listening, "waits for ElvUI")
E.Initialized = true
onEvent({UnregisterAllEvents = function() listening = false end})
assert(table.concat(calls, ", ") == "Button early" and not listening, table.concat(calls, ", "))

slot.SetTemplate = function() note("plate drag") end
calls = {}
ns.skinHook({GetChildren = function() return slot end}, "row")
assert(table.concat(calls, ", ") == "plate drag" and slot.rimAlpha == 0, "the drag icon gets the ElvUI frame")

S.HandleCloseButton = function() error("changed API") end
assert(run():find("Button save"), "one failing handler does not stop the rest")
print("elvui ok")
