-- Brutal Boxing Server Script

local BoxingAreas = {}
local BettingPlayers = {}

-- Initialize all boxing areas
Citizen.CreateThread(function()
    for areaName, _ in pairs(Config.Areas) do
        BoxingAreas[areaName] = {
            started = false,
            bet = false,
            betsetting = false,
            bettimer = Config.TimeToBet,
            rounds = 1,
            gloves = true,
            player1 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            },
            player2 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
        }
        BettingPlayers[areaName] = {}
    end
end)

-- Get area table
RegisterServerCallback("brutal_boxing:server:GetAreaTable", function(source, cb, areaName)
    cb(BoxingAreas[areaName])
end)

-- Player joins boxing match
RegisterServerEvent("brutal_boxing:server:join")
AddEventHandler("brutal_boxing:server:join", function(areaName, place, totalwins)
    local source = source
    local xPlayer = GetPlayerFromId(source)
    
    if not xPlayer then return end

    local area = BoxingAreas[areaName]
    
    -- Check if player is already in a match
    if area.player1.id == source or area.player2.id == source then
        TriggerClientEvent("brutal_boxing:client:SendNotify", source, 
            Config.Notify[1][1], Config.Notify[1][2], Config.Notify[1][3], Config.Notify[1][4])
        return
    end

    -- Get player info
    local playerName = GetPlayerName(source)
    if Config.SteamName then
        playerName = GetPlayerName(source)
    else
        playerName = GetCharacterName(source)
    end

    local playerGender = GetPlayerGender(source)

    -- Add player to area
    if place == 1 and area.player1.id == nil then
        area.player1.id = source
        area.player1.nickname = playerName
        area.player1.totalwins = totalwins
        area.player1.gender = playerGender
        area.player1.points = 0
        
        TriggerClientEvent("brutal_boxing:client:SuccessJoin", source)
        RefreshMenuForAll(areaName)
    elseif place == 2 and area.player2.id == nil then
        area.player2.id = source
        area.player2.nickname = playerName
        area.player2.totalwins = totalwins
        area.player2.gender = playerGender
        area.player2.points = 0
        
        TriggerClientEvent("brutal_boxing:client:SuccessJoin", source)
        RefreshMenuForAll(areaName)
    end
end)

-- Player leaves boxing match
RegisterServerEvent("brutal_boxing:server:leave")
AddEventHandler("brutal_boxing:server:leave", function(areaName, place)
    local source = source
    local area = BoxingAreas[areaName]

    if place == 1 and area.player1.id == source then
        area.player1 = {
            id = nil,
            nickname = nil,
            totalwins = 0,
            gender = nil,
            points = 0,
            starthp = 0
        }
        
        if area.player2.id then
            TriggerClientEvent("brutal_boxing:client:SendNotify", area.player2.id,
                Config.Notify[2][1], Config.Notify[2][2], Config.Notify[2][3], Config.Notify[2][4])
        end
        
        RefreshMenuForAll(areaName)
    elseif place == 2 and area.player2.id == source then
        area.player2 = {
            id = nil,
            nickname = nil,
            totalwins = 0,
            gender = nil,
            points = 0,
            starthp = 0
        }
        
        if area.player1.id then
            TriggerClientEvent("brutal_boxing:client:SendNotify", area.player1.id,
                Config.Notify[2][1], Config.Notify[2][2], Config.Notify[2][3], Config.Notify[2][4])
        end
        
        RefreshMenuForAll(areaName)
    end
end)

-- Remove player join
RegisterServerEvent("brutal_boxing:server:removejoin")
AddEventHandler("brutal_boxing:server:removejoin", function()
    local source = source
    
    for areaName, area in pairs(BoxingAreas) do
        if area.player1.id == source then
            area.player1 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
            RefreshMenuForAll(areaName)
        elseif area.player2.id == source then
            area.player2 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
            RefreshMenuForAll(areaName)
        end
    end
end)

-- Start boxing match
RegisterServerEvent("brutal_boxing:server:start")
AddEventHandler("brutal_boxing:server:start", function(areaName, rounds, gloves, bet)
    local source = source
    local area = BoxingAreas[areaName]

    if area.player1.id ~= source and area.player2.id ~= source then return end
    if area.player1.id == nil or area.player2.id == nil then return end

    area.started = true
    area.rounds = tonumber(rounds)
    area.gloves = gloves
    area.betsetting = bet

    -- Get starting health
    area.player1.starthp = GetPlayerHealth(area.player1.id)
    area.player2.starthp = GetPlayerHealth(area.player2.id)

    if bet then
        area.bet = true
        area.bettimer = Config.TimeToBet
        
        -- Start bet timer
        Citizen.CreateThread(function()
            while area.bettimer > 0 do
                Citizen.Wait(1000)
                area.bettimer = area.bettimer - 1
                RefreshMenuForAll(areaName)
            end
            
            area.bet = false
            
            -- Start match after betting
            TriggerClientEvent("brutal_boxing:client:start", area.player1.id, area, 1)
            TriggerClientEvent("brutal_boxing:client:start", area.player2.id, area, 2)
        end)
        
        TriggerClientEvent("brutal_boxing:client:startbettimer", -1, area, areaName)
    else
        -- Start match immediately
        TriggerClientEvent("brutal_boxing:client:start", area.player1.id, area, 1)
        TriggerClientEvent("brutal_boxing:client:start", area.player2.id, area, 2)
    end
end)

