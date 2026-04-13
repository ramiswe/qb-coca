local QBCore = exports['qb-core']:GetCoreObject()
local busy = false
local spawnedBuyers = {}
local spawnedPlants = {}
local dealerGroup = 'DEALER_GUARD_GROUP'
local helpTextShowing = false

-- ==========================================
-- FUNCIONES DE UTILIDAD
-- ==========================================
local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do RequestAnimDict(dict) Wait(50) end
end

local function loadModel(model)
    while not HasModelLoaded(model) do RequestModel(model) Wait(10) end
end

-- ==========================================
-- SISTEMA DE PLANTAS (Farming Dinámico)
-- ==========================================
local function spawnPlantsInZone(zoneId, data)
    spawnedPlants[zoneId] = {}
    for i = 1, Config.PlantSettings["amount"] do
        local offsetX = math.random(-Config.PlantSettings["radius"], Config.PlantSettings["radius"])
        local offsetY = math.random(-Config.PlantSettings["radius"], Config.PlantSettings["radius"])
        local plantCoords = vector3(data.coords.x + offsetX, data.coords.y + offsetY, data.coords.z)
        local foundGround, groundZ = GetGroundZFor_3dCoord(plantCoords.x, plantCoords.y, plantCoords.z + 10.0, 0)
        
        loadModel(Config.PlantSettings["prop"])
        local plantObj = CreateObject(Config.PlantSettings["prop"], plantCoords.x, plantCoords.y, groundZ, false, false, false)
        PlaceObjectOnGroundProperly(plantObj)
        FreezeEntityPosition(plantObj, true)
        table.insert(spawnedPlants[zoneId], {obj = plantObj, coords = vector3(plantCoords.x, plantCoords.y, groundZ), isPicked = false})
    end
end

-- ==========================================
-- MENÚS DE INTERACCIÓN
-- ==========================================
function openSellMenu(buyerData)
    local price = Config.SellPriceBrick or 0
    local sellMenu = {
        {
            header = "Contacto: " .. buyerData.name,
            txt = "Solo compro fardos. Mínimo: " .. buyerData.min .. " unidades.",
            isMenuHeader = true
        },
        {
            header = "Vender Fardos",
            txt = "Precio unidad: $" .. price,
            params = {
                isServer = true,
                event = "qb-cocaine:server:sellCocaineBrick",
                args = { amount = "all", min = buyerData.min }
            }
        },
        { header = "Cerrar", params = { event = "qb-menu:client:closeMenu" } }
    }
    exports['qb-menu']:openMenu(sellMenu)
end

local function openProcessMenu()
    local processMenu = {
        { header = "Laboratorio de Cocaína", isMenuHeader = true },
        {
            header = "Fabricar Fardo (Brick)",
            txt = "Requiere: " .. Config.Settings["leaves_to_brick"] .. " hojas",
            params = { event = "qb-cocaine:client:startProcess", args = { type = "make_brick" } }
        },
        {
            header = "Desempaquetar Fardo",
            txt = "Obtén " .. Config.Settings["brick_to_bags"] .. " bolsitas",
            params = { event = "qb-cocaine:client:startProcess", args = { type = "unpack_brick" } }
        },
        { header = "Cerrar", params = { event = "qb-menu:client:closeMenu" } }
    }
    exports['qb-menu']:openMenu(processMenu)
end

-- ==========================================
-- SPAWN DE COMPRADORES Y GUARDIAS
-- ==========================================
local function createBuyer(data, index)
    AddRelationshipGroup(dealerGroup)
    loadModel(data.vehicle); loadModel(data.ped); loadModel(data.bodyguardModel)

    local veh = CreateVehicle(GetHashKey(data.vehicle), data.vehiclePos.xyz, data.vehiclePos.w, false, false)
    SetVehicleDoorsLocked(veh, 2); FreezeEntityPosition(veh, true)

    local buyer = CreatePed(0, GetHashKey(data.ped), data.pos.x, data.pos.y, data.pos.z, data.pos.w, false)
    PlaceObjectOnGroundProperly(buyer)
    SetBlockingOfNonTemporaryEvents(buyer, true); FreezeEntityPosition(buyer, true)

    local guards = {}
    for _, guardPos in ipairs(data.bodyguards) do
        local guard = CreatePed(0, GetHashKey(data.bodyguardModel), guardPos.xyz, guardPos.w, false)
        GiveWeaponToPed(guard, GetHashKey(data.weapon), 250, false, true)
        SetPedRelationshipGroupHash(guard, dealerGroup)
        SetRelationshipBetweenGroups(1, dealerGroup, 'PLAYER')
        SetPedCombatAttributes(guard, 46, true)
        table.insert(guards, guard)
    end

    spawnedBuyers[index] = { 
        veh = veh, 
        buyer = buyer, 
        guards = guards, 
        name = data.name, 
        min = data.minPurchase,
        coords = data.pos.xyz
    }
