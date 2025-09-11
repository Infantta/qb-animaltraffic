local QBCore = exports['qb-core']:GetCoreObject()

local holdingAnimal = false
local animalObject = nil
local monkey = nil
local sellNPC = nil

-- Crear puntos de captura y jaula
CreateThread(function()
    while true do
        Wait(0)
        local playerCoords = GetEntityCoords(PlayerPedId())

        -- Interacción con la jaula del laboratorio Humane
        local dist = #(playerCoords - Config.HumaneJaula)
        if dist < 5.0 then
            DrawText3D(Config.HumaneJaula.x, Config.HumaneJaula.y, Config.HumaneJaula.z + 1.0, "[E] Usar llave de jaula")
            if dist < 2.0 and IsControlJustReleased(0, 38) then -- Tecla E
                TriggerServerEvent('animalTraffic:openJaula')
            end
        end
    end
end)

-- Liberar al mono
RegisterNetEvent('animalTraffic:releaseMonkey', function()
    if holdingAnimal then
        TriggerEvent('QBCore:Notify', '¡Ya llevas un animal!', 'error')
        return
    end

    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)

    -- Cargar modelo del mono
    local animalModel = "a_c_chimp"
    RequestModel(animalModel)
    while not HasModelLoaded(animalModel) do
        Wait(0)
    end

    -- Crear el mono
    monkey = CreatePed(28, GetHashKey(animalModel), coords.x + 1.0, coords.y + 1.0, coords.z, true, true)

    -- Hacer que el mono siga al jugador
    TaskFollowToOffsetOfEntity(monkey, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
    SetModelAsNoLongerNeeded(GetHashKey(animalModel))

    holdingAnimal = true
    TriggerEvent('QBCore:Notify', 'El mono te está siguiendo. ¡Sal del laboratorio!', 'success')
end)


-- Lógica para que el mono entre y salga del vehículo
CreateThread(function()
    while true do
        Wait(500) -- Reducir la carga del bucle
        if holdingAnimal and DoesEntityExist(monkey) then
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)

            if vehicle ~= 0 then -- Si el jugador está en un vehículo
                if not IsPedInVehicle(monkey, vehicle, false) then
                    -- Hacer que el mono entre al vehículo
                    TaskEnterVehicle(monkey, vehicle, -1, 0, 1.0, 1, 0)
                    TriggerEvent('QBCore:Notify', 'El mono se subió al vehículo contigo.', 'success')
                end
            else
                -- Si el jugador sale del vehículo, hacer que el mono lo siga
                if IsPedInAnyVehicle(monkey, false) then
                    TaskLeaveVehicle(monkey, GetVehiclePedIsIn(monkey, false), 0)
                    Wait(1000) -- Esperar a que el mono salga
                end
                TaskFollowToOffsetOfEntity(monkey, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
                TriggerEvent('QBCore:Notify', 'El mono ha salido del vehículo y te está siguiendo.', 'success')
            end
        end
    end
end)

-- Crear NPC de venta
CreateThread(function()
    -- Cargar modelo del NPC
    RequestModel(Config.SellNPCModel)
    while not HasModelLoaded(Config.SellNPCModel) do
        Wait(0)
    end

    -- Crear NPC
    sellNPC = CreatePed(4, GetHashKey(Config.SellNPCModel), Config.SellPoint.x, Config.SellPoint.y, Config.SellPoint.z - 1.0, 90.0, false, true)
    SetEntityInvincible(sellNPC, true)
    FreezeEntityPosition(sellNPC, true)
    SetBlockingOfNonTemporaryEvents(sellNPC, true)

    -- Interacción con el NPC
    while true do
        Wait(0)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local dist = #(playerCoords - Config.SellPoint)
        if dist < 5.0 then
            DrawText3D(Config.SellPoint.x, Config.SellPoint.y, Config.SellPoint.z + 1.0, "[E] Vender animal")
            if dist < 2.0 and IsControlJustReleased(0, 38) then -- Tecla E
                TriggerEvent('animalTraffic:sellToNPC')
            end
        end
    end
end)

-- Vender al NPC
RegisterNetEvent('animalTraffic:sellToNPC', function()
    if not holdingAnimal then
        TriggerEvent('QBCore:Notify', '¡No llevas un animal para vender!', 'error')
        return
    end
    TriggerServerEvent('animalTraffic:processSale')
    holdingAnimal = false
end)

-- Dibujar texto en 3D
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local scale = 0.35

    if onScreen then
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
