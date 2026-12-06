-- Generated from NoRushFlow/Shared/Locales/Inline.lua by tools/sync.py. Edit the original.
local _, Buddy = ...
-- Texts written directly in the code are German with an English fallback: tr("deutsch", "english").
-- Other locales add their translation, keyed by the German text, in Inline_<locale>.lua. A missing
-- entry falls back to the English text.
Buddy.InlineL = Buddy.InlineL or {}
function Buddy.Inline(german, english)
    return Buddy.InlineL[german] or english
end
