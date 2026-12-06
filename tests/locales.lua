-- Every Locales/Inline_<locale>.lua must fill Buddy.InlineL with the same keys as Inline_enUS.lua.
local function load(path, locale)
    local chunk = assert(loadfile(path))
    local buddy = {}
    local env = setmetatable({ GetLocale = function() return locale end }, { __index = _G })
    if setfenv then setfenv(chunk, env) end
    assert(loadfile("Locales/Inline.lua"))("BuddyRotation", buddy)
    chunk("BuddyRotation", buddy)
    return buddy
end

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local english = load("Locales/Inline_enUS.lua", "enUS")
local expected = count(english.InlineL)
assert(expected > 100, "Inline_enUS.lua too small")

local checked = 0
for line in io.lines("BuddyRotation.toc") do
    local locale = line:match("^Locales\\Inline_(%a%a%a%a)%.lua")
    if locale and locale ~= "enUS" then
        local buddy = load("Locales/Inline_" .. locale .. ".lua", locale)
        assert(count(buddy.InlineL) == expected, locale .. ": entry count differs")
        for key in pairs(buddy.InlineL) do
            assert(english.InlineL[key], locale .. ": unknown key " .. key)
        end
        assert(buddy.Inline("zzz", "fallback") == "fallback")
        checked = checked + 1
    end
end
assert(checked >= 8, "locale files missing from TOC")
print("locales ok (" .. checked .. " files)")
