local addon, Buddy = ...
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, entry in pairs(value) do result[key] = copy(entry) end
    return result
end

-- Only one sequence per default slot follows the templates; the first one in the list wins.
local function unlinkDuplicateDefaults(rotations)
    local slots = {}
    for _, record in ipairs(rotations) do
        if record.preset then
            if slots[record.preset] then
                record.preset, record.presetSig, record.presetCustom = nil, nil, nil
            else
                slots[record.preset] = true
            end
        end
    end
end

-- NoRushFlow leaves its rotation dormant while this addon runs. Take over its saved sequences once
-- per macro key so their action-bar macros keep working. Its saved data is only read.
local function importNoRushFlow(db)
    local source = NoRushFlowCharDB
    source = type(source) == "table" and source[Buddy.client]
    source = type(source) == "table" and source.buddy
    if type(source) ~= "table" or type(source.rotations) ~= "table" then return end
    local known = {}
    for _, record in ipairs(db.rotations) do known[record.key] = true end
    db.importedKeys = db.importedKeys or {}
    if source.rotationPresetsOff and not db.noRushFlowChecked then db.rotationPresetsOff = true end
    db.noRushFlowChecked = true
    for _, record in ipairs(source.rotations) do
        local key = record.key
        if key and not known[key] and not db.importedKeys[key] then
            db.rotations[#db.rotations + 1] = copy(record)
            db.rotationsMigrated = nil
            known[key] = true
        end
        if key then db.importedKeys[key] = true end
    end
    db.rotationSerial = math.max(db.rotationSerial or 0, source.rotationSerial or 0)
end

-- NoRushFlow now keeps its sequences per class and spec in its account data. Copy those once
-- per macro key into this add-on's store; NoRushFlow's data is only read.
local function importNoRushFlowStore(account)
    local source = NoRushFlowDB
    source = type(source) == "table" and source[Buddy.client]
    source = type(source) == "table" and type(source.buddy) == "table" and source.buddy.rotationStore
    if type(source) ~= "table" or type(account) ~= "table" then return end
    account.rotationStore = type(account.rotationStore) == "table" and account.rotationStore or {}
    account.importedKeys = account.importedKeys or {}
    for class, data in pairs(source) do
        if type(data) == "table" and type(data.specs) == "table" then
            local target = account.rotationStore[class]
            if type(target) ~= "table" then
                target = {serial = 0, specs = {}}
                account.rotationStore[class] = target
            end
            target.specs = type(target.specs) == "table" and target.specs or {}
            local used = {}
            for _, list in pairs(target.specs) do
                for _, record in ipairs(list) do used[record.key or ""] = true end
            end
            for spec, list in pairs(data.specs) do
                target.specs[spec] = type(target.specs[spec]) == "table" and target.specs[spec] or {}
                for _, record in ipairs(type(list) == "table" and list or {}) do
                    local key = record.key
                    if key and not used[key] and not account.importedKeys[class .. spec .. key] then
                        target.specs[spec][#target.specs[spec] + 1] = copy(record)
                        used[key] = true
                    end
                    if key then account.importedKeys[class .. spec .. key] = true end
                end
            end
            target.serial = math.max(target.serial or 0, data.serial or 0)
        end
    end
end

local claim
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addon then return end
        self:UnregisterEvent(event)
        local db = BuddyRotationCharDB or {}
        BuddyRotationCharDB = db
        Buddy.char = db
        BuddyRotationDB = type(BuddyRotationDB) == "table" and BuddyRotationDB or {}
        Buddy.db = BuddyRotationDB
        db.rotations = db.rotations or {}
        -- NoRushFlow on Retail only checks this slot, so claim it before any login handler runs.
        -- Forever stays unclaimed: NoRushFlow checks for this addon there, older ForeverBuddy may own it.
        if Buddy.client == "Retail" and not SlashCmdList.BUDDYROTATION then
            claim = function() end
            SlashCmdList.BUDDYROTATION = claim
        end
        local legacy = Buddy.client == "Forever" and ForeverbuddyCharDB
        if legacy then
            if not db.imported then
                local known = {}
                for _, record in ipairs(db.rotations) do known[record.key] = true end
                for _, record in ipairs(legacy.rotations or {}) do
                    if not known[record.key] then
                        db.rotations[#db.rotations + 1] = record
                        known[record.key] = true
                    end
                end
                db.imported = true
            end
            -- Older ForeverBuddy versions still own the editor at PLAYER_LOGIN.
            -- Share the list before they restore their secure buttons.
            legacy.rotations = db.rotations
            db.rotationSerial = math.max(db.rotationSerial or 0, legacy.rotationSerial or 0)
            legacy.rotationSerial = db.rotationSerial
        end
    elseif event == "PLAYER_LOGIN" then
        self:UnregisterEvent(event)
        if claim and SlashCmdList.BUDDYROTATION == claim then SlashCmdList.BUDDYROTATION = nil end
        if SlashCmdList.NRFROTATION or SlashCmdList.BUDDYROTATION then
            if Buddy.client == "Forever" and ForeverbuddyCharDB then
                self:RegisterEvent("PLAYER_LOGOUT")
            end
        elseif Buddy.client then
            importNoRushFlow(Buddy.char)
            importNoRushFlowStore(Buddy.db)
            -- On Forever, NoRushFlow itself may already have appended its sequences.
            unlinkDuplicateDefaults(Buddy.char.rotations)
            Buddy.InitializeRotation()
        end
    elseif event == "PLAYER_LOGOUT" then
        Buddy.char.rotationSerial = ForeverbuddyCharDB.rotationSerial
    end
end)

function BuddyRotation_OnAddonCompartmentClick()
    if SlashCmdList.BUDDYROTATION then SlashCmdList.BUDDYROTATION("") end
end
