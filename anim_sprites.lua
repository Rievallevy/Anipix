-- anim_sprites.lua - High-Detail Anime Pixel Legends Style (Colored Outline + Attack Pose)
local M = {}

local function makeFrame(grid, pal)
    local h, w = #grid, #grid[1]
    local imgData = love.image.newImageData(w, h)
    for y = 1, h do
        local row = grid[y]
        for x = 1, w do
            local ch = row:sub(x, x)
            local c = pal[ch] or {0, 0, 0, 0}
            imgData:setPixel(x - 1, y - 1, c[1], c[2], c[3], c[4])
        end
    end
    local img = love.graphics.newImage(imgData)
    img:setFilter("nearest", "nearest")
    return img
end

function M.buildHeroFrames(hairCol, clothCol, swordCol)
    local pal = {
        ["."] = {0,0,0,0},
        ["K"] = {0.1, 0.08, 0.16, 1},
        ["O"] = {hairCol[1]*0.45, hairCol[2]*0.45, hairCol[3]*0.45, 1}, -- Colored outline rambut!
        ["H"] = hairCol,
        ["h"] = {math.min(1, hairCol[1]*1.5 + 0.15), math.min(1, hairCol[2]*1.5 + 0.15), math.min(1, hairCol[3]*1.5 + 0.15), 1},
        ["S"] = {1.0, 0.88, 0.78, 1},
        ["s"] = {0.92, 0.72, 0.6, 1},
        ["E"] = {swordCol[1], swordCol[2], swordCol[3], 1}, -- Warna mata senada aura
        ["W"] = {1, 1, 1, 1},
        ["C"] = clothCol,
        ["c"] = {clothCol[1]*0.6, clothCol[2]*0.6, clothCol[3]*0.6, 1},
        ["G"] = {1.0, 0.85, 0.25, 1},
        ["B"] = swordCol,
        ["b"] = {1, 1, 1, 1}
    }

    -- Frame 1: Anime Battle Stance (Rambut spiky berlayer + Katana aura)
    local f1 = {
        "........OO....OO................",
        ".......OHHO..OHHO...............",
        "......OHhhHOOHhhHO..............",
        ".....OHhhhhHHhhhhHO..........b..",
        "....OHHhhhhhhhhhhHHO........Bb..",
        "...OHHHOHHHHHHHHHOHHHO.....BbB..",
        "..OHHO.OSSSSSSSSSO.OHHO...BbB...",
        "..OHO..KSSWWESWWESK..OHO.BbB....",
        "...O...KSSKEESKEESK...O.BbB.....",
        ".......KSSSSSSSSsSK....GG.......",
        "........KKSSSSssKK....G.........",
        ".......KCCCCCCCCCCK.............",
        ".....KKCCcGGGGGGcCCKK...........",
        "....KCCCCcCCCCCCcCCCCK..........",
        "...KSSKCCcCCCCCCcCCKSSK.........",
        "...KSS.KCCCCCCCCCCK.SSK.........",
        "....KK.KccCCCCCCccK.KK..........",
        "......Kcc.KKKKKK.ccK............",
        "..........Kcc.ccK...............",
        ".........KKKK.KKKK.............."
    }

    -- Frame 2: Wind-blown Hair & Cape + Aura Pulse
    local f2 = {
        "................................",
        ".......OO....OO.................",
        "......OHHO..OHHO................",
        ".....OHhhHOOHhhHO...........b...",
        "....OHhhhhHHhhhhHO.........Bb...",
        "...OHHhhhhhhhhhhHHO.......BbB...",
        "..OHHHOHHHHHHHHHOHHHO....BbB....",
        ".OHHO..OSSSSSSSSSO..OHHO.BbB....",
        ".OHO...KSSWWESWWESK..OHO.GG.....",
        ".......KSSKEESKEESK.....G.......",
        ".......KSSSSSSSSsSK.............",
        "........KKSSSSssKK..............",
        ".......KCCCCCCCCCCK.............",
        ".....KKCCcGGGGGGcCCKK...........",
        "....KCCCCcCCCCCCcCCCCK..........",
        "...KSSKCCcCCCCCCcCCKSSK.........",
        "...KSS.KCCCCCCCCCCK.SSK.........",
        "....KKKcc.KKKKKK.ccKKK..........",
        "..........Kcc.ccK...............",
        ".........KKKK.KKKK.............."
    }
    return { makeFrame(f1, pal), makeFrame(f2, pal) }
