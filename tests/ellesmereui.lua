local calls = {}
local function note(text) calls[#calls + 1] = text end
local function widget(name, kind, template)
    local w = {name = name}
    function w:IsObjectType(t) return t == kind or (t == "Button" and kind == "CheckButton") end
    function w:GetChildren() return unpack(self.children or {}) end
    function w:GetRegions() return unpack(self.regions or {}) end
    function w:StripTextures() end
    function w:SetTemplate() note("elv " .. name) end
    if template then w.Left, w.Middle = {}, {} end
    return w
end
local window = widget("window", "Frame")
local slot = widget("drag", "Button")
slot.iconSlot, slot.icon = true, {}
slot.rim = {SetAlpha = function(_, value) slot.rimAlpha = value end}
window.closeButton = widget("close", "Button")
window.regions = {widget("title", "FontString"), widget("art", "Texture")}
window.children = {window.closeButton, widget("save", "Button", true), widget("search", "EditBox"),
    widget("box", "Frame"), widget("icon", "Button")}
local row = widget("row", "Frame")
row.children = {widget("mo", "CheckButton")}

local function load()
    local ns = {}
    assert(loadfile("ElvUI.lua"))("BuddyRotation", ns)
    assert(loadfile("EllesmereUI.lua"))("BuddyRotation", ns)
    return ns
end

local ns = load()
ns.skinHook(window, "window")
assert(#calls == 0, "without either UI nothing changes")

local apply, name
EllesmereUI = {RegisterSkin = function(n, fn) name, apply = n, fn end}
ns = load()
assert(name == "BuddyRotation" and apply)
ns.skinHook(widget("tab", "Button"), "tab")
assert(#calls == 0, "nothing before the callback, and nothing at all while skinning is off")
local S = {}
for _, method in ipairs({"Shell", "Panel", "FadeRegions", "Button", "CloseButton", "EditBox", "Checkbox", "Font"}) do
    S[method] = function(w)
        note(method .. " " .. w.name)
        -- Shell adds a frame of its own, which must not be treated as a list box.
        if method == "Shell" then window.children[#window.children + 1] = widget("border", "Frame") end
    end
end
apply(S)
assert(table.concat(calls, ", ") == "Button tab", table.concat(calls, ", "))
calls = {}
ns.skinHook(window, "window")
ns.skinHook(row, "row")
local got = table.concat(calls, ", ")
assert(got == "Shell window, Font title, CloseButton close, Button save, EditBox search, "
    .. "FadeRegions box, Panel box, Checkbox mo", got)

S.SquareIcon = function(_, parent) note("SquareIcon " .. parent.name) end
calls = {}
ns.skinHook({GetChildren = function() return slot end}, "row")
assert(table.concat(calls, ", ") == "SquareIcon drag" and slot.rimAlpha == 0, table.concat(calls, ", "))

-- ElvUI has priority when both are loaded.
ElvUI = {{Initialized = true, private = {}, GetModule = function() return {} end}}
ns = load()
calls = {}
apply(S)
window.children = {}
ns.skinHook(window, "window")
assert(table.concat(calls, ", ") == "elv window", table.concat(calls, ", "))
print("ellesmereui ok")