-- Handle round over
RegisterServerEvent("brutal_boxing:server:roundover")
AddEventHandler("brutal_boxing:server:roundover", function(areaName, winner)
    local area = BoxingAreas[areaName]
    
    if winner == 1 then
        area.player1.points = area.player1.points + 1
    elseif winner == 2 then
        area.player2.points = area.player2.points + 1
    end

    -- Check if match is over
    local matchWinner = false
    local requiredWins = math.ceil(area.rounds / 2)
    
    if area.player1.points >= requiredWins then
        matchWinner = 1
    elseif area.player2.points >= requiredWins then
        matchWinner = 2
    elseif area.player1.points + area.player2.points >= area.rounds then
        if area.player1.points > area.player2.points then
            matchWinner = 1
        elseif area.player2.points > area.player1.points then
            matchWinner = 2
        else
            matchWinner = false -- Tie
        end
    end

    if matchWinner ~= false or (matchWinner == false and area.player1.points + area.player2.points >= area.rounds) then
        -- Match is over
        TriggerClientEvent("brutal_boxing:client:finish", area.player1.id, 1, area, matchWinner)
        TriggerClientEvent("brutal_boxing:client:finish", area.player2.id, 2, area, matchWinner)
        
        -- Reset area
        BoxingAreas[areaName] = {
            started = false,
            bet = false,
            betsetting = false,
            bettimer = Config.TimeToBet,
            rounds = 1,
            gloves = true,
            player1 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            },
            player2 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
        }
        BettingPlayers[areaName] = {}
    else
        -- Continue to next round
        Citizen.Wait(3000)
        TriggerClientEvent("brutal_boxing:client:start", area.player1.id, area, 1)
        TriggerClientEvent("brutal_boxing:client:start", area.player2.id, area, 2)
    end
end)

-- Handle betting
RegisterServerEvent("brutal_boxing:server:bet")
AddEventHandler("brutal_boxing:server:bet", function(areaName, player, amount)
    local source = source
    local xPlayer = GetPlayerFromId(source)
    
    if not xPlayer then return end

    -- Check if player already bet
    if BettingPlayers[areaName][source] then
        TriggerClientEvent("brutal_boxing:client:SendNotify", source,
            Config.Notify[3][1], Config.Notify[3][2], Config.Notify[3][3], Config.Notify[3][4])
        return
    end

    -- Check if player has enough money
    if not HasEnoughMoney(source, amount) then
        TriggerClientEvent("brutal_boxing:client:SendNotify", source,
            Config.Notify[6][1], Config.Notify[6][2], Config.Notify[6][3], Config.Notify[6][4])
        return
    end

    -- Remove money
    RemoveMoney(source, amount)

    -- Add bet
    BettingPlayers[areaName][source] = {
        player = player,
        amount = amount
    }

    TriggerClientEvent("brutal_boxing:client:SendNotify", source,
        Config.Notify[4][1], Config.Notify[4][2] .. Config.MoneyForm .. amount, Config.Notify[4][3], Config.Notify[4][4])
end)

-- End of betting
RegisterServerEvent("brutal_boxing:server:endofbet")
AddEventHandler("brutal_boxing:server:endofbet", function(areaTable, winner)
    local areaName = nil
    
    -- Find area name
    for name, area in pairs(BoxingAreas) do
        if area.player1.id == areaTable.player1.id and area.player2.id == areaTable.player2.id then
            areaName = name
            break
        end
    end

    if not areaName then return end

    -- Pay winners
    for playerId, betData in pairs(BettingPlayers[areaName]) do
        if winner == false then
            -- Tie - return bet
            AddMoney(playerId, betData.amount)
            TriggerClientEvent("brutal_boxing:client:SendNotify", playerId,
                Config.Notify[5][1], Config.Notify[5][2] .. " " .. Config.MoneyForm .. betData.amount, Config.Notify[5][3], Config.Notify[5][4])
        elseif betData.player == winner then
            -- Won bet
            local winAmount = betData.amount * 2
            AddMoney(playerId, winAmount)
            TriggerClientEvent("brutal_boxing:client:SendNotify", playerId,
                Config.Notify[7][1], Config.Notify[7][2] .. " " .. Config.MoneyForm .. winAmount, Config.Notify[7][3], Config.Notify[7][4])
        else
            -- Lost bet
            TriggerClientEvent("brutal_boxing:client:SendNotify", playerId,
                Config.Notify[8][1], Config.Notify[8][2], Config.Notify[8][3], Config.Notify[8][4])
        end
    end

    BettingPlayers[areaName] = {}
end)

-- Player disconnect handler
AddEventHandler("playerDropped", function()
    local source = source
    
    for areaName, area in pairs(BoxingAreas) do
        if area.player1.id == source then
            area.player1 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
            
            if area.player2.id then
                TriggerClientEvent("brutal_boxing:client:SendNotify", area.player2.id,
                    Config.Notify[2][1], Config.Notify[2][2], Config.Notify[2][3], Config.Notify[2][4])
            end
            
            RefreshMenuForAll(areaName)
        elseif area.player2.id == source then
            area.player2 = {
                id = nil,
                nickname = nil,
                totalwins = 0,
                gender = nil,
                points = 0,
                starthp = 0
            }
            
            if area.player1.id then
                TriggerClientEvent("brutal_boxing:client:SendNotify", area.player1.id,
                    Config.Notify[2][1], Config.Notify[2][2], Config.Notify[2][3], Config.Notify[2][4])
            end
            
            RefreshMenuForAll(areaName)
        end
    end
end)

-- Refresh menu for all players
function RefreshMenuForAll(areaName)
    TriggerClientEvent("brutal_boxing:client:MenuOpenAgain", -1, BoxingAreas[areaName], areaName)
end