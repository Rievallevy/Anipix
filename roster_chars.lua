local roster = {}

roster.list = {
    {
        id = "kuro",
        name = "Kuro",
        rarity = "SR",
        role = "Vanguard",
        archetype = "katana",
        palette = {
            outline = { 0.07, 0.05, 0.12 },
            primary = { 0.22, 0.16, 0.42 },
            accent  = { 0.78, 0.52, 1.00 },
            eye     = { 1.00, 0.35, 0.55 },
            trail   = { 0.62, 0.34, 1.00 },
        },
        stats = { hp = 135, atk = 28, def = 12, spd = 11 },
        skill = { name = "Shadow Slash", mult = 1.45, sfx = "SLASH", anim = "dash" },
    },
    {
        id = "rie",
        name = "Rie",
        rarity = "SSR",
        role = "Striker",
        archetype = "blade",
        palette = {
            outline = { 0.06, 0.09, 0.18 },
            primary = { 0.14, 0.32, 0.68 },
            accent  = { 0.98, 0.82, 0.32 },
            eye     = { 0.55, 0.95, 1.00 },
            trail   = { 0.35, 0.85, 1.00 },
        },
        stats = { hp = 110, atk = 34, def = 9, spd = 13 },
        skill = { name = "Astral Burst", mult = 1.65, sfx = "BLAST", anim = "pierce" },
    },
    {
        id = "aether",
        name = "Aether",
        rarity = "R",
        role = "Support",
        archetype = "staff",
        palette = {
            outline = { 0.05, 0.12, 0.16 },
            primary = { 0.18, 0.55, 0.62 },
            accent  = { 0.82, 0.98, 1.00 },
            eye     = { 1.00, 0.92, 0.60 },
            trail   = { 0.55, 1.00, 0.92 },
        },
        stats = { hp = 120, atk = 20, def = 14, spd = 10 },
        skill = { name = "Pulse Mend", mult = 1.15, heal = 25, sfx = "SUMMON", anim = "cast" },
    },
    {
        id = "vex",
        name = "Vex",
        rarity = "R",
        role = "Bruiser",
        archetype = "gauntlet",
        palette = {
            outline = { 0.14, 0.05, 0.06 },
            primary = { 0.58, 0.16, 0.20 },
            accent  = { 1.00, 0.52, 0.28 },
            eye     = { 1.00, 0.85, 0.30 },
            trail   = { 1.00, 0.38, 0.18 },
        },
        stats = { hp = 160, atk = 24, def = 16, spd = 8 },
        skill = { name = "Cinder Slam", mult = 1.35, sfx = "BLAST", anim = "slam" },
    },
    {
        id = "nyx",
        name = "Nyx",
        rarity = "SR",
        role = "Assassin",
        archetype = "dagger",
        palette = {
            outline = { 0.10, 0.04, 0.10 },
            primary = { 0.28, 0.10, 0.26 },
            accent  = { 1.00, 0.32, 0.72 },
            eye     = { 1.00, 0.80, 0.95 },
            trail   = { 0.95, 0.20, 0.65 },
        },
        stats = { hp = 102, atk = 32, def = 8, spd = 15 },
        skill = { name = "Umbra Dash", mult = 1.55, sfx = "SLASH", anim = "dash" },
    },
    {
        id = "sol",
        name = "Sol",
        rarity = "SSR",
        role = "Mage",
        archetype = "grimoire",
        palette = {
            outline = { 0.16, 0.07, 0.04 },
            primary = { 0.76, 0.30, 0.12 },
            accent  = { 1.00, 0.88, 0.38 },
            eye     = { 1.00, 0.98, 0.70 },
            trail   = { 1.00, 0.62, 0.18 },
        },
        stats = { hp = 105, atk = 36, def = 8, spd = 12 },
        skill = { name = "Solar Flare", mult = 1.72, sfx = "BLAST", anim = "cast" },
    },
}

function roster.by_id(id)
    for _, c in ipairs(roster.list) do
        if c.id == id then return c end
    end
    return roster.list[1]
end

function roster.roll(pity)
    pity = pity or 0
    if pity >= 20 then
        local pool = { "rie", "sol" }
        return roster.by_id(pool[math.random(#pool)]), true
    end
    local r = math.random()
    if r < 0.12 then
        return roster.by_id((r < 0.06) and "rie" or "sol"), true
    elseif r < 0.44 then
        return roster.by_id((r < 0.28) and "kuro" or "nyx"), false
    elseif r < 0.72 then
        return roster.by_id("aether"), false
    end
    return roster.by_id("vex"), false
end

return roster
