

InMenu = false
ShowText = false
InBoxing = false
CurrentRound = 0
Joined = false
InBet = false
InParty = false
CurrentArea = nil
CurrentAreaTable = {}
Gloves = {}
Targets = {}

Citizen.CreateThread(function()
    -- Create blips for all boxing areas
    for areaName, areaData in pairs(Config.Areas) do
        if areaData.Blip.use then
            local blip = AddBlipForCoord(areaData.Start)
            SetBlipSprite(blip, areaData.Blip.sprite)
            SetBlipColour(blip, areaData.Blip.color)
            SetBlipScale(blip, areaData.Blip.size)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentSubstringPlayerName(areaName)
            EndTextCommandSetBlipName(blip)
            SetBlipAsShortRange(blip, true)
        end
    end

    -- TextUI or Target system
    if Config.TextUI ~= false and Config.TextUI ~= "false" then
        -- TextUI marker system
        while true do
            local sleep = 2000
            local inMarker = false
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)

            if not InMenu and not IsPedInAnyVehicle(playerPed, false) then
                for areaName, areaData in pairs(Config.Areas) do
                    local distance = #(playerCoords - areaData.Start)
                    
                    if distance < 10.0 then
                        sleep = 1
                        DrawMarker(
                            Config.Marker.marker,
                            areaData.Start,
                            0.0, 0.0, 0.0,
                            0.0, 0.0, 0.0,
                            Config.Marker.size[1], Config.Marker.size[2], Config.Marker.size[3],
                            Config.Marker.rgb[1], Config.Marker.rgb[2], Config.Marker.rgb[3], 255,
                            Config.Marker.bobUpAndDown, true, 2, Config.Marker.rotate, nil, false
                        )

                        if distance < 2.0 then
                            inMarker = true
                            
                            if not ShowText then
                                TextUIFunction("open", Config.MenuOpen[1])
                                ShowText = true
                            end

                            if IsControlJustReleased(0, Config.MenuOpen[2]) then
                                CurrentArea = areaName
                                OpenMenuUtil()
                                TSCB("brutal_boxing:server:GetAreaTable", function(areaTable)
                                    CurrentAreaTable = areaTable
                                    SendNUIMessage({
                                        action = "OpenBoxingMenu",
                                        id = GetPlayerServerId(PlayerId()),
                                        label = CurrentArea,
                                        areatable = CurrentAreaTable
                                    })
                                end, CurrentArea)
                            end
                        end
                    end
                end
            end

            if not inMarker and ShowText and not InMenu then
                ShowText = false
                TextUIFunction("hide")
            end

            Citizen.Wait(sleep)
        end
    else
        -- Target system
        for areaName, areaData in pairs(Config.Areas) do
            if Config.Target:upper() == "OXTARGET" then
                local target = exports.ox_target:addSphereZone({
                    coords = areaData.Start,
                    radius = 2.0,
                    debug = false,
                    drawSprite = true,
                    options = {
                        {
                            name = "boxing",
                            onSelect = function()
                                if not InMenu and not IsPedInAnyVehicle(PlayerPedId(), false) then
                                    TriggerEvent("brutal_boxing:client:OpenBoxingMenu", areaName)
                                end
                            end,
                            label = Config.MenuOpen[3],
                            icon = Config.MenuOpen[4],
                            distance = 2.0
                        }
                    }
                })
                table.insert(Targets, target)
            elseif Config.Target:upper() == "QB-TARGET" then
                local target = exports["qb-target"]:AddCircleZone(
                    areaName .. "boxing",
                    areaData.Start,
                    2.0,
                    {
                        name = areaName .. "boxing",
                        debugPoly = false
                    },
                    {
                        options = {
                            {
                                type = "client",
                                action = function()
                                    if not InMenu and not IsPedInAnyVehicle(PlayerPedId(), false) then
                                        TriggerEvent("brutal_boxing:client:OpenBoxingMenu", areaName)
                                    end
                                end,
                                label = Config.MenuOpen[3],
                                icon = Config.MenuOpen[4]
                            }
                        },
                        distance = 2.0
                    }
                )
                table.insert(Targets, target)
            end
        end
    end
end)