end

function M.buildEnemyFrames(isBoss)
    if isBoss then
        local pal = {
            ["."] = {0,0,0,0}, ["K"] = {0.08,0.04,0.14,1}, ["G"] = {1,0.85,0.2,1},
            ["P"] = {0.58,0.18,0.88,1}, ["p"] = {0.35,0.1,0.55,1}, ["R"] = {1,0.2,0.25,1}, ["W"] = {1,1,1,1}
        }
        local b1 = {
            "..KK....................KK......",
            ".KGGK......KKKKKK......KGGK.....",
            ".KGGK....KKPPPPPPKK....KGGK.....",
            "..KK...KKPPPPPPPPPPKK...KK......",
            "......KPPPPPPPPPPPPPPK..........",
            ".KKKKKPPPPPPPPPPPPPPPPKKKKK.....",
            "KppppKPPPPRRRPPPPRRRPPKppppK....",
            "KppppKPPPPRRWPPPPRRWPPKppppK....",
            "KppppKPPPPPPPPPPPPPPPPKppppK....",
            ".KKKKKPPPPWPPPPPPWPPPPKKKKK.....",
            "......KPPPPWWWWWWPPPPK..........",
            ".......KppppppppppppK...........",
            "......KppppppppppppppK..........",
            ".....Kpppppp.KK.ppppppK.........",
            ".....Kppppp..KK..pppppK.........",
            "......KKKK........KKKK.........."
        }
        local b2 = {
            "................................",
            "..KK....................KK......",
            ".KGGK......KKKKKK......KGGK.....",
            ".KGGK....KKPPPPPPKK....KGGK.....",
            "KKKKK..KKPPPPPPPPPPKK..KKKKK....",
            "KppppKKPPPPPPPPPPPPPPKKppppK....",
            "KppppKPPPPRRRPPPPRRRPPKppppK....",
            "KppppKPPPPRRWPPPPRRWPPKppppK....",
            ".KKKKKPPPPPPPPPPPPPPPPKKKKK.....",
            "......KPPPWPPPPPPWPPPPK.........",
            "......KPPPPWWWWWWPPPPK..........",
            ".......KppppppppppppK...........",
            "......KppppppppppppppK..........",
            ".....Kpppppp.KK.ppppppK.........",
            "......KKKK........KKKK..........",
            "................................"
        }
        return { makeFrame(b1, pal), makeFrame(b2, pal) }
    else
        local pal = {
            ["."] = {0,0,0,0}, ["K"] = {0.14,0.05,0.1,1}, ["R"] = {0.95,0.25,0.38,1},
            ["L"] = {1,0.7,0.78,1}, ["Y"] = {1,0.95,0.25,1}, ["W"] = {1,1,1,1}
        }
        local s1 = {
            "................................",
            ".........KKKKKKKKKK.............",
            ".......KKRRRRRRRRRRKK...........",
            ".....KKRRLLRRRRRRRRRRKK.........",
            "....KRRLLWWRRRRRRRRRRRRK........",
            "...KRRLLRRRRRRRRRRRRRRRRK.......",
            "..KRRRRRKKRRRRRRRRKKRRRRRK......",
            "..KRRRRRYYRRRRRRRRYYRRRRRK......",
            "..KRRRRRRRRRRRRRRRRRRRRRRK......",
            "...KRRRRRRRRKKKKRRRRRRRRK.......",
            "....KKRRRRRRRRRRRRRRRRKK........",
            "......KKKKKKKKKKKKKKKK.........."
        }
        local s2 = {
            "................................",
            "................................",
            "........KKKKKKKKKKKK............",
            "......KKRRRRRRRRRRRRKK..........",
            "....KKRRLLRRRRRRRRRRRRKK........",
            "...KRRLLWWRRRRRRRRRRRRRRK.......",
            "..KRRRRRKKRRRRRRRRKKRRRRRK......",
            ".KRRRRRRYYRRRRRRRRYYRRRRRRK.....",
            ".KRRRRRRRRRRRRRRRRRRRRRRRRK.....",
            "..KRRRRRRRRRKKKKRRRRRRRRRK......",
            "...KKRRRRRRRRRRRRRRRRRRKK.......",
            ".....KKKKKKKKKKKKKKKKKK........."
        }
        return { makeFrame(s1, pal), makeFrame(s2, pal) }
    end
end

return M
