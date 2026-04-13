local QBCore = exports['qb-core']:GetCoreObject()

-- Callback de materiales
QBCore.Functions.CreateCallback('qb-cocaine:server:hasMaterials', function(source, cb, type)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return cb(false) end

    if type == "make_brick" then
        local item = Player.Functions.GetItemByName(Config.Items["leaf"])
        cb(item ~= nil and item.amount >= Config.Settings["leaves_to_brick"])
    elseif type == "unpack_brick" then
        local item = Player.Functions.GetItemByName(Config.Items["brick"])
        cb(item ~= nil and item.amount >= 1)
    else
        cb(false)
    end
end)

-- Procesamiento de fardos
RegisterNetEvent('qb-cocaine:server:finishProcess', function(type)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if type == "make_brick" then
        if Player.Functions.RemoveItem(Config.Items["leaf"], Config.Settings["leaves_to_brick"]) then
            Player.Functions.AddItem(Config.Items["brick"], 1)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Items["brick"]], 'add', 1)
        end
    elseif type == "unpack_brick" then
        if Player.Functions.RemoveItem(Config.Items["brick"], 1) then
            Player.Functions.AddItem(Config.Items["bag"], Config.Settings["brick_to_bags"])
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Items["bag"]], 'add', Config.Settings["brick_to_bags"])
        end
    end
end)

-- Venta de Fardos con validación de mínimo
RegisterNetEvent('qb-cocaine:server:sellCocaineBrick', function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local item = Config.Items["brick"]
    local playerItem = Player.Functions.GetItemByName(item)
    local minReq = data.min or 1

    if not playerItem or playerItem.amount < minReq then
        TriggerClientEvent('QBCore:Notify', src, "Vuelve cuando tengas al menos " .. minReq .. " fardos.", "error")
        return
    end

    local quantity = playerItem.amount
    if Player.Functions.RemoveItem(item, quantity) then
        local profit = quantity * Config.SellPriceBrick
        Player.Functions.AddMoney(Config.RewardMoneyType, profit)
        TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item], 'remove', quantity)
        TriggerClientEvent('QBCore:Notify', src, "Trato cerrado. Ganado: $" .. profit, "success")
    end
end)

-- Recompensa Recolección
RegisterNetEvent('qb-cocaine:server:rewardCocaLeaves', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local amt = math.random(Config.Reward['coca_leaves']['minAmount'], Config.Reward['coca_leaves']['maxAmount'])
    Player.Functions.AddItem(Config.Items["leaf"], amt)
    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Items["leaf"]], 'add', amt)
end)