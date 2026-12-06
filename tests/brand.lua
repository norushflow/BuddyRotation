-- Brand values: BuddyRotation keeps its own names while macros of the old brand stay readable.
local Buddy = {}
assert(loadfile("RotationBrand.lua"))("BuddyRotation", Buddy)
local brand = Buddy.RotationBrand
assert(brand.name == "BuddyRotation" and brand.title == "BuddyRotation")
assert(brand.keyPrefix == "BuddyRot" and brand.deleteDialog == "BUDDYROTATION_DELETE")
assert(brand.slash == "BUDDYROTATION" and #brand.aliases == 1 and brand.aliases[1] == "/buddyrotation")

-- Same keys as NoRushFlow, so neither configuration lacks a value (sync.py checks this too).
local file = io.open("../NoRushFlow/Shared/Modules/NRFRotationBrand.lua")
if file then
    local source = file:read("*a")
    file:close()
    local other
    local project = { Register = function(_, _, fn) other = fn end }
    assert(loadstring or load)(source, "brand", "t")("NoRushFlow", project)
    local NRF = {}
    other("NoRushFlow", NRF)
    for key in pairs(NRF.RotationBrand) do assert(brand[key] ~= nil, "missing brand value " .. key) end
    for key in pairs(brand) do assert(NRF.RotationBrand[key] ~= nil, "extra brand value " .. key) end
    assert(NRF.RotationBrand.keyPrefix == "NRFRot" and NRF.RotationBrand.slash == "NRFROTATION")
end

-- Macros of both brands are recognized by the compiler.
local Compiler = {}
assert(loadfile("RotationCompiler.lua"))("BuddyRotation", Compiler)
assert(Compiler.RotationCompiler.IsAddonMacro("NRFRot3") and Compiler.RotationCompiler.IsAddonMacro("BuddyRot3"))
print("brand: ok")
