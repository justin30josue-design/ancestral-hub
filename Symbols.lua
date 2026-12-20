--[[
    Symbols.lua  |  Prismatic Hub: iconos (simbolos de Cascade UI, solo los que usa la interfaz)
    Cascade UI trae mas de 7000 simbolos (450 KB). Aqui van unicamente los necesarios, asi la descarga pesa casi nada.
    El script lo descarga al arrancar y se lo pasa a EgoUI (Symbols = ...). Si no se puede descargar, la interfaz
    funciona igual, solo que sin iconos.

    Para anadir un icono: copia la linea con ese nombre desde src/modules/symbols.luau del repo de Cascade UI.
    Uso en EgoUI:  win:AddTab("Combat", {Icon = "bolt"})
]]
return {
    -- pestanas
    bolt            = "rbxassetid://112193227421813",
    scope           = "rbxassetid://114797558688010",
    shield          = "rbxassetid://140526681233529",
    sparkles        = "rbxassetid://105054419961789",
    eye             = "rbxassetid://111055543166389",
    gamecontroller  = "rbxassetid://136899701592916",
    gearshape       = "rbxassetid://127735318557062",
    paintpalette    = "rbxassetid://138490319699379",
    -- sub-pestanas
    document        = "rbxassetid://124796793806383",
    -- barra de titulo y navegacion
    chevronRight    = "rbxassetid://78578344679238",
    chevronLeft     = "rbxassetid://120112805068615",
    sidebarLeft     = "rbxassetid://71643705896266",
    magnifyingglass = "rbxassetid://91129038063259",
}
