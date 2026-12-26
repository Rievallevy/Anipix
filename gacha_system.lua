local gacha = {}

gacha.DEFAULT_STATE = {
    pity_sr = 0,
    pity_ssr = 0,
    total_pulls = 0,
    shards = {},
    history = {},
}

local function ensure_state(state)
    state = type(state) == "table" and state or {}
    state.pity_sr = type(state.pity_sr) == "number" and state.pity_sr or 0
    state.pity_ssr = type(state.pity_ssr) == "number" and state.pity_ssr or 0
    state.total_pulls = type(state.total_pulls) == "number" and state.total_pulls or 0
    state.shards = type(state.shards) == "table" and state.shards or {}
    state.history = type(state.history) == "table" and state.history or {}
    return state
end

local function pick_from(pool, fallback)
    if type(pool) == "table" and #pool > 0 then
        return pool[math.random(#pool)]
    end
    return fallback
end

function gacha.pull_one(roster_mod, state)
    state = ensure_state(state)
    state.pity_sr = state.pity_sr + 1
    state.pity_ssr = state.pity_ssr + 1
    state.total_pulls = state.total_pulls + 1

    local list = (roster_mod and roster_mod.list) or {}
    local ssr_pool, sr_pool, r_pool = {}, {}, {}
    for _, c in ipairs(list) do
        if c.rarity == "SSR" then
            ssr_pool[#ssr_pool + 1] = c
        elseif c.rarity == "SR" then
            sr_pool[#sr_pool + 1] = c
        else
            r_pool[#r_pool + 1] = c
        end
    end

    local chosen
    local is_pity = false

    if state.pity_ssr >= 40 then
        chosen = pick_from(ssr_pool, list[1])
        state.pity_ssr = 0
        state.pity_sr = 0
        is_pity = true
    elseif state.pity_sr >= 10 then
        chosen = pick_from(sr_pool, list[1])
        state.pity_sr = 0
        is_pity = true
    else
        local roll = math.random()
        if roll < 0.06 and #ssr_pool > 0 then
            chosen = pick_from(ssr_pool, list[1])
            state.pity_ssr = 0
            state.pity_sr = 0
        elseif roll < 0.34 and #sr_pool > 0 then
            chosen = pick_from(sr_pool, list[1])
            state.pity_sr = 0
        else
            chosen = pick_from(r_pool, list[1])
        end
    end

    local char_id = (chosen and chosen.id) or "kuro"
    local shard_gain = (chosen and chosen.rarity == "SSR") and 15 or ((chosen and chosen.rarity == "SR") and 8 or 4)
    state.shards[char_id] = (state.shards[char_id] or 0) + shard_gain

    local entry = {
        id = char_id,
        name = (chosen and chosen.name) or "Kuro",
        rarity = (chosen and chosen.rarity) or "SR",
        shards = shard_gain,
        pity = is_pity,
    }
    table.insert(state.history, 1, entry)
    while #state.history > 20 do
        table.remove(state.history)
    end

    return entry, state
end

function gacha.pull_multi(roster_mod, state, count)
    count = math.max(1, math.min(20, tonumber(count) or 10))
    local results = {}
    for i = 1, count do
        local item
        item, state = gacha.pull_one(roster_mod, state)
        results[i] = item
    end
    return results, state
end

return gacha
