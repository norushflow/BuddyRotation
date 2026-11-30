local _, Buddy = ...

-- With ElvUI the rotation window takes over its look. Without it, or with ElvUI's "Blizzard Skins"
-- option off, the standard Blizzard look stays.
-- The engine, if ElvUI is there and wants to skin. Its settings exist early.
local function engine()
    local ui = ElvUI
    local E = type(ui) == "table" and ui[1]
    if type(E) ~= "table" or type(E.private) ~= "table" then return end
    local skins = E.private.skins
    local blizzard = skins and skins.blizzard
    if blizzard and blizzard.enable == false then return end
    return E
end

-- One failing widget must not keep the others unskinned.
local function handle(S, method, widget)
    if S[method] then pcall(S[method], S, widget) end
end

local function plate(frame)
    if not (frame.StripTextures and frame.SetTemplate) then return end
    pcall(frame.StripTextures, frame)
    pcall(frame.SetTemplate, frame, "Transparent")
end

local function widget(S, child, window)
    if child == window.closeButton then
        handle(S, "HandleCloseButton", child)
    elseif child.iconSlot then
        if child.SetTemplate and pcall(child.SetTemplate, child) then child.rim:SetAlpha(0) end
    elseif child:IsObjectType("CheckButton") then
        handle(S, "HandleCheckBox", child)
    elseif child:IsObjectType("EditBox") then
        handle(S, "HandleEditBox", child)
    elseif child:IsObjectType("Button") then
        -- Only panel buttons; list rows and the arrow icons keep their own textures.
        if child.Left and child.Middle then handle(S, "HandleButton", child) end
    else
        return false
    end
    return true
end

-- EllesmereUI.lua steps back while ElvUI skins.
function Buddy.elvuiSkins()
    return engine() ~= nil
end

local function skin(S, frame, kind)
    if kind == "tab" then return handle(S, "HandleButton", frame) end
    -- Read the children first: skinning the window may add frames of its own.
    local children = {frame:GetChildren()}
    if kind == "window" then plate(frame) end
    for _, child in ipairs(children) do
        -- The plain frames directly in the window are its list boxes.
        if not widget(S, child, frame) and kind == "window" then plate(child) end
    end
end

-- ElvUI adds SetTemplate and its other frame methods only in E:Initialize at login. Skinning
-- earlier would clear a button's textures and then fail, so earlier parts wait.
local waiting, watcher = {}, nil
local function flush()
    local E = engine()
    if not (E and E.Initialized) then return false end
    local S = E.GetModule and E:GetModule("Skins", true)
    if not S then return false end
    local queued = waiting
    waiting = {}
    for _, entry in ipairs(queued) do skin(S, entry[1], entry[2]) end
    return true
end

function Buddy.skinHook(frame, kind)
    if not engine() then return end
    waiting[#waiting + 1] = {frame, kind}
    if flush() or watcher then return end
    watcher = CreateFrame("Frame")
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:SetScript("OnEvent", function(self)
        if flush() then self:UnregisterAllEvents() end
    end)
end
