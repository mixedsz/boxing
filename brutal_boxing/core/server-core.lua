-- Server Core Functions

Core = nil

if Config['Core']:upper() == 'ESX' then
    local _esx_ = 'new' -- 'new' / 'old'

    if _esx_ then
        Core = exports['es_extended']:getSharedObject()
    else
        TriggerEvent('esx:getSharedObject', function(obj) Core = obj end)
    end

    function RegisterServerCallback(name, cb)
        Core.RegisterServerCallback(name, cb)
    end

    function GetPlayerFromId(source)
        return Core.GetPlayerFromId(source)
    end

    function GetPlayerFromIdentifier(identifier)
        return Core.GetPlayerFromIdentifier(identifier)
    end

    function GetCharacterName(source)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            return xPlayer.getName()
        end
        return "Unknown"
    end

    function GetPlayerGender(source)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            local sex = xPlayer.get('sex')
            if sex == 'm' or sex == 'male' then
                return Config.Locales.Male
            else
                return Config.Locales.Female
            end
        end
        return Config.Locales.Male
    end

    function GetPlayerHealth(source)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            return 200 -- Default health
        end
        return 200
    end

    function HasEnoughMoney(source, amount)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            return xPlayer.getMoney() >= amount
        end
        return false
    end

    function RemoveMoney(source, amount)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.removeMoney(amount)
        end
    end

    function AddMoney(source, amount)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.addMoney(amount)
        end
    end

elseif Config['Core']:upper() == 'QBCORE' then
    Core = exports['qb-core']:GetCoreObject()

    function RegisterServerCallback(name, cb)
        Core.Functions.CreateCallback(name, cb)
    end

    function GetPlayerFromId(source)
        return Core.Functions.GetPlayer(source)
    end

    function GetPlayerFromIdentifier(identifier)
        return Core.Functions.GetPlayerByCitizenId(identifier)
    end

    function GetCharacterName(source)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            return Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname
        end
        return "Unknown"
    end

    function GetPlayerGender(source)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            local gender = Player.PlayerData.charinfo.gender
            if gender == 0 then
                return Config.Locales.Male
            else
                return Config.Locales.Female
            end
        end
        return Config.Locales.Male
    end

    function GetPlayerHealth(source)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            return 200 -- Default health
        end
        return 200
    end

    function HasEnoughMoney(source, amount)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            return Player.PlayerData.money.cash >= amount
        end
        return false
    end

    function RemoveMoney(source, amount)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            Player.Functions.RemoveMoney('cash', amount)
        end
    end

    function AddMoney(source, amount)
        local Player = Core.Functions.GetPlayer(source)
        if Player then
            Player.Functions.AddMoney('cash', amount)
        end
    end

end