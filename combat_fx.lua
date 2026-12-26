local fx = {}

fx.popups = {}
fx.slashes = {}
fx.shake_timer = 0
fx.shake_mag = 0
fx.hitstop = 0

function fx.add_popup(x, y, text, color)
    fx.popups[#fx.popups + 1] = {
        x = x,
        y = y,
        text = tostring(text),
        color = color or { 1, 0.95, 0.4, 1 },
        t = 0,
        dur = 0.75,
    }
end

function fx.add_slash(x, y, color, dir)
    fx.slashes[#fx.slashes + 1] = {
        x = x,
        y = y,
        color = color or { 0.85, 0.65, 1, 1 },
        dir = dir or 1,
        t = 0,
        dur = 0.22,
    }
end

function fx.trigger_shake(mag, dur)
    fx.shake_mag = math.max(fx.shake_mag, mag or 5)
    fx.shake_timer = math.max(fx.shake_timer, dur or 0.16)
end

function fx.trigger_hitstop(dur)
    fx.hitstop = math.max(fx.hitstop, dur or 0.04)
end

function fx.update(dt)
    if fx.hitstop > 0 then
        fx.hitstop = math.max(0, fx.hitstop - dt)
    end
    if fx.shake_timer > 0 then
        fx.shake_timer = math.max(0, fx.shake_timer - dt)
        if fx.shake_timer == 0 then fx.shake_mag = 0 end
    end

    for i = #fx.popups, 1, -1 do
        local p = fx.popups[i]
        p.t = p.t + dt
        p.y = p.y - 26 * dt
        if p.t >= p.dur then table.remove(fx.popups, i) end
    end

    for i = #fx.slashes, 1, -1 do
        local s = fx.slashes[i]
        s.t = s.t + dt
        if s.t >= s.dur then table.remove(fx.slashes, i) end
    end
end

function fx.apply_shake()
    if fx.shake_timer > 0 and fx.shake_mag > 0 then
        local dx = (math.random() * 2 - 1) * fx.shake_mag
        local dy = (math.random() * 2 - 1) * fx.shake_mag
        love.graphics.translate(dx, dy)
    end
end

function fx.draw()
    love.graphics.push("all")
    for _, s in ipairs(fx.slashes) do
        local k = 1 - (s.t / s.dur)
        love.graphics.setColor(s.color[1], s.color[2], s.color[3], k * 0.85)
        love.graphics.setLineWidth(3)
        local span = 26 * s.dir
        love.graphics.line(s.x - span, s.y + 14, s.x + span, s.y - 14)
    end

    for _, p in ipairs(fx.popups) do
        local k = 1 - (p.t / p.dur)
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], k)
        love.graphics.print(p.text, p.x, p.y)
    end
    love.graphics.pop()
end

return fx
