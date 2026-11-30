local _, Buddy = ...
local _, _, _, interface = GetBuildInfo()
if type(interface) ~= "number" then return end
if interface >= 16000 and interface < 20000 then
    Buddy.client = "Forever"
elseif interface >= 120000 then
    Buddy.client = "Retail"
end
-- The standalone add-on uses the standard Blizzard look on both clients.
Buddy.nativeSkin = true
