Config = {}

Config.Debug = true -- Cambia a false cuando termines las pruebas

Config.SellPriceBrick = 100000 -- Precio por cada FARDO (Brick)
Config.RewardMoneyType = 'cash'

-- ==========================================
-- PUNTOS DE RECOLECTA (Añade todos los que quieras)
-- ==========================================
Config.PlantSettings = {
    ["respawn_time"] = 30000, -- Tiempo en milisegundos (ej: 5 minutos = 300000ms)
    ["prop"] = 'prop_plant_group_02',   -- https://www.gtahash.ru/?c=bush
    ["radius"] = 20.0,         -- Radio alrededor del punto donde aparecerán plantas
    ["amount"] = 10             -- Cantidad de plantas por zona
}

-- Estructura de zonas (puedes añadir más)
Config.HarvestingZones = {
    { coords = vector3(5345.71, -5183.45, 29.97) },
    { coords = vector3(2865.64, 5951.62, 357.43) },
    { coords = vector3(501.07, 5622.55, 792.14) },
    { coords = vector3(-899.0, 4816.44, 303.56) },
    { coords = vector3(-1181.43, 3840.59, 486.33) },
}

-- ==========================================
-- PUNTOS DE PROCESAMIENTO    vector3(-330.9, -2443.49, 7.36)
-- ==========================================
Config.ProcessingZones = {
    { coords = vector3(5065.99, -4590.76, 2.86), heading = 339.0 },
    { coords = vector3(1951.23, 5179.15, 47.98), heading = 359.67 },
    { coords = vector3(892.84, -959.16, 39.28), heading = 359.67 },
    { coords = vector3(-330.9, -2443.49, 7.36), heading = 359.67 },
    { coords = vector3(-1365.56, -319.06, 39.53), heading = 359.67 },
}

-- ==========================================
-- CONFIGURACIÓN DE ITEMS Y RECOMPENSAS
-- ==========================================
Config.Items = {
    ["leaf"] = "coca_leaves",   -- Tus hojas
    ["bag"] = "cokebaggy",      -- Tus bolsas
    ["brick"] = "coke_brick",   -- Tus fardos
}

Config.Settings = {
    ["leaves_to_brick"] = 1000, -- Hojas para 1 fardo
    ["brick_to_bags"] = 1000,   -- Bolsas por 1 fardo
    ["process_time"] = 20000,
}

-- Prop que parece planta de coca (puedes probar 'prop_plant_01a' o 'bkr_prop_coke_bakingsoda')
Config.PlantProp = 'prop_plant_group_02'

Config.Reward = {
    ['coca_leaves'] = {
        minAmount = 6,
        maxAmount = 12,
    }
}

