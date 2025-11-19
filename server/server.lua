local RSGCore = exports['rsg-core']:GetCoreObject()
lib.locale()

local blipsFile = 'blips.json'
local blips = {}

local function loadBlips()
    local file = LoadResourceFile(GetCurrentResourceName(), blipsFile)
    if file then
        blips = json.decode(file)
    else
        blips = {}
    end
end

local function saveBlips()
    SaveResourceFile(GetCurrentResourceName(), blipsFile, json.encode(blips, { indent = true }), -1)
end

RegisterNetEvent("papi_blipcreator:saveBlip", function(data)
    table.insert(blips, data)
    saveBlips()
    TriggerClientEvent("papi_blipcreator:loadBlips", -1, blips)
end)

RegisterNetEvent("papi_blipcreator:requestBlips", function()
    TriggerClientEvent("papi_blipcreator:loadBlips", source, blips)
end)

RegisterNetEvent("papi_blipcreator:deleteBlip", function(index)
    if blips[index] then
        table.remove(blips, index)
        saveBlips()
        TriggerClientEvent("papi_blipcreator:loadBlips", -1, blips)
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        loadBlips()
        Citizen.CreateThread(function()
            Wait(1500)
            for _, playerId in ipairs(GetPlayers()) do
                TriggerClientEvent("papi_blipcreator:refreshBlips", playerId, blips)
            end
        end)
    end
end)
