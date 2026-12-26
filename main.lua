local function playSfx(mode)
    local rate = 22050
    local dur = (mode == "BLAST") and 0.32 or ((mode == "SUMMON") and 0.25 or 0.14)
    local sd = love.sound.newSoundData(math.floor(rate * dur), rate, 16, 1)
    local last = 0
    for i = 0, sd:getSampleCount() - 1 do
        local t = i / rate
        local p = t / dur
        local env = math.pow(1 - p, 1.8)
        local raw = math.random() * 2 - 1
        last = last * 0.72 + raw * 0.28 -- Filter low-pass biar berat (anti-siulan burung)
        local sample = 0
        if mode == "SLASH" then
            sample = last * env * 0.65
        elseif mode == "BLAST" then
            local bass = math.sin(2 * math.pi * (110 - 75 * p) * t)
            sample = (bass * 0.6 + last * 0.8) * env * 0.5
        else
            local f = 330 + 330 * p
            sample = math.sin(2 * math.pi * f * t) * env * 0.2
        end
        sd:setSample(i, math.max(-1, math.min(1, sample)))
    end
    love.audio.newSource(sd):play()
end
local anim = require("anim_sprites")
love.graphics.setDefaultFilter("nearest", "nearest")

local W, H, yen, wave, sqLv = 800, 450, 250, 1, 1
local phase, timer, autoMode, gameSpeed = "IDLE", 0, false, 1
local turnSide, turnIdx, curSkill = "HERO", 1, "ATK"
local shakeT, flashA, animT, animF = 0, 0, 0, 1
local logMsg = "AniPix v1.4! Sistem Giliran Anti-Macet!"

local slots = {
    { x = 340, y = 344 }, -- Depan Kanan
    { x = 285, y = 388 }, -- Depan Kiri
    { x = 230, y = 340 }, -- Belakang Kanan
    { x = 175, y = 366 }, -- Belakang Tengah
    { x = 120, y = 392 }  -- Belakang Kiri
}
local squad = {
    { name = "Kuro (You)", hp = 140, maxHp = 140, atk = 28, hair = {0.15, 0.15, 0.2}, cloth = {0.2, 0.75, 1}, x = slots[1].x, y = slots[1].y, hx = slots[1].x, hy = slots[1].y }
}
local gachaPool = {
    { name = "Wind Ninja", rarity = "Common", hp = 120, atk = 24, rate = 48, hair = {0.2, 0.85, 0.4}, cloth = {0.15, 0.5, 0.3} },
    { name = "Flame Slayer", rarity = "Rare", hp = 160, atk = 45, rate = 30, hair = {1, 0.35, 0.15}, cloth = {0.8, 0.2, 0.1} },
    { name = "Shadow King", rarity = "Epic", hp = 240, atk = 85, rate = 16, hair = {0.65, 0.25, 1}, cloth = {0.2, 0.1, 0.35} },
    { name = "Starburst", rarity = "Mythic", hp = 380, atk = 175, rate = 6, hair = {1, 0.85, 0.1}, cloth = {0.95, 0.95, 1} }
}
local enemies, popups, slashes = {}, {}, {}

local function addPopup(x, y, txt, col) table.insert(popups, { x = x, y = y, txt = txt, col = col or {1,0.9,0.2}, t = 0.8 }) end
local function firstAlive(list) for _, u in ipairs(list) do if u.hp > 0 then return u end end return nil end

local function spawnWave()
    enemies = {}
    local isBossWave = (wave % 3 == 0)
    -- 3 Kroco di baris depan
    local frontY = { 368, 396, 422 }
    for i = 1, 3 do
        local mhp = math.floor(75 + wave * 35)
        local fx = (isBossWave and 515 or 545) + (i - 1) * 58
        table.insert(enemies, {
            name = "Slime Lv." .. wave, isBoss = false,
            hp = mhp, maxHp = mhp, atk = 12 + wave * 5,
            x = fx, y = frontY[i], hx = fx, hy = frontY[i]
        })
    end
    -- Wave 3, 6, 9, ...: Tambah 1 Boss raksasa di belakang 3 kroco!
    if isBossWave then
        local bHp = math.floor((75 + wave * 35) * 2.5)
        table.insert(enemies, {
            name = "BOSS Lv." .. wave, isBoss = true,
            hp = bHp, maxHp = bHp, atk = 18 + wave * 7,
            x = 735, y = 366, hx = 735, hy = 366
        })
    end
