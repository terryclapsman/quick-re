script_name("Quick RE")
script_version("1.4")
script_author("TerryClapsman")

local sampev = require 'lib.samp.events'

local active = false
local mode = nil
local fromID, toID, delayMin, delayMax
local currentID = 0
local suppress_re = false

function main()
    repeat wait(0) until isSampAvailable()
    sampAddChatMessage("{7FFFD4}[QRE] {F0FFFF}Скрипт успешно загружен. {7FFFD4}Автор: {F0FFFF}TerryClapsman.", 0x7FFFD4)
end

sampRegisterChatCommand("qre", function(cmd)
    if active then
        sampAddChatMessage("[QRE] Уже работает режим "..mode..".", 0xF0FFFF)
        return
    end
    local args = {}
    for a in cmd:gmatch("%S+") do table.insert(args, a) end
    if #args ~= 4 then
        sampAddChatMessage("[QRE] Используй: /qre [id1] [id2] [мин] [макс]", 0xF0FFFF)
        return
    end
    fromID = tonumber(args[1])
    toID = tonumber(args[2])
    delayMin = tonumber(args[3])
    delayMax = tonumber(args[4])
    if not fromID or not toID or not delayMin or not delayMax then
        sampAddChatMessage("[QRE] Некорректные данные. Пример: /qre 1 100 10 20", 0xF0FFFF)
        return
    end
    if delayMax < delayMin then
        sampAddChatMessage("[QRE] Ошибка: максимальная задержка меньше минимальной.", 0xF0FFFF)
        return
    end
    active = true
    mode = "range"
    currentID = fromID
    sampAddChatMessage(string.format("[QRE] >> Запущен RANGE-режим: от ID %d до %d, задержка: %d–%d сек.", fromID, toID, delayMin, delayMax), 0xF0FFFF)
    lua_thread.create(processLoop)
end)

sampRegisterChatCommand("qrn", function(cmd)
    if active then
        sampAddChatMessage("[QRE] Уже работает режим "..mode..".", 0xF0FFFF)
        return
    end
    local args = {}
    for a in cmd:gmatch("%S+") do table.insert(args, a) end
    if #args ~= 2 then
        sampAddChatMessage("[QRE] Используй: /qrn [мин] [макс]", 0xF0FFFF)
        return
    end
    delayMin = tonumber(args[1])
    delayMax = tonumber(args[2])
    if not delayMin or not delayMax then
        sampAddChatMessage("[QRE] Некорректные данные. Пример: /qrn 10 20", 0xF0FFFF)
        return
    end
    if delayMax < delayMin then
        sampAddChatMessage("[QRE] Ошибка: максимальная задержка меньше минимальной.", 0xF0FFFF)
        return
    end
    active = true
    mode = "random"
    sampAddChatMessage(string.format("[QRE] >> Запущен RANDOM-режим: задержка: %d–%d сек.", delayMin, delayMax), 0xF0FFFF)
    lua_thread.create(processLoop)
end)

function processLoop()
    while active do
        local targetID = nil
        if mode == "range" then
            if currentID > toID then break end
            targetID = currentID
            currentID = currentID + 1
        elseif mode == "random" then
            local online = {}
            for i = 0, sampGetMaxPlayerId() do
                if sampIsPlayerConnected(i) then
                    table.insert(online, i)
                end
            end
            if #online == 0 then
                sampAddChatMessage("[QRE] Нет игроков онлайн для выбора.", 0xF0FFFF)
                break
            end
            targetID = online[math.random(1, #online)]
        end
        if not targetID then break end
        suppress_re = true
        sampSendChat("/re "..targetID)
        suppress_re = false
        local delay = math.random(delayMin, delayMax) * 1000
        local elapsed = 0
        while elapsed < delay and active do
            wait(50)
            elapsed = elapsed + 50
        end
    end
    if active then
        sampAddChatMessage("[QRE] -- Режим "..mode.." завершён.", 0xF0FFFF)
    end
    active = false
    mode = nil
end

sampRegisterChatCommand("qstop", function()
    if not active then
        sampAddChatMessage("[QRE] Ничего не запущено.", 0xF0FFFF)
        return
    end
    active = false
    mode = nil
    sampAddChatMessage("[QRE] -- Остановлено администратором.", 0xF0FFFF)
end)

sampRegisterChatCommand("re", function(cmd)
    if suppress_re then return end
    if active then
        active = false
    end
    suppress_re = true
    if cmd and cmd:match("%S") then
        sampSendChat("/re "..cmd)
    else
        sampSendChat("/re")
    end
    suppress_re = false
end)
