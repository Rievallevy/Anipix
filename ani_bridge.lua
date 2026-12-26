local bridge = {}

local function req(name)
    local ok, mod = pcall(require, name)
    return ok and mod or nil
end

bridge.save_data   = req("save_data")
bridge.roster      = req("roster_chars")
bridge.legend      = req("pixel_legend")
bridge.gacha       = req("gacha_system")
bridge.fx          = req("combat_fx")
bridge.progression = req("progression")
bridge.ui          = req("ui_legend")
bridge.waves       = req("enemy_waves")

bridge.state = {
    pity_sr = 0,
    pity_ssr = 0,
    total_pulls = 0,
    shards = { kuro = 0 },
    unlocked = { kuro = true },
    last_pull = nil,
    wave_preview = {},
    is_boss_wave = false,
}

function bridge.refresh_wave(wave_num)
    if bridge.waves and bridge.waves.build_wave then
        local list, is_boss = bridge.waves.build_wave(wave_num)
        bridge.state.wave_preview = list or {}
        bridge.state.is_boss_wave = not not is_boss
    end
end

function bridge.update(dt)
    if bridge.fx and bridge.fx.update then pcall(bridge.fx.update, dt or 0) end
end

function bridge.draw_hud(w, h, t)
    local x = math.max(12, (w or 800) - 235)
    local y = 12
    if bridge.ui and bridge.ui.draw_pity_bar then
        pcall(bridge.ui.draw_pity_bar, x, y, 220, 18, bridge.state.pity_ssr, 40)
    end
    if bridge.legend and bridge.roster and bridge.roster.list then
        local kuro = bridge.roster.by_id and bridge.roster.by_id("kuro") or bridge.roster.list[1]
        if kuro then pcall(bridge.legend.draw, kuro, x + 28, y + 52, 1.8, t or 0, false) end
    end
    if bridge.ui and bridge.ui.draw_pull_banner and bridge.state.last_pull then
        pcall(bridge.ui.draw_pull_banner, x - 40, (h or 450) - 52, 260, bridge.state.last_pull)
    end
    if bridge.fx and bridge.fx.draw then pcall(bridge.fx.draw) end
end

return bridge