RegisterNetEvent("brutal_boxing:client:OpenBoxingMenu")
AddEventHandler("brutal_boxing:client:OpenBoxingMenu", function(areaName)
    CurrentArea = areaName
    OpenMenuUtil()
    TSCB("brutal_boxing:server:GetAreaTable", function(areaTable)
        CurrentAreaTable = areaTable
        SendNUIMessage({
            action = "OpenBoxingMenu",
            id = GetPlayerServerId(PlayerId()),
            label = CurrentArea,
            areatable = CurrentAreaTable
        })
    end, CurrentArea)
end)

RegisterNetEvent("brutal_boxing:client:MenuOpenAgain")
AddEventHandler("brutal_boxing:client:MenuOpenAgain", function(areaTable, areaName)
    if CurrentArea == areaName and not InParty then
        CurrentAreaTable = areaTable
        SendNUIMessage({
            action = "OpenBoxingMenu",
            id = GetPlayerServerId(PlayerId()),
            label = CurrentArea,
            areatable = CurrentAreaTable
        })
    end
end)

RegisterNetEvent("brutal_boxing:client:SuccessJoin")
AddEventHandler("brutal_boxing:client:SuccessJoin", function()
    Joined = true
end)

RegisterNetEvent("brutal_boxing:client:startbettimer")
AddEventHandler("brutal_boxing:client:startbettimer", function(areaTable, areaName)
    if CurrentArea == areaName then
        CurrentAreaTable = areaTable
        InBet = true
        SendNUIMessage({
            action = "OpenBoxingMenu",
            id = GetPlayerServerId(PlayerId()),
            label = CurrentArea,
            areatable = CurrentAreaTable
        })
    end
end)

