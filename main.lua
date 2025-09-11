local QBCore = exports['qb-core']:GetCoreObject()
local storedAnimals = {}

RegisterNetEvent('animalTraffic:processSale', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if Player then
        local reward = 15000 
        if Player.Functions.AddItem('black_money', reward) then
            TriggerClientEvent('QBCore:Notify', src, 'Has vendido un animal por $' .. reward .. ' en dinero negro.', 'success')
        else
            TriggerClientEvent('QBCore:Notify', src, 'No tienes espacio suficiente para el dinero negro.', 'error')
        end
    end
end)



RegisterNetEvent('animalTraffic:openJaula', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    -- Verificar si tiene el ítem
    if Player.Functions.GetItemByName("llave_jaula") then
        -- Consumir la llave
        Player.Functions.RemoveItem("llave_jaula", 1)
        TriggerClientEvent('animalTraffic:releaseMonkey', src)

        -- Enviar alerta a la policía
        local coords = GetEntityCoords(GetPlayerPed(src))
        exports['origen_police']:SendAlert({
            coords = coords,
            title = 'Robo de animales en Humane Labs',
            type = 'DRUGS',
            message = 'Se detectó la liberación ilegal de un mono en Humane Labs.',
            job = 'police',
            metadata = {
                name = GetPlayerName(src)
            }
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'No tienes una llave para abrir la jaula.', 'error')
    end
end)

RegisterNetEvent('animalTraffic:releaseMonkey', function()
    print('Evento recibido: animalTraffic:releaseMonkey') -- Depuración
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)

    local animalModel = "a_c_chimp"
    RequestModel(animalModel)
    while not HasModelLoaded(animalModel) do
        Wait(0)
    end

    local monkey = CreatePed(28, GetHashKey(animalModel), coords.x + 1.0, coords.y + 1.0, coords.z, true, true)
    TaskFollowToOffsetOfEntity(monkey, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
    TriggerEvent('QBCore:Notify', 'El mono te está siguiendo. ¡Sal del laboratorio!', 'success')
end)
