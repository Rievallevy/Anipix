local waves = {}

waves.archetypes = {
    { id = "shade_wisp", name = "Shade Wisp", hp = 70, atk = 11, def = 3, color = { 0.35, 0.25, 0.65 } },
    { id = "iron_golem", name = "Iron Golem", hp = 125, atk = 15, def = 9, color = { 0.55, 0.42, 0.36 } },
    { id = "rift_stalker", name = "Rift Stalker", hp = 95, atk = 18, def = 5, color = { 0.78, 0.24, 0.52 } },
}

waves.bosses = {
    { id = "eclipse_warden", name = "Eclipse Warden", hp = 320, atk = 26, def = 14, color = { 0.62, 0.14, 0.88 } },
    { id = "astral_colossus", name = "Astral Colossus", hp = 480, atk = 34, def = 20, color = { 0.95, 0.52, 0.18 } },
}

function waves.build_wave(wave_num)
    wave_num = math.max(1, tonumber(wave_num) or 1)
    local is_boss = (wave_num % 5 == 0)
    local scale = 1 + (wave_num - 1) * 0.16
    local list = {}

    if is_boss then
        local boss = waves.bosses[((math.floor(wave_num / 5) - 1) % #waves.bosses) + 1]
        list[#list + 1] = {
            id = boss.id,
            name = boss.name,
            is_boss = true,
            max_hp = math.floor(boss.hp * scale),
            hp = math.floor(boss.hp * scale),
            atk = math.floor(boss.atk * (1 + (wave_num - 1) * 0.10)),
            def = math.floor(boss.def * (1 + (wave_num - 1) * 0.08)),
            color = boss.color,
        }
    else
        local count = math.min(4, 2 + math.floor(wave_num / 3))
        for i = 1, count do
            local base = waves.archetypes[((wave_num + i) % #waves.archetypes) + 1]
            list[#list + 1] = {
                id = base.id,
                name = base.name,
                is_boss = false,
                max_hp = math.floor(base.hp * scale),
                hp = math.floor(base.hp * scale),
                atk = math.floor(base.atk * (1 + (wave_num - 1) * 0.09)),
                def = math.floor(base.def * (1 + (wave_num - 1) * 0.07)),
                color = base.color,
            }
        end
    end

    return list, is_boss
end

return waves
