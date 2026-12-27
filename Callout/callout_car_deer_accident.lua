---Created by Breezey Development---
Config.Callouts["car_deer_accident"] = {
    Enabled = true,
    CalloutName = "Car vs Deer Accident",
    CalloutDescriptions = {
        "A vehicle has struck a deer on the road, no injuries reported.",
        "Driver reports hitting a deer. Vehicle may be damaged.",
        "Animal collision reported, check scene for safety.",
        "Driver struck a deer, no injuries. Assess vehicle condition."
    },
    CalloutUnitsRequired = {
        description = "Police response recommended.",
        policeRequired = true,
        ambulanceRequired = false,
        fireRequired = false,
        towRequired = false,
    },
    CalloutLocations = {
        [1] = vector3(209.56, 3258.17, 41.67),
        [2] = vector3(772.56, 2687.43, 40),
        [3] = vector3(1186.7, 2970.48, 40.5),
        [4] = vector3(2490.85, 4519.46, 34.62),
        [5] = vector3(2061.13, 5180.46, 51.93),
        [6] = vector3(1149.91, 6505.29, 21.12),
        [7] = vector3(-448.2, 5933.68, 32.29),
        [8] = vector3(-1418.92, 5091.95, 60.69),
        [9] = vector3(2514.34, 5421.51, 44.47),
        [10] = vector3(2752.28, 4440.56, 48.07),
        [11] = vector3(2901.85, 3837.84, 52.68),
        [12] = vector3(2597.93, 2413.52, 23.11),
        [13] = vector3(2549.6, 1600.02, 30.05),
        [14] = vector3(2055.04, 1507.92, 75.57),
        [15] = vector3(2524.37, 351.25, 110.82),
        [16] = vector3(1281.72, 829.82, 105.17),
        [17] = vector3(1237.34, 1707.95, 82.1),
        [18] = vector3(731.57, 2281.78, 49.97),
        [19] = vector3(73.43, 2859.6, 52.94),
        [20] = vector3(-480.71, 2809.3, 37.71),
    },
    PedChanceToFleeFromPlayer = 0,
    PedChanceToAttackPlayer = 0,
    PedChanceToSurrender = 0,
    PedChanceToObtainWeapons = 0,
    PedActionMinimumTimeoutInMs = 10000,
    PedActionMaximumTimeoutInMs = 15000,
    PedActionOnNoActionFound = "none",
    PedWeaponData = {},

    client = function(plyPed, pedList, vehicleList, playersList, objectList, propList, fireList, smokeList, calloutDataClient)
        local vehicle, driver, deer
        local isTotaled = math.random() < 0.5 -- 50/50 chance

        -- Ensure control over vehicle
        for _, vehNetId in pairs(vehicleList) do
            local veh = NetToVeh(vehNetId)
            if DoesEntityExist(veh) then
                vehicle = veh
                ERS_RequestNetControlForEntity(vehicle)
                if isTotaled then
                    SetVehicleEngineHealth(vehicle, 0)
                    SetVehicleBodyHealth(vehicle, 0)
                end
            end
        end

        -- Loop over peds and assign driver vs deer
        for _, pedNetId in pairs(pedList) do
            local ped = NetToPed(pedNetId)
            if DoesEntityExist(ped) then
                -- Request network control
                local timeout = GetGameTimer() + 5000
                while not NetworkHasControlOfEntity(ped) and GetGameTimer() < timeout do
                    ERS_RequestNetControlForEntity(ped)
                    Wait(50)
                end

                if IsPedInAnyVehicle(ped, true) then
                    driver = ped
                    if DoesEntityExist(vehicle) then
                        TaskWarpPedIntoVehicle(driver, vehicle, -1)
                    end
                else
                    deer = ped
                    -- Make deer dead
                    SetEntityHealth(deer, 0)
                    SetPedDropsWeaponsWhenDead(deer, false)
                    SetPedCanRagdoll(deer, false)
                    ClearPedTasksImmediately(deer)
                end
            end
        end

        -- Temporary blips
        ERS_CreateTemporaryBlipForEntities(vehicleList, 15000)
        ERS_CreateTemporaryBlipForEntities(pedList, 15000)

        Wait(2000)
        TriggerEvent("chat:addMessage", { args = {"[ERS]", isTotaled and "The vehicle is totaled and will need a tow." or "The vehicle is drivable, no tow required."} })
    end,

    -- SERVER SIDE
    server = function(request, src, calloutData, pedList, vehicleList, objectList, propList, playersList, fireList, smokeList)
        -- Spawn vehicle
        local vehModels = {"adder", "asea", "buffalo"} -- replace with your vehicle models
        local vehModel = vehModels[math.random(#vehModels)]
        local vehCoords = vector3(calloutData.Coordinates.x, calloutData.Coordinates.y, calloutData.Coordinates.z)
        local vehHeading = math.random(360)
        local vehNetId = ERS_CreateVehicle(vehModel, "automobile", vehCoords, vehHeading)
        table.insert(vehicleList, vehNetId)

        -- Spawn driver inside vehicle
        local pedModelDriver = ERS_GetRandomModel(Config.randomPeds)
        local pedCoords = vehCoords + vector3(0, 0, 1.0)
        local pedHeading = vehHeading
        local pedNetIdDriver = ERS_CreatePed(pedModelDriver, pedCoords, pedHeading)
        SetPedIntoVehicle(NetworkGetEntityFromNetworkId(pedNetIdDriver), NetworkGetEntityFromNetworkId(vehNetId), -1)
        table.insert(pedList, pedNetIdDriver)

        -- Spawn deer nearby
        local deerCoords = vehCoords + vector3(5.0, 0, 0)
        local pedNetIdDeer = ERS_CreatePed("a_c_deer", deerCoords, math.random(360))
        table.insert(pedList, pedNetIdDeer)

        return true
    end
}