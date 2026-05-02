-- Server Utilities

ESX = Core
QBCore = Core

-- Add any custom server-side utility functions here

function Log(message)
    print("[Brutal Boxing] " .. message)
end

function SendWebhook(title, message, color)
    -- Add your webhook functionality here if needed
    -- Example: Discord webhook logging
    --[[
    local webhook = "YOUR_WEBHOOK_URL"
    local embeds = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color,
            ["footer"] = {
                ["text"] = os.date("%Y-%m-%d %H:%M:%S")
            }
        }
    }
    
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({
        username = 'Brutal Boxing',
        embeds = embeds
    }), { ['Content-Type'] = 'application/json' })
    ]]
end

-- Custom notification system (if you want to send notifications from server)
function SendNotification(source, title, text, time, type)
    TriggerClientEvent("brutal_boxing:client:SendNotify", source, title, text, time, type)
end