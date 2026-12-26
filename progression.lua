local prog = {}

function prog.upgrade_cost(level)
    level = math.max(1, tonumber(level) or 1)
    return math.floor(120 * (1.28 ^ (level - 1)))
end

function prog.shard_bonus(shards)
    shards = math.max(0, tonumber(shards) or 0)
    local star = math.min(5, math.floor(shards / 10))
    return {
        star = star,
        atk_mult = 1 + star * 0.08,
        hp_mult = 1 + star * 0.10,
        def_mult = 1 + star * 0.06,
    }
end

function prog.apply_char_scaling(char_def, level, shards)
    local base = (char_def and char_def.stats) or { hp = 100, atk = 20, def = 10, spd = 10 }
    level = math.max(1, tonumber(level) or 1)
    local b = prog.shard_bonus(shards)
    local lv_mult = 1 + (level - 1) * 0.12

    return {
        max_hp = math.floor(base.hp * lv_mult * b.hp_mult),
        atk = math.floor(base.atk * lv_mult * b.atk_mult),
        def = math.floor(base.def * lv_mult * b.def_mult),
        spd = base.spd,
        star = b.star,
    }
end

function prog.build_save_payload(state)
    state = type(state) == "table" and state or {}
    return {
        yen = type(state.yen) == "number" and state.yen or 0,
        wave = type(state.wave) == "number" and state.wave or 1,
        sqlv = type(state.sqlv) == "number" and state.sqlv or 1,
        pity_sr = type(state.pity_sr) == "number" and state.pity_sr or 0,
        pity_ssr = type(state.pity_ssr) == "number" and state.pity_ssr or 0,
        total_pulls = type(state.total_pulls) == "number" and state.total_pulls or 0,
        shards = type(state.shards) == "table" and state.shards or {},
        roster_unlocked = type(state.roster_unlocked) == "table" and state.roster_unlocked or { kuro = true },
    }
end

return prog