end

-- ==========================================
-- EVENTO DE PROCESADO
-- ==========================================
RegisterNetEvent('qb-cocaine:client:startProcess', function(data)
    QBCore.Functions.TriggerCallback('qb-cocaine:server:hasMaterials', function(hasMaterials)
        if hasMaterials then
            busy = true
            loadAnimDict('anim@amb@business@coc@coc_unpack_cut@')
            TaskPlayAnim(PlayerPedId(), 'anim@amb@business@coc@coc_unpack_cut@', 'fullcut_cycle_cokecutter', 8.0, 8.0, Config.Settings["process_time"], 0)

            QBCore.Functions.Progressbar("coke_proc", "Procesando...", Config.Settings["process_time"], false, true, {
                disableMovement = true, disableCombat = true,
            }, {}, {}, {}, function()
                TriggerServerEvent('qb-cocaine:server:finishProcess', data.type)
                busy = false
            end, function()
                StopAnimTask(PlayerPedId(), 'anim@amb@business@coc@coc_unpack_cut@', 'fullcut_cycle_cokecutter', 1.0)
                busy = false
            end)
        else
            QBCore.Functions.Notify("No tienes materiales suficientes", "error")
        end
    end, data.type)
end)

-- ==========================================
-- BUCLE PRINCIPAL
-- ==========================================
CreateThread(function()
    for i, zone in ipairs(Config.HarvestingZones) do spawnPlantsInZone(i, zone) end

    while true do
        local wait = 1000
        local pos = GetEntityCoords(PlayerPedId())
        local inZone = false

        -- Lógica Vendedores
        for i, data in ipairs(Config.Buyers) do
            local dist = #(pos - data.pos.xyz)
            if dist < 60.0 and not spawnedBuyers[i] then createBuyer(data, i)
            elseif dist > 100.0 and spawnedBuyers[i] then
                DeleteEntity(spawnedBuyers[i].veh); DeleteEntity(spawnedBuyers[i].buyer)
                for _, g in ipairs(spawnedBuyers[i].guards) do DeleteEntity(g) end
                spawnedBuyers[i] = nil
            end

            if spawnedBuyers[i] then
                local bDist = #(pos - GetEntityCoords(spawnedBuyers[i].buyer))
                if bDist < 2.5 then
                    wait = 5; inZone = true
                    exports['qb-core']:DrawText("[E] Hablar con " .. spawnedBuyers[i].name, 'left')
                    if IsControlJustPressed(0, 51) and not busy then openSellMenu(spawnedBuyers[i]) end
                end

                if bDist < 10.0 and (IsPlayerFreeAiming(PlayerId()) or IsPedArmed(PlayerPedId(), 6)) then
                    for _, g in ipairs(spawnedBuyers[i].guards) do
                        SetRelationshipBetweenGroups(5, dealerGroup, 'PLAYER')
                        TaskCombatPed(g, PlayerPedId(), 0, 16)
                    end
                end
            end
        end

        -- Lógica Plantas
        for zoneId, plants in pairs(spawnedPlants) do
            for i, p in ipairs(plants) do
                if not p.isPicked then
                    local d = #(pos - p.coords)
                    if d < 2.0 then
                        wait = 5; inZone = true
                        exports['qb-core']:DrawText("[E] Recoger Coca", 'left')
                        if IsControlJustPressed(0, 51) and not busy then
                            busy = true
                            loadAnimDict('amb@medic@standing@kneel@idle_a')
                            TaskPlayAnim(PlayerPedId(), 'amb@medic@standing@kneel@idle_a', 'idle_a', 8.0, 8.0, 3000, 0)
                            QBCore.Functions.Progressbar("pick", "Recolectando...", 3000, false, true, {disableMovement = true}, {}, {}, {}, function()
                                DeleteEntity(p.obj); p.isPicked = true
                                TriggerServerEvent('qb-cocaine:server:rewardCocaLeaves')
                                busy = false
                                SetTimeout(Config.PlantSettings["respawn_time"], function()
                                    loadModel(Config.PlantSettings["prop"])
                                    local n = CreateObject(Config.PlantSettings["prop"], p.coords, false, false, false)
                                    PlaceObjectOnGroundProperly(n); FreezeEntityPosition(n, true)
                                    p.obj = n; p.isPicked = false
                                end)
                            end, function() busy = false end)
                        end
                    end
                end
            end
        end

        -- Lógica Procesado
        for _, zone in pairs(Config.ProcessingZones) do
            if #(pos - zone.coords) < 3.0 then
                wait = 5; inZone = true
                exports['qb-core']:DrawText("[E] Laboratorio", 'left')
                if IsControlJustPressed(0, 51) and not busy then openProcessMenu() end
            end
        end

        if inZone then helpTextShowing = true
        elseif helpTextShowing then exports['qb-core']:HideText(); helpTextShowing = false end
        Wait(wait)
    end
end)