end

local imgs = {}
function love.load()
    math.randomseed(os.time()); sfxSlash=love.audio.newSource("assets/slash.wav","static"); sfxBlast=love.audio.newSource("assets/blast.wav","static")
    local names = {"bg", "hero", "wind", "flame", "shadow", "mythic", "slime", "boss"}
    for _, n in ipairs(names) do
        if love.filesystem.getInfo("assets/" .. n .. ".png") then
            imgs[n] = love.graphics.newImage("assets/" .. n .. ".png")
        end
    end
    spawnWave()
end

local function doSummon()
    if yen < 100 then logMsg = "Yen kurang! (Butuh 100Y)"; return end
    if #squad >= 5 then logMsg = "Squad penuh (Max 5)!"; return end
    yen = yen - 100
    local r, acc, pk = math.random(1, 100), 0, gachaPool[1]
    for _, it in ipairs(gachaPool) do acc = acc + it.rate; if r <= acc then pk = it break end end
    local idx = #squad + 1
    local bHp, bAtk = (sqLv - 1) * 25, (sqLv - 1) * 6
    table.insert(squad, { name = pk.name, hp = pk.hp + bHp, maxHp = pk.hp + bHp, atk = pk.atk + bAtk, hair = pk.hair, cloth = pk.cloth, x = slots[idx].x, y = slots[idx].y, hx = slots[idx].x, hy = slots[idx].y })
    playSfx("SUMMON"); logMsg = "SUMMON! [" .. pk.rarity .. "] " .. pk.name .. " bergabung!"
end

local buttons = {
    { id = "ATK", label = "[1] SLASH", x = 16, y = 85, w = 115, h = 34, col = {0.2, 0.55, 0.9} },
    { id = "ULTI", label = "[2] BLAST", x = 16, y = 127, w = 115, h = 34, col = {0.85, 0.35, 0.2} },
    { id = "HEAL", label = "[3] HEAL", x = 16, y = 169, w = 115, h = 34, col = {0.2, 0.72, 0.4} },
    { id = "UPG", label = "UPG (80Y)", x = 16, y = 211, w = 115, h = 34, col = {0.15, 0.65, 0.75} },
    { id = "AUTO", label = "AUTO: OFF", x = 16, y = 253, w = 115, h = 34, col = {0.35, 0.38, 0.45} },
    { id = "SPD", label = "SPD: 1x", x = 550, y = 14, w = 85, h = 28, col = {0.25, 0.65, 0.55} },
    { id = "SUMMON", label = "SUMMON (100Y)", x = 645, y = 14, w = 140, h = 28, col = {0.55, 0.22, 0.88} }
}

local function startTurn(sk)
    if phase ~= "IDLE" then return end
    curSkill = sk; turnSide = "HERO"; turnIdx = 1; phase = "STEP"
end

local function onClick(x, y)
    for _, b in ipairs(buttons) do
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            if b.id == "SUMMON" then doSummon()
            elseif b.id == "UPG" then
                local cost = sqLv * 80
                if yen >= cost then
                    yen = yen - cost; sqLv = sqLv + 1
                    for _, h in ipairs(squad) do h.maxHp = h.maxHp + 25; h.hp = h.maxHp; h.atk = h.atk + 6 end
                    logMsg = "Upgrade Squad ke Lv." .. sqLv .. "!"
                else logMsg = "Yen kurang! Butuh " .. cost .. "Y" end
            elseif b.id == "SPD" then gameSpeed = (gameSpeed % 3) + 1; b.label = "SPD: " .. gameSpeed .. "x"
            elseif b.id == "AUTO" then autoMode = not autoMode; b.label = autoMode and "AUTO: ON" or "AUTO: OFF"; b.col = autoMode and {0.9, 0.65, 0.1} or {0.35, 0.38, 0.45}
            else startTurn(b.id) end
            return
        end
    end
end
local lastTap = 0
function love.mousepressed(x, y)
    local now = love.timer.getTime()
    if now - lastTap < 0.15 then return end
    lastTap = now
    local rw, rh = love.graphics.getDimensions()
    onClick(x * (800 / rw), y * (450 / rh))