RegisterNetEvent("brutal_boxing:client:start")
AddEventHandler("brutal_boxing:client:start", function(areaTable, playerNumber)
    CurrentAreaTable = areaTable
    InParty = true
    Joined = false
    InBoxing = false
    InBet = false

    if InMenu then
        SendNUIMessage({action = "Close"})
    end

    -- Delete existing gloves
    for _, glove in pairs(Gloves) do
        DeleteObject(glove)
    end

    -- Get player spawn position
    local spawnPos = nil
    if playerNumber == 1 then
        spawnPos = Config.Areas[CurrentArea].Player1
    elseif playerNumber == 2 then
        spawnPos = Config.Areas[CurrentArea].Player2
    end

    local playerPed = GetPlayerPed(-1)
    
    -- Teleport player to position
    SetEntityCoords(playerPed, spawnPos[1], spawnPos[2], spawnPos[3] - 1, 1, 0, 0, 1)
    SetEntityHeading(playerPed, spawnPos[4])
    FreezeEntityPosition(playerPed, true)

    -- Reset health
    local maxHealth = GetEntityMaxHealth(playerPed)
    SetEntityHealth(playerPed, maxHealth)
    AddArmourToPed(playerPed, 0)
    SetPedArmour(playerPed, 0)

    -- Create boxing gloves if enabled
    if CurrentAreaTable.gloves then
        local gloveModel = GetHashKey("prop_boxing_glove_01")
        
        while not HasModelLoaded(gloveModel) do
            RequestModel(gloveModel)
            Citizen.Wait(0)
        end

        local glove1 = CreateObject(gloveModel, spawnPos.x, spawnPos.y, spawnPos.z + 0.5, true, false, false)
        local glove2 = CreateObject(gloveModel, spawnPos.x, spawnPos.y, spawnPos.z + 0.5, true, false, false)
        
        table.insert(Gloves, glove1)
        table.insert(Gloves, glove2)
        
        SetModelAsNoLongerNeeded(gloveModel)
        
        -- Attach gloves to hands
        FreezeEntityPosition(glove1, false)
        SetEntityCollision(glove1, false, true)
        ActivatePhysics(glove1)
        
        FreezeEntityPosition(glove2, false)
        SetEntityCollision(glove2, false, true)
        ActivatePhysics(glove2)
        
        AttachEntityToEntity(glove1, playerPed, GetPedBoneIndex(playerPed, 61007), 0.05, 0.0, 0.04, 0.0, 90.0, -90.0, true, true, false, true, 1, true)
        AttachEntityToEntity(glove2, playerPed, GetPedBoneIndex(playerPed, 43810), 0.05, 0.0, -0.04, 0.0, 90.0, 90.0, true, true, false, true, 1, true)
    end

    -- Set camera
    SetGameplayCamRelativeHeading(GetEntityHeading(playerPed) - spawnPos[4])
    SetGameplayCamRelativePitch(90, 1.0)

    -- Start countdown
    SendNUIMessage({action = "Countback"})

    local forceUnarmed = true
    Citizen.CreateThread(function()
        while forceUnarmed do
            SetCurrentPedWeapon(GetPlayerPed(-1), GetHashKey("WEAPON_UNARMED"), true)
            Wait(1)
        end
    end)

    Citizen.Wait(3000)
    forceUnarmed = false

    CurrentRound = CurrentRound + 1

    -- Open boxing HUD
    SendNUIMessage({
        action = "OpenBoxingHud",
        time = Config.Areas[CurrentArea].Time,
        round = CurrentRound,
        player1_name = CurrentAreaTable.player1.nickname,
        player2_name = CurrentAreaTable.player2.nickname,
        player1_points = CurrentAreaTable.player1.points,
        player2_points = CurrentAreaTable.player2.points
    })

    FreezeEntityPosition(playerPed, false)
    InBoxing = true

    -- Set damage modifier
    if CurrentAreaTable.gloves then
        if Config.DemageModifier.Use then
            N_0x4757f00bc6323cfe(GetHashKey("WEAPON_UNARMED"), Config.DemageModifier.Glove)
        end
    else
        if Config.DemageModifier.Use then
            N_0x4757f00bc6323cfe(GetHashKey("WEAPON_UNARMED"), Config.DemageModifier.Basic)
        end
    end

    -- Disable controls during boxing
    Citizen.CreateThread(function()
        while InBoxing do
            for _, control in pairs(Config.DisableControls) do
                DisableControlAction(0, control, true)
                DisableControlAction(1, control, true)
                DisableControlAction(2, control, true)
            end
            SetPlayerHealthRechargeMultiplier(PlayerId(), 0)
            SetCurrentPedWeapon(GetPlayerPed(-1), GetHashKey("WEAPON_UNARMED"), true)
            Wait(1)
        end
    end)

    -- Monitor health and time
    Citizen.CreateThread(function()
        local timer = 0
        while InBoxing do
            AddArmourToPed(PlayerPedId(), 0)
            SetPedArmour(PlayerPedId(), 0)

            local player1Ped = GetPlayerPed(GetPlayerFromServerId(CurrentAreaTable.player1.id))
            local player1Health = math.floor(((GetEntityHealth(player1Ped) - 100) / (GetEntityMaxHealth(player1Ped) - 100)) * 100)

            local player2Ped = GetPlayerPed(GetPlayerFromServerId(CurrentAreaTable.player2.id))
            local player2Health = math.floor(((GetEntityHealth(player2Ped) - 100) / (GetEntityMaxHealth(player2Ped) - 100)) * 100)

            SendNUIMessage({
                action = "BoxingStats",
                player1_health = player1Health,
                player2_health = player2Health
            })

            if playerNumber == 1 then
                local lowHealthThreshold = 100 + ((GetEntityMaxHealth(player1Ped) - 100) * 0.25)
                
                if GetEntityHealth(player1Ped) < lowHealthThreshold or GetEntityHealth(player2Ped) < lowHealthThreshold then
                    if player1Health > player2Health then
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, 1)
                    elseif player1Health < player2Health then
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, 2)
                    else
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, false)
                    end
                end

                if timer >= Config.Areas[CurrentArea].Time then
                    if player1Health > player2Health then
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, 1)
                    elseif player1Health < player2Health then
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, 2)
                    else
                        TriggerServerEvent("brutal_boxing:server:roundover", CurrentArea, false)
                    end
                end
            end

            timer = timer + 1
            Citizen.Wait(1000)
        end
    end)
end)

