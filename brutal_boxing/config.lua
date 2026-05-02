----------------------------------------------------------------------------------------------
-------------------------------------| BRUTAL BOXING :) |-------------------------------------
----------------------------------------------------------------------------------------------

--[[
Hi, thank you for buying our script, We are very grateful!

For help join our Discord server:     https://discord.gg/85u2u5c8q9
More informations about the script:   https://docs.brutalscripts.com
--]]

Config = {
    Core = 'ESX',  -- 'ESX' / 'QBCORE' | Other core setting on the 'core' folder.
    TextUI = 'ox_lib', -- false / 'brutal_textui' / 'ox_lib' / 'okokTextUI' / 'ESXTextUI' / 'QBDrawText' // Custom can be add in the cl_utils.lua!!!
    Target = 'oxtarget', -- 'oxtarget' / 'qb-target' // if the TextUI is set to false target will step its place. 
    BrutalNotify = false, -- Buy here: (4€+VAT) https://store.brutalscripts.com | Or set up your own notify >> cl_utils.lua
    SteamName = true, -- true = Steam name | false = character name

    Marker = {use = true, marker = 20, bobUpAndDown = true, rotate = false, size = {0.3, 0.2, 0.2}, rgb = {15, 100, 210}},
    DisableControls = {22}, -- These controls will blocked during the boxing match.
    DemageModifier = {Use = true, Basic = 0.25, Glove = 0.15},
    TimeToBet = 30, -- After the start there is this time to bet.

    Areas = {
        -- INFO: The ring names can't be same. Each one should have a different name.--

        ['Beach Boxing'] = { -- MLO [FREE]: https://gta5mod.net/gta-5-mods/maps/fight-ring-add-on-sp-fivem-1-0/
            Time = 60,
            Blip = {use = true, color = 1, sprite = 546, size = 0.7},
            Start = vector3(-775.5344, -206.0213, 38.8138),
            Player1 = vector4(-778.3198, -210.8818, 38.8415, 31.3765),
            Player2 = vector4(-782.2215, -203.8270, 38.7428, 206.8323),
        },

        ['2'] = { 
            Time = 60,
            Blip = {use = true, color = 1, sprite = 546, size = 0.7},
            Start = vector3(1080.5422, -700.1177, 58.2535),
            Player1 = vector4(1080.1343, -693.2189, 57.8647, 231.8980),
            Player2 = vector4(1088.2709, -698.6318, 57.7116, 55.4096),
        },
    },
   
    -----------------------------------------------------------
    -----------------------| TRANSLATE |-----------------------
    -----------------------------------------------------------

    MoneyForm = '$', -- Money form

    Locales = {
        Male = 'Male',
        Female = 'Female',
    },

    MenuOpen = {'[E] - Boxing Menu', 38, 'Open Boxing Menu', 'fa-solid fa-hand-fist'},
    
    -- Notify function EDITABLE >> cl_utils.lua
    Notify = { 
        [1] = {"Boxing", "You're already joined!", 5000, "error"},
        [2] = {"Boxing", "The opponent has left the party.", 5000, "info"},
        [3] = {"Boxing", "You already bet!", 5000, "error"},
        [4] = {"Boxing", "You have made a successful bet: <b>", 5000, "success"},
        [5] = {"Boxing", "You got back the bet amount:", 5000, "info"},
        [6] = {"Boxing", "You do not have enough money.", 5000, "error"},
        [7] = {"Boxing", "You got:", 5000, "success"},
        [8] = {"Boxing", "You didn't win.", 5000, "error"},
    }
}