end
function love.update(dt)
    local rawDt = dt
    dt = dt * gameSpeed
    buttons[4].label = "UPG (" .. (sqLv * 80) .. "Y)"
    animT = animT + rawDt; if animT >= 0.32 then animT = 0; animF = (animF == 1) and 2 or 1 end
    if shakeT > 0 then shakeT = shakeT - rawDt end
    if flashA > 0 then flashA = math.max(0, flashA - 1.5 * rawDt) end

    for _, h in ipairs(squad) do h.x = h.x + ((h.tx or h.hx) - h.x) * math.min(1, 15 * dt); h.y = h.y + ((h.ty or h.hy) - h.y) * math.min(1, 15 * dt) end
    for _, e in ipairs(enemies) do e.x = e.x + ((e.tx or e.hx) - e.x) * math.min(1, 15 * dt); e.y = e.y + ((e.ty or e.hy) - e.y) * math.min(1, 15 * dt) end
    for i = #popups, 1, -1 do popups[i].y = popups[i].y - 28 * rawDt; popups[i].t = popups[i].t - rawDt; if popups[i].t <= 0 then table.remove(popups, i) end end
    for i = #slashes, 1, -1 do slashes[i].t = slashes[i].t - rawDt; if slashes[i].t <= 0 then table.remove(slashes, i) end end

    if phase == "IDLE" then
        if not firstAlive(enemies) then
            local rw = 65 + wave * 25; yen = yen + rw; wave = wave + 1
            for _, h in ipairs(squad) do h.hp = h.maxHp; h.tx = h.hx; h.ty = h.hy end
            spawnWave(); logMsg = "MENANG! +" .. rw .. " Yen! Wave " .. wave; timer = 0.35
        elseif not firstAlive(squad) then
            wave = 1
            for _, h in ipairs(squad) do h.hp = h.maxHp; h.tx = h.hx; h.ty = h.hy end
            spawnWave(); logMsg = "Tim K.O.! Kembali ke Wave 1"; timer = 0.35
        elseif autoMode then
            timer = timer - dt
            if timer <= 0 then
                local low = false; for _, h in ipairs(squad) do if h.hp > 0 and h.hp < h.maxHp * 0.35 then low = true end end
                startTurn(low and "HEAL" or (math.random() > 0.45 and "ULTI" or "ATK"))
            end
        end
    elseif phase == "STEP" then
        local list = (turnSide == "HERO") and squad or enemies
        while turnIdx <= #list and list[turnIdx].hp <= 0 do turnIdx = turnIdx + 1 end
        if turnIdx > #list then
            if turnSide == "HERO" and firstAlive(enemies) then
                turnSide = "ENEMY"; turnIdx = 1
            else
                phase = "IDLE"; timer = 0.3
            end
            return
        end

        local u = list[turnIdx]
        if turnSide == "HERO" and curSkill == "HEAL" then
            for _, h in ipairs(squad) do if h.hp > 0 then local hl = 30 + wave * 5; h.hp = math.min(h.maxHp, h.hp + hl); addPopup(h.hx, h.hy - 28, "+"..hl, {0.3,1,0.4}) end end
            logMsg = u.name .. " memakai Heal!"; turnIdx = #squad + 1; phase = "WAIT"; timer = 0.35
        else
            local tgt = firstAlive((turnSide == "HERO") and enemies or squad)
            if not tgt then phase = "IDLE"; timer = 0.25; return end
            u.tx = tgt.hx + ((turnSide == "HERO") and -54 or 54)
            u.ty = tgt.hy
            phase = "HIT"; timer = 0.22
        end
    elseif phase == "HIT" then
        timer = timer - dt
        if timer <= 0 then
            local list = (turnSide == "HERO") and squad or enemies
            local u = list[turnIdx]
            local tgt = firstAlive((turnSide == "HERO") and enemies or squad)
            if u and u.hp > 0 and tgt and tgt.hp > 0 then
                local mult = (turnSide == "HERO" and curSkill == "ULTI") and 1.75 or 1.0
                local dmg = math.floor(u.atk * mult)
                tgt.hp = math.max(0, tgt.hp - dmg)
                table.insert(slashes, { x = tgt.hx, y = tgt.hy, isUlt = (mult > 1), t = 0.25 })
                addPopup(tgt.hx, tgt.hy - 28, "-"..dmg, {1, 0.3, 0.3})
                shakeT = 0.1; playSfx(mult > 1 and 520 or 380, 90, 0.14); if mult > 1 then flashA = 0.22 end
                logMsg = u.name .. " -> " .. tgt.name .. " (-" .. dmg .. ")"
            end
            if u then u.tx, u.ty = u.hx, u.hy end
            turnIdx = turnIdx + 1; phase = "WAIT"; timer = 0.24
        end
    elseif phase == "WAIT" then
        timer = timer - dt
        if timer <= 0 then phase = "STEP" end
    end