RegisterNetEvent("brutal_boxing:client:finish")
AddEventHandler("brutal_boxing:client:finish", function(playerNumber, areaTable, winner)
    SendNUIMessage({action = "Close"})

    -- Handle betting
    if areaTable.betsetting and playerNumber == 1 then
        if winner ~= false then
            TriggerServerEvent("brutal_boxing:server:endofbet", areaTable, winner)
        else
            TriggerServerEvent("brutal_boxing:server:endofbet", areaTable, winner)
        end
    end

    -- Show end notification
    SendNUIMessage({
        action = "EndNotify",
        table = areaTable,
        winner = winner
    })

    -- Reset damage modifier
    if Config.DemageModifier.Use then
        N_0x4757f00bc6323cfe(GetHashKey("WEAPON_UNARMED"), Config.DemageModifier.Basic)
    end

    local playerPed = GetPlayerPed(-1)
    
    -- Restore health
    if playerNumber == 1 then
        SetEntityHealth(playerPed, areaTable.player1.starthp)
    else
        SetEntityHealth(playerPed, areaTable.player2.starthp)
    end

    AddArmourToPed(PlayerPedId(), 0)
    SetPedArmour(PlayerPedId(), 0)

    -- Teleport back to start
    SetEntityCoords(playerPed, Config.Areas[CurrentArea].Start, 1, 0, 0, 1)
    ClearPedTasksImmediately(playerPed)

    -- Delete gloves
    for _, glove in pairs(Gloves) do
        DeleteObject(glove)
    end

    InBoxing = false
    InParty = false
    CurrentArea = nil
    CurrentRound = 0
    CurrentAreaTable = {}
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        -- Delete gloves
        for _, glove in pairs(Gloves) do
            DeleteObject(glove)
        end

        -- Hide TextUI
        if Config.TextUI ~= false and Config.TextUI ~= "false" then
            TextUIFunction("hide")
        else
            -- Remove targets
            if Config.Target:upper() == "OXTARGET" then
                for _, target in pairs(Targets) do
                    exports.ox_target:removeZone(target)
                end
                Targets = {}
            elseif Config.Target:upper() == "QB-TARGET" then
                for _, target in pairs(Targets) do
                    exports["qb-target"]:RemoveZone(target)
                end
                Targets = {}
            end
        end
    end
end)

RegisterNetEvent(LoadedEvent)
AddEventHandler(LoadedEvent, function()
    Citizen.Wait(5000)
    
    -- Clean up any leftover gloves
    local playerPed = GetPlayerPed(-1)
    local playerCoords = GetEntityCoords(playerPed)
    
    local glove1 = GetClosestObjectOfType(playerCoords, 3.0, GetHashKey("prop_boxing_glove_01"), false, false, false)
    if DoesEntityExist(glove1) then
        DetachEntity(glove1, true, false)
        DeleteEntity(glove1)
        
        local glove2 = GetClosestObjectOfType(playerCoords, 3.0, GetHashKey("prop_boxing_glove_01"), false, false, false)
        if DoesEntityExist(glove2) then
            DetachEntity(glove2, true, false)
            DeleteEntity(glove2)
        end
    end
end)

function OpenMenuUtil()
    InMenu = true
    SetNuiFocus(true, true)
    
    Citizen.CreateThread(function()
        while InMenu do
            N_0xf4f2c0d4ee209e20()
            Citizen.Wait(15000)
        end
    end)
    
    DisplayRadar(false)
end

RegisterNetEvent("brutal_boxing:client:SendNotify")
AddEventHandler("brutal_boxing:client:SendNotify", function(title, text, time, type)
    notification(title, text, time, type)
end)

function SendNotify(notifyIndex)
    notification(
        Config.Notify[notifyIndex][1],
        Config.Notify[notifyIndex][2],
        Config.Notify[notifyIndex][3],
        Config.Notify[notifyIndex][4]
    )
end

function isBoxing()
    return InBoxing
end

-- Anti-rename check
Citizen.CreateThread(function()
    Citizen.Wait(30000)
    local resourceName = GetCurrentResourceName()
    if resourceName ~= "brutal_boxing" then
        while true do
            Citizen.Wait(1)
            print("Please don't rename the script! Please rename it back to 'brutal_boxing'")
        end
    end
end)