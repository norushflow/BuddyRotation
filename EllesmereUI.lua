local _, Buddy = ...

-- With EllesmereUI the rotation window uses its public skinning API (SKINNING_API.md). EllesmereUI
-- only calls back while third-party skinning is on for BuddyRotation. ElvUI has priority.
local S
local waiting = {}
local elvuiHook = Buddy.skinHook

-- One failing widget must not keep the others unskinned.
local function call(method, ...)
    if S[method] then pcall(S[method], ...) end
end

local function fonts(frame)
    if not frame.GetRegions then return end
    for _, region in ipairs({frame:GetRegions()}) do
        if region:IsObjectType("FontString") then call("Font", region) end
    end
end

local function widget(child, window)
    if child == window.closeButton then
        call("CloseButton", child)
    elseif child.iconSlot then
        if S.SquareIcon and pcall(S.SquareIcon, child.icon, child) then child.rim:SetAlpha(0) end
    elseif child:IsObjectType("CheckButton") then
        call("Checkbox", child)
    elseif child:IsObjectType("EditBox") then
        call("EditBox", child, {padInput = true})
        fonts(child)
    elseif child:IsObjectType("Button") then
        -- Only panel buttons; list rows and the arrow icons keep their own textures.
        if child.Left and child.Middle then call("Button", child) end
    else
        return false
    end
    return true
end

local function skin(frame, kind)
    if kind == "tab" then return call("Button", frame) end
    -- Read the children first: skinning the window adds frames of its own.
    local children = {frame:GetChildren()}
    if kind == "window" then call("Shell", frame) end
    fonts(frame)
    for _, child in ipairs(children) do
        if not widget(child, frame) and kind == "window" then
            -- The plain frames directly in the window are its list boxes.
            call("FadeRegions", child)
            call("Panel", child, {inset = true})
            fonts(child)
        end
    end
end

function Buddy.skinHook(frame, kind)
    if Buddy.elvuiSkins and Buddy.elvuiSkins() then return elvuiHook(frame, kind) end
    if S then
        skin(frame, kind)
    else
        waiting[#waiting + 1] = {frame, kind}
    end
end

local eui = EllesmereUI
if type(eui) == "table" and eui.RegisterSkin then
    eui.RegisterSkin("BuddyRotation", function(facade)
        if Buddy.elvuiSkins and Buddy.elvuiSkins() then return end
        S = facade
        for _, entry in ipairs(waiting) do skin(entry[1], entry[2]) end
        waiting = {}
    end)
end