end

function love.draw()
    local rw, rh = love.graphics.getDimensions()
    love.graphics.scale(rw / 800, rh / 450)
    love.graphics.clear(0.06, 0.07, 0.14)
    if imgs.bg then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(imgs.bg, 0, -48, 0, W / imgs.bg:getWidth(), (H + 48) / imgs.bg:getHeight())
    else
        -- Bulan Purnama Anime & Aura Langit
        love.graphics.setColor(0.95, 0.92, 0.78, 0.14); love.graphics.circle("fill", 640, 115, 68)
        love.graphics.setColor(1, 0.97, 0.85, 0.9); love.graphics.circle("fill", 640, 115, 44)
        -- Siluet Pegunungan Anime
        love.graphics.setColor(0.09, 0.11, 0.22)
        love.graphics.polygon("fill", 0, 290, 180, 150, 390, 290)
        love.graphics.polygon("fill", 280, 290, 520, 130, 800, 290)
        -- Lantai Arena Batu Malam
        love.graphics.setColor(0.12, 0.14, 0.24)
        love.graphics.rectangle("fill", 0, 245, W, H - 245)
        love.graphics.setColor(0.25, 0.35, 0.6, 0.35)
        love.graphics.line(0, 245, W, 245)
    end
    love.graphics.push()
    if shakeT > 0 then love.graphics.translate(math.random(-4, 4), math.random(-3, 3)) end

    for _, h in ipairs(squad) do
        local x, y = math.floor(h.x), math.floor(h.y)
        if not h.frames then h.frames = anim.buildHeroFrames(h.hair, h.cloth, {0.4, 0.95, 1, 1}) end
        local bob = (h.hp > 0) and (math.sin(love.timer.getTime() * 5 + y) * 2.5) or 0
        if h.hp > 0 then
            love.graphics.setColor(h.hair[1], h.hair[2], h.hair[3], 0.32)
            love.graphics.ellipse("fill", x + 5, y + 14, 18, 6)
        end
        love.graphics.setColor(h.hp > 0 and {1,1,1,1} or {0.4,0.4,0.45,0.55})
        local km={["Kuro (You)"]="hero",["Wind Ninja"]="wind",["Flame Slayer"]="flame",["Shadow King"]="shadow",["Starburst"]="mythic"}; local sp=imgs[km[h.name] or "hero"]; if sp then love.graphics.setColor(0,0,0,0.35); love.graphics.ellipse("fill",x,y+15,16,5); love.graphics.setColor(h.hp>0 and {1,1,1,1} or {0.4,0.4,0.45,0.55}); local sc=84/math.max(sp:getWidth(),sp:getHeight()); love.graphics.draw(sp,x-(sp:getWidth()*sc)/2,y-(sp:getHeight()*sc)+16+bob,0,sc,sc) else love.graphics.draw(h.frames[animF], x - 26, y - 26 + bob, 0, 2.2, 2.2) end
        love.graphics.setColor(1, 1, 1); love.graphics.print(h.hp > 0 and h.name or (h.name .. " [K.O.]"), x - 36, y - 32)
        love.graphics.setColor(0.2, 0.95, 0.35); love.graphics.rectangle("fill", x - 22, y + 20, 44 * (h.hp / h.maxHp), 5)
    end

    for _, e in ipairs(enemies) do if e.hp > 0 then
        local x, y, s = math.floor(e.x), math.floor(e.y), e.isBoss and 2.8 or 2.1
        if not e.frames then e.frames = anim.buildEnemyFrames(e.isBoss) end
        local fr = e.frames[animF]
        local bob = math.cos(love.timer.getTime() * 4.5 + y) * 2.5
        love.graphics.setColor(1, 1, 1); love.graphics.draw(fr, x - (fr:getWidth()*s)/2, y - (fr:getHeight()*s)/2 + bob, 0, s, s)
        love.graphics.print(e.name, x - 34, y - 38)
        love.graphics.setColor(0.2, 0.95, 0.35); love.graphics.rectangle("fill", x - 24, y + 20, 48 * (e.hp / e.maxHp), 5)
    end end

    for _, s in ipairs(slashes) do love.graphics.setColor(s.isUlt and {1,0.45,0.1,s.t*4} or {0.35,0.95,1,s.t*4}); love.graphics.arc("fill", s.x - 10, s.y, s.isUlt and 38 or 26, -1.1, 1.1); love.graphics.setColor(1,1,1,s.t*4); love.graphics.arc("line", s.x - 10, s.y, s.isUlt and 38 or 26, -1.1, 1.1) end
    for _, p in ipairs(popups) do love.graphics.setColor(p.col[1], p.col[2], p.col[3], math.min(1, p.t*2)); love.graphics.print(p.txt, p.x-20, p.y) end
    if flashA > 0 then love.graphics.setColor(1, 1, 1, flashA); love.graphics.rectangle("fill", 0, 0, W, H) end
    love.graphics.pop()

    love.graphics.setColor(0.05, 0.07, 0.14, 0.72); love.graphics.rectangle("fill", 12, 12, 410, 56, 8); love.graphics.setColor(1, 0.9, 0.25); love.graphics.print("AniPix v1.4  |  Wave: " .. wave .. "  |  Squad Lv." .. sqLv .. "  |  Yen: " .. yen, 20, 20)
    love.graphics.setColor(0.85, 0.95, 1); love.graphics.print(logMsg, 20, 44)
    for _, b in ipairs(buttons) do
        local dim = (b.id ~= "SUMMON" and b.id ~= "AUTO" and b.id ~= "UPG" and b.id ~= "SPD" and phase ~= "IDLE") and 0.45 or 1.0
        love.graphics.setColor(b.col[1]*dim, b.col[2]*dim, b.col[3]*dim); love.graphics.rectangle("fill", b.x, b.y, b.w, b.h, 8)
        love.graphics.setColor(1, 1, 1); love.graphics.print(b.label, b.x + 10, b.y + 8)
    end