-- ==========================================
-- COMPRADOR (Mantenemos tu estructura original)
-- ==========================================
Config.Buyers = {
    {
        name = "El Sol Mike", -- Nombre identificador
        ped = 'ig_djsolmike',
        pos = vector4(2487.59, 4960.33, 43.84, 127.95),
        vehicle = 'baller',
        vehiclePos = vector4(2490.77, 4963.66, 43.82, 135.17),
        minPurchase = 1, -- Mínimo de fardos que acepta
        bodyguardModel = 'u_m_m_jewelsec_01',
        weapon = 'WEAPON_PISTOL',
        -- Aquí puedes añadir tantos guardias como quieras
        bodyguards = {
            vector4(2489.08, 4960.33, 43.82, 127.56),
            vector4(2487.59, 4961.83, 43.82, 141.73),
            --vector4(2485.0, 4958.0, 43.82, 90.0), -- Un tercero extra
        }
    },
    {
        name = "John Mckein",
        ped = 'mp_m_exarmy_01',
        pos = vector4(969.51, 2094.58, 57.94, 310.3),
        vehicle = 'everon',
        vehiclePos = vector4(962.64, 2092.05, 52.34, 217.59),
        minPurchase = 5, -- Este es menos exigente
        bodyguardModel = 'g_m_y_salvaboss_01',
        weapon = 'WEAPON_ASSAULTRIFLE', -- Este va más armado
        bodyguards = {
            vector4(971.94, 2105.67, 58.69, 206.68),
            vector4(976.18, 2097.11, 58.94, 30.45),
            vector4(968.73, 2107.49, 64.77, 287.18),
            vector4(993.46, 2107.44, 60.47, 331.37),
            vector4(972.6, 2091.2, 54.99, 345.93),
        }
    },
    {
        name = "Martin Friedman",
        ped = 'mp_m_famdd_01',
        pos = vector4(-127.25, -1595.84, 36.41, 345.99),
        vehicle = 'sanchez',
        vehiclePos = vector4(-124.36, -1586.17, 34.23, 145.9),
        minPurchase = 1, -- Este es menos exigente
        bodyguardModel = 'g_m_y_famca_01',
        weapon = 'WEAPON_PISTOL',
        bodyguards = {
            vector4(-128.75, -1567.95, 37.41, 229.46),
            vector4(-145.8, -1596.12, 38.21, 295.31),
            --vector4(-145.35, -1585.2, 34.82, 73.18),
            --vector4(993.46, 2107.44, 60.47, 331.37),
            --vector4(972.6, 2091.2, 54.99, 345.93),
        }
    },
    {
        name = "D",
        ped = 'ig_ballasog',
        pos = vector4(29.98, -2036.82, 4.61, 30.15),
        vehicle = 'sanchez',
        vehiclePos = vector4(22.8, -2027.66, 5.41, 298.95),
        minPurchase = 1, -- Este es menos exigente
        bodyguardModel = 'g_m_y_ballaeast_01',
        weapon = 'WEAPON_PISTOL',
        bodyguards = {
            vector4(27.49, -2034.54, 5.61, 27.1),
            vector4(28.79, -2033.62, 5.61, 28.39),
            --vector4(-145.35, -1585.2, 34.82, 73.18),
            --vector4(993.46, 2107.44, 60.47, 331.37),
            --vector4(972.6, 2091.2, 54.99, 345.93),
        }
    },

    {
        name = "V",
        ped = 'csb_vagspeak',
        pos = vector4(487.76, -2192.71, 4.92, 243.59),
        vehicle = 'voodoo2',
        vehiclePos = vector4(485.25, -2201.1, 5.92, 326.08),
        minPurchase = 1, -- Este es menos exigente
        bodyguardModel = 'mp_m_g_vagfun_01',
        weapon = 'WEAPON_PISTOL',
        bodyguards = {
            vector4(486.14, -2195.73, 5.92, 171.85),
            vector4(489.36, -2189.5, 5.92, 282.21),
            --vector4(-145.35, -1585.2, 34.82, 73.18),
            --vector4(993.46, 2107.44, 60.47, 331.37),
            --vector4(972.6, 2091.2, 54.99, 345.93),
        }
    },

-- vector4(1599.03, -1710.99, 88.13, 26.26)
    {
        name = "Bukele",
        ped = 'g_m_y_salvaboss_01',
        pos = vector4(1604.74, -1704.45, 87.14, 120.99),
        vehicle = 'bison',
        vehiclePos = vector4(1599.03, -1710.99, 88.13, 26.26),
        minPurchase = 1, -- Este es menos exigente
        bodyguardModel = 'g_m_y_salvagoon_01',
        weapon = 'WEAPON_PISTOL',
        bodyguards = {
            vector4(1603.79, -1707.43, 88.13, 125.04),
            vector4(1602.23, -1704.17, 88.13, 117.27),
            --vector4(-145.35, -1585.2, 34.82, 73.18),
            --vector4(993.46, 2107.44, 60.47, 331.37),
            --vector4(972.6, 2091.2, 54.99, 345.93),
        }
    },

}