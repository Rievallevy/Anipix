local ui = {}

local RARITY_COLORS = {
    SSR = { 1.00, 0.84, 0.25, 1.00 },
    SR  = { 0.78, 0.50, 1.00, 1.00 },
    R   = { 0.42, 0.88, 1.00, 1.00 },
}

function ui.rarity_color(rarity)
    return RARITY_COLORS[rarity] or { 0.85, 0.90, 0.98, 1.00 }
end

function ui.draw_pity_bar(x, y, w, h, pity_ssr, cap_ssr)
    cap_ssr = cap_ssr or 40
    local ratio = math.max(0, math.min(1, (pity_ssr or 0) / cap_ssr))

    love.graphics.push("all")
    love.graphics.setColor(0.08, 0.10, 0.18, 0.85)
    love.graphics.rectangle("fill", x, y, w, h, 4)

    love.graphics.setColor(1.00, 0.78, 0.22, 0.95)
    love.graphics.rectangle("fill", x, y, w * ratio, h, 4)

    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.print(string.format("SSR Pity %d/%d", pity_ssr or 0, cap_ssr), x + 6, y + 1)
    love.graphics.pop()
end

function ui.draw_pull_banner(x, y, w, entry)
    if type(entry) ~= "table" then return end
    local col = ui.rarity_color(entry.rarity)

    love.graphics.push("all")
    love.graphics.setColor(0.06, 0.08, 0.16, 0.88)
    love.graphics.rectangle("fill", x, y, w, 34, 5)

    love.graphics.setColor(col)
    love.graphics.rectangle("line", x, y, w, 34, 5)
    love.graphics.print(
        string.format("[%s] %s (+%d shard)%s",
            entry.rarity or "R",
            entry.name or "Unit",
            entry.shards or 0,
            entry.pity and " PITY!" or ""
        ),
        x + 10,
        y + 9
    )
    love.graphics.pop()
end

return ui