end

-- [ANIPIX_BRIDGE_HOOK]
local _b = pcall(require, "ani_bridge") and require("ani_bridge") or nil
local _c = 0
local function _g() return { yen = yen, wave = wave, sqlv = sqlv } end
local function _s(d)
    if type(d.yen) == "number" then yen = d.yen end
    if type(d.wave) == "number" then wave = d.wave end
    if type(d.sqlv) == "number" then sqlv = d.sqlv end
end
local _u, _d, _mp, _kp, _q = love.update, love.draw, love.mousepressed, love.keypressed, love.quit
function love.update(dt) _c = _c + (dt or 0); if _b then pcall(_b.update, dt or 0) end; if _u then return _u(dt) end end
function love.draw(...) if _d then pcall(_d, ...) end; if _b then local w,h = love.graphics.getDimensions(); pcall(_b.draw_hud, w, h, _c) end end
function love.mousepressed(x, y, btn, ...)
    if _b and _b.handle_press then
        local w, h = love.graphics.getDimensions()
        local ok, hit = pcall(_b.handle_press, x, y, w, h, _g, _s)
        if ok and hit then return end
    end
    if _mp then return _mp(x, y, btn, ...) end
end
function love.keypressed(key, ...)
    if _b then
        if key == "g" then pcall(_b.do_pull, 1, _g, _s); return end
        if key == "t" then pcall(_b.do_pull, 10, _g, _s); return end
        if key == "r" and _b.state then _b.state.show_roster = not _b.state.show_roster; return end
        if key == "f9" then pcall(_b.reset_save); return end
    end
    if _kp then return _kp(key, ...) end
end
function love.quit(...) if _b then pcall(_b.save_from, _g) end; if _q then return _q(...) end end
