local RSGCore = exports['rsg-core']:GetCoreObject()
lib.locale()

local activeBlips = {}

local blipColors = {
    { label = locale("blip_color_1"), value = "BLIP_MODIFIER_MP_COLOR_1" },
    { label = locale("blip_color_2"), value = "BLIP_MODIFIER_MP_COLOR_2" },
    { label = locale("blip_color_3"), value = "BLIP_MODIFIER_MP_COLOR_3" },
    { label = locale("blip_color_4"), value = "BLIP_MODIFIER_MP_COLOR_4" },
    { label = locale("blip_color_5"), value = "BLIP_MODIFIER_MP_COLOR_5" },
    { label = locale("blip_color_6"), value = "BLIP_MODIFIER_MP_COLOR_6" },
    { label = locale("blip_color_7"), value = "BLIP_MODIFIER_MP_COLOR_7" },
    { label = locale("blip_color_8"), value = "BLIP_MODIFIER_MP_COLOR_8" },
    { label = locale("blip_color_9"), value = "BLIP_MODIFIER_MP_COLOR_9" },
    { label = locale("blip_color_10"), value = "BLIP_MODIFIER_MP_COLOR_10" },
    { label = locale("blip_color_11"), value = "BLIP_MODIFIER_MP_COLOR_11" },
    { label = locale("blip_color_12"), value = "BLIP_MODIFIER_MP_COLOR_12" },
    { label = locale("blip_color_13"), value = "BLIP_MODIFIER_MP_COLOR_13" },
    { label = locale("blip_color_14"), value = "BLIP_MODIFIER_MP_COLOR_14" },
    { label = locale("blip_color_15"), value = "BLIP_MODIFIER_MP_COLOR_15" },
    { label = locale("blip_color_16"), value = "BLIP_MODIFIER_MP_COLOR_16" },
    { label = locale("blip_color_17"), value = "BLIP_MODIFIER_MP_COLOR_17" },
    { label = locale("blip_color_18"), value = "BLIP_MODIFIER_MP_COLOR_18" },
    { label = locale("blip_color_19"), value = "BLIP_MODIFIER_MP_COLOR_19" },
    { label = locale("blip_color_20"), value = "BLIP_MODIFIER_MP_COLOR_20" },
    { label = locale("blip_color_21"), value = "BLIP_MODIFIER_MP_COLOR_21" },
    { label = locale("blip_color_22"), value = "BLIP_MODIFIER_MP_COLOR_22" },
    { label = locale("blip_color_23"), value = "BLIP_MODIFIER_MP_COLOR_23" },
    { label = locale("blip_color_24"), value = "BLIP_MODIFIER_MP_COLOR_24" },
    { label = locale("blip_color_25"), value = "BLIP_MODIFIER_MP_COLOR_25" },
    { label = locale("blip_color_26"), value = "BLIP_MODIFIER_MP_COLOR_26" },
    { label = locale("blip_color_27"), value = "BLIP_MODIFIER_MP_COLOR_27" },
    { label = locale("blip_color_28"), value = "BLIP_MODIFIER_MP_COLOR_28" },
    { label = locale("blip_color_29"), value = "BLIP_MODIFIER_MP_COLOR_29" },
    { label = locale("blip_color_30"), value = "BLIP_MODIFIER_MP_COLOR_30" },
    { label = locale("blip_color_31"), value = "BLIP_MODIFIER_MP_COLOR_31" },
    { label = locale("blip_color_32"), value = "BLIP_MODIFIER_MP_COLOR_32" }
}

local function createBlip(data)
    local blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, data.coords.x, data.coords.y, data.coords.z)
    SetBlipSprite(blip, joaat(data.sprite), true)
    SetBlipScale(blip, data.scale)
    Citizen.InvokeNative(0x9CB1A1623062F402, blip, tostring(data.name))
    local hash = GetHashKey(data.color)
    Citizen.InvokeNative(0x662D364ABF16DE2F, blip, hash)

    data._blipHandle = blip
    table.insert(activeBlips, data)
end

local function removeBlipLocal(blipHandle)
    if blipHandle then
        RemoveBlip(blipHandle)
    end
end

local function refreshBlips(blips)
    for _, b in ipairs(activeBlips) do
        removeBlipLocal(b._blipHandle)
    end
    activeBlips = {}
    for _, data in ipairs(blips) do
        createBlip(data)
    end
end

RegisterNetEvent("papi_blipcreator:refreshBlips", function(blips)
    for i = #activeBlips, 1, -1 do
        local b = activeBlips[i]
        if b._blipHandle then
            RemoveBlip(b._blipHandle)
        end
        table.remove(activeBlips, i)
    end

    Wait(500)

    for _, data in ipairs(blips) do
        createBlip(data)
    end
end)

local function openBlipMenu()
    lib.registerContext({
        id = 'blip_menu',
        title = locale('menu_title'),
        options = {
            {
                title = locale('menu_create'),
                description = locale('menu_create_desc'),
                icon = 'plus',
                event = 'papi_blipcreator:openCreateForm'
            },
            {
                title = locale('menu_list'),
                description = locale('menu_list_desc'),
                icon = 'list',
                event = 'papi_blipcreator:openBlipList'
            }
        }
    })
    lib.showContext('blip_menu')
end

RegisterNetEvent('papi_blipcreator:openCreateForm', function()
    local input = lib.inputDialog(locale("create_title"), {
        { type = "input", label = locale("create_name"), placeholder = locale("create_name_ph"), required = true },
        { type = "input", label = locale("create_sprite"), required = true },
        { type = "input", label = locale("create_scale"), placeholder = locale("create_scale_ph"), default = 0.2 },
        { type = "select", label = locale("create_color"), options = blipColors, required = true }
    })
    if not input then return end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local spriteNum = tonumber(input[2]) or input[2]
    local data = {
        name = input[1],
        sprite = spriteNum,
        scale = tonumber(input[3]) or 0.2,
        color = input[4],
        coords = coords
    }

    TriggerServerEvent("papi_blipcreator:saveBlip", data)
    lib.notify({
        title = locale("notify_added_title"),
        description = locale("notify_added_desc"):format(data.name),
        type = "success"
    })
end)

RegisterNetEvent('papi_blipcreator:openBlipList', function()
    local options = {}
    for i, data in ipairs(activeBlips) do
        options[#options + 1] = {
            title = data.name,
            description = string.format("Sprite: %s", data.sprite),
            icon = 'map-pin',
            arrow = true,
            event = 'papi_blipcreator:deleteBlip',
            args = { index = i, name = data.name }
        }
    end

    lib.registerContext({
        id = 'blip_list_menu',
        title = locale("list_title"),
        options = (#options > 0) and options or {
            { title = locale("list_empty"), disabled = true }
        }
    })
    lib.showContext('blip_list_menu')
end)

RegisterNetEvent('papi_blipcreator:deleteBlip', function(data)
    TriggerServerEvent('papi_blipcreator:deleteBlip', data.index)
    lib.notify({
        title = locale("delete_notify_title"),
        description = locale("delete_notify_desc"):format(data.name),
        type = "error"
    })
end)

RegisterCommand("blipmenu", openBlipMenu)

RegisterNetEvent("papi_blipcreator:loadBlips", function(blips)
    refreshBlips(blips)
end)

AddEventHandler('RSGCore:Client:OnPlayerLoaded', function()
    Wait(1000)
    TriggerServerEvent("papi_blipcreator:requestBlips")
end)

AddEventHandler("onResourceStart", function(resource)
    if resource == GetCurrentResourceName() then
        Wait(1000)
        TriggerServerEvent("papi_blipcreator:requestBlips")
    end
end)
