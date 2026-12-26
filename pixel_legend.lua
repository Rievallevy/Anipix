local legend = {}
local cache = {}

local function build_frame(char_def, frame_idx)
    local key = char_def.id .. "_f" .. tostring(frame_idx)
    if cache[key] then return cache[key] end

    local canvas = love.graphics.newCanvas(32, 32)
    canvas:setFilter("nearest", "nearest")

    love.graphics.push("all")
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)

    local p = char_def.palette
    local bob = (frame_idx == 2) and -1 or 0
    local sway = (frame_idx == 2) and 1 or 0

    -- Bayangan tanah
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.ellipse("fill", 16, 29, 9, 2.5)

    -- Outline + badan (silhouette anime chibi-legend)
    love.graphics.setColor(p.outline)
    love.graphics.rectangle("fill", 10 + sway, 17 + bob, 12, 10, 2)
    love.graphics.rectangle("fill", 8, 5 + bob, 16, 13, 3)

    -- Jubah / cape sesuai archetype
    love.graphics.setColor(p.primary)
    if char_def.archetype == "katana" or char_def.archetype == "dagger" then
        love.graphics.polygon("fill", 10 + sway, 18 + bob, 22 + sway, 18 + bob, 25, 28, 7, 28)
    else
        love.graphics.polygon("fill", 9 + sway, 18 + bob, 23 + sway, 18 + bob, 26, 29, 6, 29)
    end

    -- Kepala & rambut aksen
    love.graphics.setColor(p.primary)
    love.graphics.rectangle("fill", 9, 6 + bob, 14, 11, 2)
    love.graphics.setColor(p.accent)
    love.graphics.polygon("fill", 9, 9 + bob, 16, 3 + bob, 23, 9 + bob, 20, 12 + bob, 12, 12 + bob)

    -- Mata khas anime pixel
    love.graphics.setColor(p.eye)
    love.graphics.rectangle("fill", 12, 12 + bob, 2, 2)
    love.graphics.rectangle("fill", 18, 12 + bob, 2, 2)

    -- Senjata / aksesoris sisi kanan
    love.graphics.setColor(p.accent)
    if char_def.archetype == "katana" then
        love.graphics.rectangle("fill", 23, 10 + bob, 2, 17)
    elseif char_def.archetype == "blade" then
        love.graphics.polygon("fill", 24, 6 + bob, 28, 15 + bob, 24, 25 + bob, 22, 15 + bob)
    elseif char_def.archetype == "staff" then
        love.graphics.rectangle("fill", 25, 8 + bob, 2, 20)
        love.graphics.circle("fill", 26, 7 + bob, 3)
    elseif char_def.archetype == "gauntlet" then
        love.graphics.rectangle("fill", 22, 18 + bob, 6, 7, 1)
    elseif char_def.archetype == "dagger" then
        love.graphics.polygon("fill", 23, 16 + bob, 30, 19 + bob, 23, 22 + bob)
    else
        love.graphics.rectangle("fill", 22, 15 + bob, 7, 9, 1)
    end

    love.graphics.pop()
    cache[key] = canvas
    return canvas
end

function legend.draw(char_def, x, y, scale, t, attacking)
    scale = scale or 2.5
    local frame_idx = (math.floor((t or 0) * 6) % 2) + 1
    local canvas = build_frame(char_def, frame_idx)

    if attacking then
        love.graphics.setColor(char_def.palette.trail[1], char_def.palette.trail[2], char_def.palette.trail[3], 0.45)
        love.graphics.draw(canvas, x - 12, y, 0, scale, scale, 16, 16)
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(canvas, x, y, 0, scale, scale, 16, 16)
end

return legend
