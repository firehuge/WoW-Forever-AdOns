local _, ns = ...

ns.ADDON_NAME = "LazyFishing"
ns.ADDON_VERSION = "0.1.0"
ns.FISHING_SPELL_ID = 7620
ns.FISHING_POLE_CLASS_ID = 2
ns.FISHING_POLE_SUBCLASS_ID = 20

ns.SLOT_MAINHAND = INVSLOT_MAINHAND or 16
ns.SLOT_OFFHAND = INVSLOT_OFFHAND or 17
ns.SLOT_RANGED = INVSLOT_RANGED or 18
ns.SLOT_HEAD = INVSLOT_HEAD or 1
ns.SLOT_HANDS = INVSLOT_HAND or 10
ns.SLOT_FEET = INVSLOT_FEET or 8

-- Ranked by fishing skill bonus. Requirements are base Fishing skill / player level.
ns.KNOWN_POLES = {
    { id = 19970, name = "Arcanite Fishing Pole", bonus = 35, reqSkill = 300, reqLevel = 0 },
    { id = 19022, name = "Nat Pagle's Extreme Angler FC-5000", bonus = 25, reqSkill = 100, reqLevel = 0 },
    { id = 6367, name = "Big Iron Fishing Pole", bonus = 20, reqSkill = 100, reqLevel = 25 },
    { id = 285094, name = "Ravaged Fishing Pole", bonus = 15, reqSkill = 50, reqLevel = 20 },
    { id = 6366, name = "Darkwood Fishing Pole", bonus = 15, reqSkill = 50, reqLevel = 15 },
    { id = 6365, name = "Strong Fishing Pole", bonus = 5, reqSkill = 10, reqLevel = 5 },
    { id = 12225, name = "Blump Family Fishing Pole", bonus = 3, reqSkill = 1, reqLevel = 0 },
    { id = 6256, name = "Fishing Pole", bonus = 0, reqSkill = 0, reqLevel = 0 },
}

ns.POLE_BY_ID = {}
for i = 1, #ns.KNOWN_POLES do
    local pole = ns.KNOWN_POLES[i]
    ns.POLE_BY_ID[pole.id] = pole
end

-- Best usable lure is the highest bonus the player has skill for.
-- Duration is used only as a tie-breaker so a 10-minute +75 beats a shorter equal bonus.
ns.KNOWN_LURES = {
    { id = 6533, name = "Aquadynamic Fish Attractor", bonus = 100, reqSkill = 100, duration = 5 },
    { id = 6532, name = "Bright Baubles", bonus = 75, reqSkill = 100, duration = 10 },
    { id = 7307, name = "Flesh Eating Worm", bonus = 75, reqSkill = 100, duration = 10 },
    { id = 6530, name = "Nightcrawlers", bonus = 50, reqSkill = 50, duration = 10 },
    { id = 6811, name = "Aquadynamic Fish Lens", bonus = 50, reqSkill = 50, duration = 10 },
    { id = 6529, name = "Shiny Bauble", bonus = 25, reqSkill = 1, duration = 10 },
    { id = 268880, name = "\"Secret\" Bait", bonus = 25, reqSkill = 1, duration = 10 },
}

ns.LURE_BY_ID = {}
for i = 1, #ns.KNOWN_LURES do
    local lure = ns.KNOWN_LURES[i]
    ns.LURE_BY_ID[lure.id] = lure
end

ns.FISHING_HAT_IDS = {
    [19972] = { bonus = 5, slot = ns.SLOT_HEAD }, -- Lucky Fishing Hat
}

ns.FISHING_BOOT_IDS = {
    [19969] = { bonus = 5, slot = ns.SLOT_FEET }, -- Nat Pagle's Extreme Anglin' Boots
}

ns.FISHING_WEAR_SLOTS = {
    INVTYPE_HEAD = ns.SLOT_HEAD,
    INVTYPE_HAND = ns.SLOT_HANDS,
    INVTYPE_FEET = ns.SLOT_FEET,
}

ns.SAVED_CVARS = {
    "autoLootDefault",
    "SoftTargetInteract",
    "SoftTargetInteractRange",
    "SoftTargetIconGameObject",
    "Sound_SFXVolume",
    "Sound_MusicVolume",
    "Sound_AmbienceVolume",
    "Sound_MasterVolume",
}

ns.CAMPFIRE_SPELL_ID = 818
ns.COOKING_SPELL_ID = 2550
ns.COOKING_SKILL_LINE_FALLBACK = 185

ns.DEFAULTS = {
    fishingMode = false,
    autoLure = true,
    autoLoot = true,
    doubleRightClick = true,
    focusSplashSound = true,
    autoEquipHatBoots = true,
    preferredLureID = nil,
    keybind = "SPACE",
    barPoint = { "CENTER", nil, "CENTER", 0, -180 },
    savedGear = nil,
    savedCVars = nil,
    sessionCatches = 0,
    sessionCatchLog = {},
    caughtFishIDs = {},
    ahPrices = {},
}
