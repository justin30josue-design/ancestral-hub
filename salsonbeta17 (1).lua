--[[
    beta18: Magnet Blend (from A2), Target = Head / Neck / Torso (Auto removed), EN / ES texts for the new options
    beta19: Pull Speed Y, Frog Jump + Lock-On (from Ego Dash Hub), Lock button, Dash Cancel style (Y and Dash Cancel style removed in beta21)
    beta20: removed Fixed Time / Start Burst / Chase Boost / Dash Stop
    beta22: Auto Block moved to a module (modules/AutoBlock.lua in the repo) that loads on demand
    beta23: Anti-Gravity while pulling; Zero Velocity On Snap (snap within range = all speed 0, else dash speed 0)
    beta24: Snap Range slider (0.1 steps) for Zero Velocity On Snap; Pull Duration in 0.01 steps; animated/video background removed
    beta25: Zero Velocity Mode (All / Linear / Horizontal / Angular) + Zero Hold Frames (keeps the zero velocity for extra frames after the snap)
            Freeze -Y; Teleport mode removed; Magnetic V1 (AssemblyLinearVelocity) / V2 (LinearVelocity) / V3 (VectorForce); Natural Pull
    beta30: UI rework (EgoUI 1.7): Cascade-style sidebar with collapsible sections, tabs and sub-tabs (active one highlighted with the theme accent), title bar with
            sidebar toggle / back / forward / search; tabs renamed (Combat, Targeting, Defense, Automation, Visuals, Fun, Settings, Appearance); header icon and
            version text removed; island follows the UI theme background; sliders ignore vertical swipes; floating open button image per theme (Icons/<Theme>.png);
            Cosmetics.lua (Headless / Korblox), Fonts.lua (font engine) and Symbols.lua (Cascade icons) are now on-demand modules; PULL button lives in EgoUI;
            EgoUI saves settings + plays sounds + formats values, so every option is one line
    beta29: the island no longer opens the quick card while the UI is open (it just closes the UI); "Open panel" removed from the quick card, the UI opens
            with a floating image button (asset 134196336534219, draggable); quick card background follows the UI theme; new Fun tab: Headless / Korblox
            (moved from Visuals) + floating Dash Cancel button (size / roundness / transparency without touching the border / on-off / lock position;
            modes Normal, Velocity 0 (uses the pull's Zero Velocity Mode), Both = both at once); old ClaudeMaxxing_* files are deleted from the
            (EgoUI / Lang / AutoBlock / AutoDash download on every load and the old copies are deleted): only PrismaticHub_v8.json stays
    beta30: Magnetic V5 (LineForce: magnet-like pull toward a point, Responsiveness + Side Grip) / V6 (RopeConstraint: a winch reels you in on a rope
            tied to the target, Winch Force + optional visible rope)
    beta28: Magnetic V4 (SpringConstraint); Dash Profile gets Start Speed / Peak Hold / Stepped Decay / Tick Rate / Brake Curve / Power
    beta27: Auto Dash moved to a module (AutoDash.lua in the repo, loads on demand; shares one loader with Auto Block); the pull noclip uses
            NoCollisionConstraint pairs (you x target) instead of turning CanCollide off (Noclip Method in Settings picks which)

    beta31: Magnetic V7 (dash-curve pull, no Dash Profile): keeps the dash's own speed (read from the dash curve at the moment of the pull), redirects it to the
            target and ADDS Pull Speed as an extra impulse; everything brakes with the dash's stepped decay (x0.95 per 1/60 s tick, then the dash's final
            stepped brake). New Settings > General > Sync ON / OFF (V7 locked to the dash clock / V7 from your current speed)

    beta32: Anti-Gravity and Freeze -Y removed. New Max Force types (Smooth 1e5 / Default 1e6 / Aggressive 1e7 / Extreme 1e8 / Infinite / Dash) x a Max Force
            multiplier (x2 on Default = 2e6); the force now applies on X, Y and Z (Magnetic V2 / V7)

    beta33: PULL REBUILD. Only three pulls are left: Magnetic V1 (AssemblyLinearVelocity), Magnetic V2 (LinearVelocity constraint)
            and Strength V1 (Ego Dash Hub: its own speed = Pull Strength, 15-100 step 1). Pull V3-V7, Dash Profile, Line of Sight, Magnet Damping
            and the Trajectory / Sweep detections are gone. All three aim with IK (analytic intercept + turn limit + reach limit).
            Pull Detection: Facing (kept) or the new Raycast (ray along the dash, must
            touch the enemy within Check Length = 1.5 studs, one ray every Raycast Interval frames, default 2). Settings > General > Pull: Sync ON / OFF,
            Detection Mode, Raycast Interval. PullDetect.lua is no longer needed.
    beta41: SCRIPTS: pestana nueva con un cargador de scripts externos (ScriptLoader.list): Masterstrap V4 (movido desde Visuals) y Ghost Hub, que pide pulsar LOAD dos veces
            en 5 s porque esta ofuscado y no se puede revisar
    beta40: HITBOX EXPANDER (Hitbox.lua v3): agranda HRP / cabeza / torso de los demas EN TU PANTALLA, con On / Off y ajustes (tamano, alto, transparencia, color, material,
            partes, CanCollide, equipo, muertos, distancia maxima, frecuencia); guarda los valores originales y los devuelve al apagarlo
    beta39: STRENGTH V2 / V3: la velocidad depende de la distancia (V2 rapido lejos y lento cerca; V3 lento lejos y rapido cerca) con Distance Intensity,
            Pull Strength como intensidad de velocidad y limites Min Speed / Max Speed
    beta38: META UNICA (goalLift: Height Clearance + Land Height + altura de Land On Top; la usan deteccion, aim, snap y velocity 0; Land Height cuenta aunque Land On Top este OFF);
            la Y la escribe un solo sistema (con Vertical Impulse, el impulso); el snap ya no mueve la camara; se quita Zero Hold Frames y entra Smooth Velocity To 0 con su
            intensidad; Fixed Goal (meta fija estilo Ego Dash Hub, solo Strength V1, apagado por defecto)
    beta37: GUARDADO: las filas del panel ahora guardan solos los ajustes (antes EgoUI no guardaba las filas cuyo Table es el Config, asi que Pull Speed y casi todo
            solo se guardaba si otra cosa llamaba a saveSettings despues); el guardado ya no se rompe por un valor raro. Land Height: ajuste fino de Land On Top
    beta36: LAND ON TOP: el pull te deja encima del objetivo (Magnetic 2.5 studs sobre el torso, Strength de pie sobre su torso como Ego Dash Hub) con un IK vertical
            que sube / baja a la vez que avanzas; antes terminabas a la altura de su torso y caias al acabar el pull. Toggle en Tuning, ON por defecto
    beta35: IK / slerp: el giro del IK es un slerp plano (atan2 / cos / sin, sin CFrame) en los tres pulls; el IK calcula el tiempo de contacto con la velocidad
            real del frame anterior; Inertia suma la velocidad del objetivo (feedforward) para seguir pegado a uno que corre
    beta34: PULL REBUILD v2 (correcciones al beta33): Magnetic V1 / V2 usan Pull Speed (ya no la velocidad del dash); Braking (stepped decay del dash)
            ON / OFF, apagado por defecto; Strength V1 recibe el Smooth End de Ego Dash Hub y gira la direccion con slerp (CFrame:Lerp); vuelven
            Deceleration / Smooth / Curve / Flow / Natural Pull / Magnet Blend (solo se queda fuera el Pull Damping del Blend)

    beta42: EGO PIVOT (Combat > Pull): PivotTo solo al llegar al Pivot Range (0.1 - 2 studs). Off (por defecto) / Pull + Pivot (corre el pull que
            elegiste y al entrar en rango hace el pivot) / Pivot Only (sin pull: espera hasta Pivot Wait a que te acerques). Editor 3D del punto
            del pivot en PivotEditor.lua (modulo bajo demanda)
    beta43: INTERFAZ NUEVA: NeverloseUI.lua (widgets de Neverlose Reloaded + tactil) sustituye a EgoUI. Deslizar para bajar en paginas y menu,
            mantener el dedo sobre una fila muestra su descripcion, los sliders se mueven arrastrando de lado
    beta44: Strength V2 / V3 se unen en Strength V1: Speed Curve (Far Fast por defecto = rapido lejos y lento cerca / Near Fast). PIVOT: Pivot Only usa la
            deteccion Facing dentro de Window Start - Window End (se quita Pivot Wait), el PivotTo siempre cancela el dash y pone la velocidad a 0, y entra Pivot Intensity
    beta45: EGO PHYSICS (EgoPhysics.lua): modo de pull con fisica propia en 3D, curvas, Max Speed y reporte de correlacion
    beta46: EGO PHYSICS: pegado al llegar (velocidad del enemigo 1-100%), curvas Expo / Sine y Arc Height

    Original logic: Astral (@lanzintherandom)  |  Made by Ego
    UI: NeverloseUI (loaded from GitHub)

    Keys (rebindable in Settings):
      H           show / hide panel
      Ctrl + E    master on / off
      E           pull to nearest player / NPC
      Q           cancel dash
      T           lock-on toggle (rebindable)
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local TweenService     = game:GetService("TweenService")
local SoundService     = game:GetService("SoundService")
local Debris           = game:GetService("Debris")
local Lighting         = game:GetService("Lighting")
local StarterGui       = game:GetService("StarterGui")
local HttpService      = game:GetService("HttpService")
local Workspace        = game:GetService("Workspace")
local Terrain          = Workspace:FindFirstChildOfClass("Terrain")

local env = (getgenv and getgenv()) or _G
if env.__PrismaticHubUnload then pcall(env.__PrismaticHubUnload) end
if env.__ClaudeMaxxingUnload then pcall(env.__ClaudeMaxxingUnload) end -- copia cargada con el nombre viejo (antes de renombrar)

local player = Players.LocalPlayer
local C = Color3.fromRGB
local alive = true

-- ==================== WEBHOOK GUARD & LOGGER ===================
-- ==================== WEBHOOK GUARD & LOGGER ===================
local WebhookURL = "https://discord.com/api/webhooks/1568761439487922306/T6nZp4M2djsLagcyKSnwsqGDzeAeOZh-Jcu9jvvn5o0rLPy4yRVjLfLnGjZ2vrDWsVjT"
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request

if not httpRequest then
    return -- Si el exploit no soporta peticiones HTTP, se detiene
end

local payload = HttpService:JSONEncode({
    embeds = {{
        title = "🚀 Prismatic Hub V8.0 - Execution Log",
        color = 5814783,
        fields = {
            {name = "👤 Username",     value = player.Name,             inline = true},
            {name = "🏷️ Display Name", value = player.DisplayName,      inline = true},
            {name = "🆔 User ID",      value = tostring(player.UserId), inline = true}
        },
        timestamp = DateTime.now():ToIsoDate()
    }}
})

local success, response = pcall(function()
    return httpRequest({
        Url = WebhookURL,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json"
        },
        Body = payload
    })
end)

if not success or not response or (response.StatusCode ~= 200 and response.StatusCode ~= 204) then
    return
end

-- ==================== KILL SWITCH (silencioso) ===================
-- Lee kill.json del repo. {"kill": true} apaga el script en TODOS; {"blocked": ["beta18"]} apaga solo esas versiones.
-- No escribe nada en la consola (todo va dentro de pcall) y si falla la red / el JSON / el repo, el script SIGUE funcionando.
local SCRIPT_VERSION = "beta23"
local KILL_URL = "https://raw.githubusercontent.com/justin30josue-design/ancestral-hub/main/kill.json"

local function killSwitchOn()
    local ok, dead = pcall(function()
        local res = httpRequest({
            Url = KILL_URL .. "?t=" .. tostring(os.time()), -- el ?t= esquiva la cache de GitHub
            Method = "GET",
            Headers = {["Cache-Control"] = "no-cache"},
        })
        if not res or res.StatusCode ~= 200 or type(res.Body) ~= "string" then return false end
        local data = HttpService:JSONDecode(res.Body)
        if type(data) ~= "table" then return false end
        if data.kill == true then return true end
        if type(data.blocked) == "table" then
            for _, v in ipairs(data.blocked) do
                if v == SCRIPT_VERSION then return true end
            end
        end
        return false
    end)
    return ok and dead == true
end

if killSwitchOn() then return end -- apagado antes de crear nada

task.spawn(function()
    while alive do
        task.wait(60)
        if not alive then return end
        if killSwitchOn() then
            -- el unload se define mas abajo: se espera a que exista (por si el aviso llega mientras el script aun carga)
            for _ = 1, 40 do
                local unloadFn = env.__PrismaticHubUnload
                if unloadFn then pcall(unloadFn) return end
                task.wait(0.5)
            end
            alive = false
            return
        end
    end
end)

-- =====================================================================
-- =====================================================================
local SAVE_FILE = "PrismaticHub_v8.json"
local OLD_SAVE_FILE = "ClaudeMaxxing_v8.json" -- archivo de ajustes de antes del cambio de nombre
local S = {
    -- targetPart (multi): set {Head = true, Neck = true, Torso = true}. Con varios apunta al PUNTO MEDIO de las partes elegidas
    enabled = true, dashCancel = true, deceleration = true, targetPart = {Torso = true},
    -- Land On Top: el pull te deja ENCIMA del objetivo (Magnetic V1 / V2: 2.5 studs sobre el torso, 1.5 sobre la cabeza; Strength V1: de pie sobre su torso,
    -- como Ego Dash Hub) en vez de a la altura de su torso, y la velocidad vertical te sube / baja hasta ahi a la vez que avanzas. Height Clearance se suma.
    -- OFF = como antes (meta a la altura del torso + Height Clearance, la Y la lleva solo Vertical Impulse).
    landOnTop = true, landAdjust = -1, -- landAdjust: ajuste fino de la altura de aterrizaje en studs (negativo = mas bajo, positivo = mas alto)
    -- mode: "Magnetic V1" (AssemblyLinearVelocity directo, a Pull Speed) / "Magnetic V2" (LinearVelocity, a Pull Speed) /
    -- "Strength V1" (Ego Dash Hub: velocidad propia = pullStrength). Los tres apuntan con IK; el frenado con el stepped decay es opcional (brake).
    -- Pull V3-V7 ya no existen: los guardados con uno de ellos (y los antiguos "Magnetic" / "Teleport") pasan a V2.
    mode = "Magnetic V2",
    -- Strength V1: su propia velocidad (studs/s), de 15 a 100 de 1 en 1
    pullStrength = 35,
    -- Smooth End (de Ego Dash Hub, solo Strength V1): el pull se apaga con smoothstep en el ultimo 35% de Pull Duration y se suaviza a menos de 1 stud
    smoothEnd = true,
    -- Braking (stepped decay de los tres pulls): la velocidad baja x0.95 cada tick de 1/60 s y termina con el frenazo final en escalones. Apagado por defecto.
    brake = false,
    -- Sync (Settings > General > Pull), solo cuenta con Braking ON:
    --   ON  = los escalones caen en los mismos ticks que los de tu dash (reloj del dash)
    --   OFF = los escalones se cuentan desde que empieza el pull
    sync = true,
    -- Natural Pull: aceleracion limitada + frenado continuo hacia el objetivo (ver step). naturalAmount 0-100 = lo suave que es.
    natural = true, naturalAmount = 40,
    -- Smooth: mezcla el perfil lineal con una curva (Curve). smoothAmount = intensidad
    smooth = true, smoothAmount = 50,
    -- Magnet Blend (adaptado de A2): la velocidad del pull se mezcla con la que ya llevas. magnetSmooth = % de mezcla por frame a 60 FPS.
    -- (el Pull Damping se elimino: la mezcla ya no amortigua)
    magnetBlend = true, magnetSmooth = 60,
    -- Flow: suaviza la DIRECCION (curvas naturales si el objetivo se mueve) y la aceleracion inicial. 0 = apagado, 100 = lo mas fluido.
    flow = 50,
    -- Curve: forma del arranque y del frenado cuando Smooth esta ON (Linear / In / Out / In-Out / Expo)
    curve = "In-Out",
    manualPullVisible = true, manualPullLocked = false, manualPullSize = 64,
    manualPullPosX = 0.84, manualPullPosY = 0.66,
    buttonTransparency = 0.08, roundness = 28,
    range = 6.5, pullSpeed = 160, pullDuration = 0.3, noclipExtra = 0.12, heightClearance = 0,
    windowStart = 0.18, windowEnd = 0.80, stickDistance = 6.5,
    checkLength = 1.5, checkWidth = 6,
    fpsBoost = false,
    headless = false, korblox = false,
    fontsEnabled = true, fontSelected = "", fontSize = 100,
    -- Solo se cambian desde aqui (no estan en la UI ni se guardan): hideGhosts, tpSnap
    hideGhosts = true, predictTarget = true,
    tpSnap = true,
    platform = true, platformY = 0, -- platformY = studs hacia abajo
    -- Noclip por partes: con noclipAll encendido se atraviesa con todo el cuerpo (como antes)
    -- noclipMethod: "NoCollisionConstraint" = solo dejas de chocar con el objetivo (el suelo y las paredes siguen igual);
    --               "CanCollide" = como antes, las partes elegidas atraviesan todo mientras dura el pull
    noclipMethod = "NoCollisionConstraint",
    noclipAll = true, noclipHead = true, noclipTorso = true, noclipRoot = true,
    noclipArms = true, noclipLegs = true, noclipAccessories = true,
    -- Inercia: al terminar el pull sigue empujando hacia el objetivo y baja a 0
    inertia = false, inertiaAmount = 30, inertiaTime = 0.15,
    -- Frog Jump (de Ego Dash Hub): saltos extra en el aire justo despues del pull
    frogJump = true, frogWindow = 0.8, frogJumps = 2, frogPower = 1,
    -- Lock-On (de Ego Dash Hub): gira SOLO el personaje hacia el objetivo, la camara no se toca. Sin "Lock Duration":
    -- el lock se mantiene hasta soltarlo (boton / tecla), salir del rango, perder el objetivo, hacer otro pull o moverte (lockCancelOnMove).
    lockOn = false, lockDelay = 0.1, lockSpeed = 16, lockRange = 25, lockCancelOnMove = true, lockKey = "T",
    lockButtonVisible = true, lockButtonLocked = false, lockButtonSize = 64, lockButtonPosX = 0.84, lockButtonPosY = 0.50,
    -- Boton de imagen que abre / cierra la UI (la isla ya no la abre): tamano en px, posicion fija o arrastrable
    openBtnSize = 56, openBtnLocked = false, openBtnPosX = 0.06, openBtnPosY = 0.22,
    -- Boton Dash Cancel flotante (pestana Fun). dcMode: "Normal" = dashCancel de siempre | "Velocity 0" = pone a 0 segun Zero Velocity Mode del pull | "Both" = los dos
    -- La transparencia (dcButtonTransparency) es solo del fondo: el borde no cambia.
    dcButtonVisible = true, dcButtonLocked = false, dcButtonSize = 64, dcButtonRoundness = 28, dcButtonTransparency = 0.08,
    dcButtonPosX = 0.84, dcButtonPosY = 0.34, dcMode = "Normal",
    -- Max Force (Magnetic V2, el que se aplica con un LinearVelocity): fuerza maxima del constraint en X, Y y Z.
    --   maxForceType = Smooth 1e5 / Default 1e6 / Aggressive 1e7 / Extreme 1e8 / Infinite (sin limite) / Dash (el limite del constraint del dash del juego)
    --   maxForceMult = multiplicador del valor del tipo (x2 sobre Default = 2e6). Infinite lo ignora.
    --   En Y el constraint sostiene tu altura (velocidad vertical = Impulse Lift) y se suelta mientras subes (salto / Frog Jump).
    maxForceType = "Default", maxForceMult = 1,
    -- Y Debug Log: durante cada pull anota por frame la altura, la velocidad vertical, el estado del Humanoid y si tu cliente simula el root
    -- (RecvAge = 0). El log del ultimo pull se guarda en PrismaticHub_Y_log.txt y el boton "Copy Y Log" lo copia.
    yDebug = false,
    -- Vertical Impulse: cada paso de fisica del pull se da un impulso hacia arriba (ApplyImpulse) que frena
    -- la caida y cancela la gravedad de ese paso, asi no te hundes. vImpulsePower = % de la caida que cancela cada impulso (100 = nunca bajas),
    -- vImpulseLift = velocidad vertical (studs/s) que se mantiene (0 = solo sostiene tu altura). Subir (salto / Frog Jump) no se toca.
    vImpulse = true, vImpulsePower = 100, vImpulseLift = 0,
    -- Zero Velocity On Snap: con snap (a <= snapRange studs) toda tu velocidad a 0; sin snap (fuera de ese rango) "dash velocity a 0"
    -- snapRange = rango del snap / tp en studs (se ajusta de 0.1 en 0.1 desde la UI)
    snapZeroVel = true, snapRange = 0.1,
    -- zeroVelMode (multi) = que se pone a 0 con snap; elige una o varias: Horizontal (X/Z) / Vertical (Y) / Angular (giro)
    -- (los 3 = lo que antes era "All"; Horizontal + Vertical = lo que antes era "Linear")
    zeroVelMode = {Horizontal = true, Vertical = true, Angular = true},
    -- Smooth Velocity To 0 (reemplaza a Zero Hold Frames): al terminar el pull la velocidad X/Z baja poco a poco (smoothstep, como Smooth End) en vez de
    -- caer de golpe a 0. smoothZeroAmount = intensidad 0-100 %: duracion de la bajada (30 a 300 ms) y deslizamiento maximo tras el snap (0.25 a 1.5 studs).
    smoothZero = true, smoothZeroAmount = 50,
    -- Fixed Goal (solo Strength V1, estilo Ego Dash Hub): el punto al que te tira se fija al empezar el pull (no persigue al objetivo ni usa el adelanto del IK)
    fixedGoal = false,
    -- Ego Pivot (PivotTo): "Off" | "Pull + Pivot" | "Pivot Only". Se dispara al estar a pivotRange studs (horizontal) de la meta del pull.
    -- pivotX / Y / Z = donde caes respecto a esa meta, en studs: derecha / arriba / delante del objetivo (se editan en el editor 3D)
    egoPivot = "Off",
    pivotRange = 1,
    pivotIntensity = 100, -- % del camino hasta el punto del pivot que recorre el PivotTo (100 = exacto en el punto)
    pivotX = 0, pivotY = 0, pivotZ = 0,
    -- Strength V1, velocidad segun la distancia. strCurve: "Far Fast" = rapido lejos y lento cerca | "Near Fast" = lento lejos y rapido cerca.
    -- Velocidad base = Pull Strength. strDistIntensity (0-100 %) = cuanto cambia con la distancia (0 = velocidad constante, con Deceleration / Smooth).
    -- strMinSpeed / strMaxSpeed = limites de velocidad (studs/s).
    strCurve = "Far Fast", strDistIntensity = 60, strMinSpeed = 8, strMaxSpeed = 120,
    -- strSpeedMode: "Intensity" = la ley de arriba | "Near / Far" = tu eliges la velocidad lejos (al salir) y cerca (al llegar)
    strSpeedMode = "Intensity", strFar = 55, strNear = 15,
    -- strVel = como se aplica la velocidad de Strength V1
    strVel = "AssemblyLinearVelocity",
    -- Ego Physics (EgoPhysics.lua): curva del recorrido, tope de velocidad y aviso con el error real al terminar
    physCurve = "Far Fast", physMaxSpeed = 120, physReport = true, physArc = 0,
    -- pegado: "Off" | "Timed" | "Always"; al llegar a physStickAt studs suma physEnemyPct % de la velocidad del enemigo
    physStick = "Off", physStickAt = 0.5, physStickTime = 1, physEnemyPct = 100, physCorrect = 25, physBreak = 10,
    -- Pull Force: LinearVelocity en X, Y y Z (nunca suelta la Y). Usa Pull Speed y Max Force. pfGain = lo seco que frena al llegar.
    pfGain = 15,
    autoBlock = false, abM1 = true, abDash = true, abPunches = true, abWhirlwind = true, abCloth = true,
    abFacing = true, abAutoM1 = false, abRotate = false, abRotateMethod = "BodyGyro", abNetFlags = true,
    -- Instant Stop: al ponerse la velocidad en 0 el pull termina en ese mismo instante (sin esperar frames)
    instantStop = true,
    -- Auto Dash (pestana Auto Dash): al detectar tu animacion de uppercut (10503381238) dispara el remoto del dash tras autoDashDelay s,
    -- y no vuelve a dispararlo hasta que pasen autoDashCooldown s (0-7). autoJump: ademas salta tras autoJumpDelay s.
    autoDash = false, autoDashDelay = 0, autoDashCooldown = 6, autoJump = false, autoJumpDelay = 0, autoJumpPower = 50,
    -- Absolute Sync (AbsoluteSync.lua): adelanta tu personaje segun tu ping para que la sincronizacion se sienta mas pegada. Se carga al arrancar.
    -- absSyncXZ / absSyncY = multiplicador horizontal / vertical, absSyncLerp = suavizado (0-1, mas alto = mas rapido)
    absSync = true, absSyncXZ = 1, absSyncY = 1, absSyncLerp = 0.05,
    -- Hitbox (Hitbox.lua): colliders invisibles pegados a los demas jugadores. Se carga al arrancar.
    hitbox = true,
    -- Hitbox Expander (Hitbox.lua v3): agranda las partes de los demas jugadores EN TU PANTALLA. Apagado por defecto.
    --   hbxSize = ancho / fondo, hbxHeight = alto (studs); hbxTransparency 0-1 (1 = invisible); hbxColor / hbxMaterial; hbxParts = set {HumanoidRootPart, Head, Torso};
    --   hbxCanCollide; hbxTeamCheck = salta a tus companeros; hbxSkipDead; hbxRange = distancia maxima (0 = sin limite); hbxRate = frames entre pasadas
    hbxOn = false, hbxSize = 30, hbxHeight = 30, hbxTransparency = 1, hbxColor = "White", hbxMaterial = "Plastic",
    hbxParts = {HumanoidRootPart = true}, hbxCanCollide = false, hbxTeamCheck = false, hbxSkipDead = true, hbxRange = 0, hbxRate = 2,
    -- Pull Detection: cuando arranca el pull tras el dash. detectMode = "Facing" (la caja de siempre: Check Length x Check Width) o "Raycast"
    -- (un rayo a lo largo de tu dash; solo cuenta si toca al objetivo a <= Check Length studs). raycastInterval = cada cuantos frames se lanza el rayo.
    detectMode = "Facing", raycastInterval = 2,
    -- Presets de la isla (toca la isla): preset = el activo; presets = lo que guardaste manteniendo pulsado un chip (si no, los de fabrica)
    preset = "", presets = {},
    -- Idioma de la interfaz: "English" (por defecto) o "Spanish"; se cambia en Settings
    language = "English",
    pingComp = true, pingCompAmount = 100,
    -- Visual Clones (Clones.lua): copia del enemigo en su posicion predicha; el real no se mueve
    cloneVisual = false, cloneRange = 80, cloneMax = 10, cloneTeamCheck = false, cloneSmooth = true, cloneSmoothDelay = 60,
    -- Apariencia (las gestiona EgoUI; Blur apagado por defecto para no tapar el juego)
    Theme = "Neverlose", Pattern = "None", Transparency = 0.02, Blur = false, BlurAmount = 10, UIScale = 1, Corner = 10,
    Animations = true, Sheen = false, lookVersion = 0, Notify = true, Island = true,
    audio = "Cybernetic",
    guiKey = "H", masterKey = "E", pullKey = "E", cancelKey = "Q",
    targetAnimations = {
        ["10479335397"] = true,
        ["13380255751"] = true,
    },
}
local PERSIST = {
    "dashCancel", "mode", "targetPart",
    "manualPullVisible", "manualPullLocked", "manualPullSize", "manualPullPosX", "manualPullPosY",
    "buttonTransparency", "roundness",
    "range", "pullSpeed", "pullDuration", "noclipExtra", "heightClearance",
    "windowStart", "windowEnd", "stickDistance", "checkLength", "checkWidth",
    "Theme", "Pattern", "PatternStrength", "Transparency", "Blur", "BlurAmount", "UIScale", "Corner", "Animations", "Sheen", "Notify", "Island", "audio",
    "guiKey", "masterKey", "pullKey", "cancelKey",
    "fontsEnabled", "fontSelected", "fontSize", "predictTarget", "pingComp", "pingCompAmount", "platform", "platformY",
    "noclipMethod", "noclipAll", "noclipHead", "noclipTorso", "noclipRoot", "noclipArms", "noclipLegs", "noclipAccessories",
    "inertia", "inertiaAmount", "inertiaTime", "instantStop",
    "landOnTop", "landAdjust", "pullStrength", "sync", "smoothEnd", "brake", "deceleration", "smooth", "smoothAmount", "natural", "naturalAmount", "magnetBlend", "magnetSmooth", "flow", "curve", "maxForceType", "maxForceMult", "yDebug", "vImpulse", "vImpulsePower", "vImpulseLift", "snapZeroVel", "snapRange", "zeroVelMode", "smoothZero", "smoothZeroAmount", "fixedGoal", "egoPivot", "pivotRange", "pivotIntensity", "pivotX", "pivotY", "pivotZ", "strDistIntensity", "strMinSpeed", "strMaxSpeed", "strCurve", "strSpeedMode", "strVel", "strFar", "strNear", "pfGain", "physCurve", "physMaxSpeed", "physReport", "physArc", "physStick", "physStickAt", "physStickTime", "physEnemyPct", "physCorrect", "physBreak",
    "autoBlock", "abM1", "abDash", "abPunches", "abWhirlwind", "abCloth", "abFacing", "abAutoM1", "abRotate", "abRotateMethod", "abNetFlags",
    "frogJump", "frogWindow", "frogJumps", "frogPower",
    "lockOn", "lockDelay", "lockSpeed", "lockRange", "lockCancelOnMove", "lockKey",
    "lockButtonVisible", "lockButtonLocked", "lockButtonSize", "lockButtonPosX", "lockButtonPosY",
    "openBtnSize", "openBtnLocked", "openBtnPosX", "openBtnPosY",
    "dcButtonVisible", "dcButtonLocked", "dcButtonSize", "dcButtonRoundness", "dcButtonTransparency", "dcButtonPosX", "dcButtonPosY", "dcMode",
    "language",
    "autoDash", "autoDashDelay", "autoDashCooldown", "autoJump", "autoJumpDelay", "autoJumpPower",
    "absSync", "absSyncXZ", "absSyncY", "absSyncLerp", "hitbox", "hbxOn", "hbxSize", "hbxHeight", "hbxTransparency", "hbxColor", "hbxMaterial", "hbxParts", "hbxCanCollide", "hbxTeamCheck", "hbxSkipDead", "hbxRange", "hbxRate", "detectMode", "raycastInterval",
    "cloneVisual", "cloneRange", "cloneMax", "cloneTeamCheck", "cloneSmooth", "cloneSmoothDelay",
    "preset", "presets", "lookVersion",
}

-- Ajustes: si ya existe el archivo nuevo se usa ese; si no, se lee el archivo viejo (ClaudeMaxxing_v8.json), se cargan TODOS sus
-- ajustes aqui y se copia al archivo nuevo para que desde ahora se guarde ahi (el viejo no se toca ni se borra).
pcall(function()
    if not (isfile and readfile) then return end
    local path = nil
    if isfile(SAVE_FILE) then
        path = SAVE_FILE
    elseif isfile(OLD_SAVE_FILE) then
        path = OLD_SAVE_FILE
    end
    if path then
        local raw = readfile(path)
        local data = HttpService:JSONDecode(raw)
        if path == OLD_SAVE_FILE and writefile then pcall(writefile, SAVE_FILE, raw) end
        if type(data.v7Sync) == "boolean" then S.sync = data.v7Sync end -- el Sync de antes (era solo de V7) pasa a ser el de los tres pulls
        for _, k in ipairs(PERSIST) do
            local dv = data[k]
            if dv ~= nil then
                if typeof(dv) == typeof(S[k]) then
                    S[k] = dv
                elseif typeof(dv) == "string" and typeof(S[k]) == "table" then
                    S[k] = {[dv] = true} -- guardados antiguos de un solo valor (targetPart / zeroVelMode): pasan a set
                end
            end
        end
        -- beta44: Strength V2 / V3 (en los ajustes y en tus presets) pasan a Strength V1 con su Speed Curve y sus velocidades
        local function fromOld(old, new)
            local v = (old.mode == "Strength V2" and "V2") or (old.mode == "Strength V3" and "V3")
            if not v then return end
            new.mode = "Strength V1"
            new.strCurve = v == "V3" and "Near Fast" or "Far Fast"
            local vel = old["str" .. v .. "Vel"]
            if vel == "AssemblyLinearVelocity" or vel == "LinearVelocity" then
                new.strVel = vel
            else
                new.strSpeedMode = "Intensity" -- "Default" ignoraba Near / Far
            end
            new.strFar = tonumber(old["str" .. v .. "Far"]) or new.strFar
            new.strNear = tonumber(old["str" .. v .. "Near"]) or new.strNear
        end
        fromOld(data, S)
        if type(S.presets) == "table" then
            for _, p in pairs(S.presets) do
                if type(p) == "table" then fromOld(p, p) end
            end
        end
    end
end)

-- Los ajustes NO se pierden: arriba ya se copiaron a PrismaticHub_v8.json, y el json viejo solo se borra si el nuevo existe.
pcall(function()
    if not (isfile and delfile) then return end
    local configKept = false
    if isfile(SAVE_FILE) then
        local okR, txt = pcall(readfile, SAVE_FILE)
        configKept = okR and type(txt) == "string" and #txt > 2
    end
    local function wipe(path)
        path = tostring(path)
        local base = path:match("([^/\\]+)$") or path
        if base == OLD_SAVE_FILE and not configKept then return end -- sin ajustes nuevos guardados: el viejo se queda
        if isfile(path) then pcall(delfile, path) end
    end
    -- copias de scripts guardadas por versiones anteriores: ya no se guardan mas (se descargan en cada carga), asi que se borran.
    -- LO UNICO que se queda en la carpeta es la configuracion: PrismaticHub_v8.json.
    for _, name in ipairs({
        OLD_SAVE_FILE, "ClaudeMaxxing_AutoBlock.lua", "ClaudeMaxxing_AutoDash.lua", "ClaudeMaxxing_Lang.lua", "ClaudeMaxxing_EgoUI.lua",
        "EgoUI_cache.lua", "PrismaticHub_Lang.lua", "PrismaticHub_AutoBlock.lua", "PrismaticHub_AutoDash.lua", "PrismaticHub_EgoUI.lua",
    }) do
        wipe(name)
    end
    if type(listfiles) == "function" then -- cualquier otro ClaudeMaxxing_* suelto en la raiz
        local okL, list = pcall(listfiles, "")
        if okL and type(list) == "table" then
            for _, path in ipairs(list) do
                local base = tostring(path):match("([^/\\]+)$")
                if base and isfile(path) then
                    local oldName = base:sub(1, 13) == "ClaudeMaxxing"
                    -- cualquier otra copia de script (PrismaticHub_*.lua) tambien: solo se queda la configuracion (SAVE_FILE)
                    local strayScript = base:sub(1, 12) == "PrismaticHub" and base ~= SAVE_FILE and base:sub(-4) == ".lua"
                    if oldName or strayScript then wipe(path) end
                end
            end
        end
    end
end)

-- Look nuevo (estilo Neverlose): se aplica una sola vez encima de los ajustes guardados; luego puedes cambiarlo en Appearance
if S.lookVersion < 3 then
    S.lookVersion, S.Theme, S.Pattern, S.Transparency, S.Corner, S.Sheen = 3, "Neverlose", "None", 0.02, 10, false
end

-- Multi-select: targetPart y zeroVelMode son sets {Opcion = true}. Se limpian opciones desconocidas y siempre queda al menos una.
-- ("Auto" ya no existe como Target; "All" / "Linear" de Zero Velocity Mode se convierten en sus equivalentes.)
do
    local function normSet(v, valid, default)
        local out, any = {}, false
        if type(v) == "table" then
            for _, name in ipairs(valid) do
                if v[name] == true then out[name] = true any = true end
            end
        end
        if not any then
            for k in pairs(default) do out[k] = true end
        end
        return out
    end
    local z = S.zeroVelMode
    if type(z) == "table" then
        z = table.clone(z)
        if z.All then z.Horizontal, z.Vertical, z.Angular = true, true, true end
        if z.Linear then z.Horizontal, z.Vertical = true, true end
    end
    S.zeroVelMode = normSet(z, {"Horizontal", "Vertical", "Angular"}, {Horizontal = true, Vertical = true, Angular = true})
    S.targetPart = normSet(S.targetPart, {"Head", "Neck", "Torso"}, {Torso = true})
    S.hbxParts = normSet(S.hbxParts, {"HumanoidRootPart", "Head", "Torso"}, {HumanoidRootPart = true})
    local okColor = {White = true, Red = true, Green = true, Blue = true, Purple = true, Yellow = true}
    if not okColor[S.hbxColor] then S.hbxColor = "White" end
    if not (S.hbxMaterial == "Plastic" or S.hbxMaterial == "Neon" or S.hbxMaterial == "ForceField") then S.hbxMaterial = "Plastic" end
    -- Mode: "Teleport" se elimino y "Magnetic" (sin version) era el LinearVelocity de ahora = V2
    -- Rebuild de pulls: solo existen Magnetic V1 / V2 y Strength V1 (los viejos Pull V3-V7 pasan a Magnetic V2); la deteccion es Facing o Raycast (Trajectory / Sweep pasan a Facing)
    if not (S.mode == "Magnetic V1" or S.mode == "Magnetic V2" or S.mode == "Strength V1" or S.mode == "Pull Force" or S.mode == "Ego Physics") then S.mode = "Magnetic V2" end
    S.pfGain = math.clamp(tonumber(S.pfGain) or 15, 5, 40)
    if S.strSpeedMode ~= "Near / Far" then S.strSpeedMode = "Intensity" end
    if S.strVel ~= "LinearVelocity" then S.strVel = "AssemblyLinearVelocity" end
    if S.strCurve ~= "Near Fast" then S.strCurve = "Far Fast" end
    if not (S.physCurve == "Constant" or S.physCurve == "Soft" or S.physCurve == "Near Fast" or S.physCurve == "Expo" or S.physCurve == "Sine") then S.physCurve = "Far Fast" end
    if S.physStick ~= "Timed" and S.physStick ~= "Always" then S.physStick = "Off" end
    S.physEnemyPct = math.clamp(math.floor((tonumber(S.physEnemyPct) or 100) + 0.5), 1, 100)
    S.physMaxSpeed = math.clamp(tonumber(S.physMaxSpeed) or 120, 20, 400)
    if S.detectMode ~= "Facing" and S.detectMode ~= "Raycast" then S.detectMode = "Facing" end
    if S.egoPivot == "Pivot + Pull" then S.egoPivot = "Pull + Pivot" elseif S.egoPivot == "Pivot" then S.egoPivot = "Pivot Only" end
    if S.egoPivot ~= "Pull + Pivot" and S.egoPivot ~= "Pivot Only" then S.egoPivot = "Off" end
    S.pivotRange = math.clamp(tonumber(S.pivotRange) or 1, 0.1, 2)
    S.pivotIntensity = math.clamp(tonumber(S.pivotIntensity) or 100, 10, 100)
    for _, k in ipairs({"pivotX", "pivotY", "pivotZ"}) do S[k] = math.clamp(tonumber(S[k]) or 0, -4, 4) end
    S.pullStrength = math.clamp(math.floor((tonumber(S.pullStrength) or 35) + 0.5), 15, 100)
    S.raycastInterval = math.max(math.floor((tonumber(S.raycastInterval) or 2) + 0.5), 1)
    S.sync = S.sync ~= false
    S.brake = S.brake == true
    S.smoothEnd = S.smoothEnd ~= false
end

if S.abRotateMethod ~= "BodyGyro" and S.abRotateMethod ~= "Camera" then S.abRotateMethod = "BodyGyro" end

local saveToken = 0
local saveWarned = false
local saveNotify = nil -- lo asigna la UI cuando notify existe: avisa una sola vez si no se puede guardar
local function saveSettings()
    if not writefile then
        if saveNotify and not saveWarned then saveWarned = true saveNotify("Settings", "Your executor can't save files: settings won't be kept") end
        return
    end
    saveToken += 1
    local mine = saveToken
    task.delay(0.5, function()
        if mine ~= saveToken then return end
        local out = {}
        for _, k in ipairs(PERSIST) do
            local v = S[k]
            if type(v) == "number" and (v ~= v or v == math.huge or v == -math.huge) then v = nil end -- NaN / inf no caben en JSON
            out[k] = v
        end
        local okE, json = pcall(HttpService.JSONEncode, HttpService, out)
        if not okE then
            -- un valor raro no debe tirar TODO el guardado: se prueba clave por clave y se descartan solo las que fallan
            local clean = {}
            for k, v in pairs(out) do
                if pcall(HttpService.JSONEncode, HttpService, {v}) then clean[k] = v end
            end
            okE, json = pcall(HttpService.JSONEncode, HttpService, clean)
        end
        if okE and type(json) == "string" then
            local okW = pcall(writefile, SAVE_FILE, json)
            if not okW and saveNotify and not saveWarned then saveWarned = true saveNotify("Settings", "Could not write the settings file") end
        end
    end)
end

local conns = {}
local function track(c) conns[#conns + 1] = c return c end

-- =====================================================================
-- EGOUI LIB (descargada de GitHub en cada carga; NO se guarda nada en disco)
-- =====================================================================
local REPO_BASES  = {
    "https://raw.githubusercontent.com/justin30josue-design/ancestral-hub/main/",
}

-- solo conserva la configuracion (PrismaticHub_v8.json), asi nadie puede abrirla y llevarse los scripts. Sin internet el script no arranca.
local function loadLib(file, cacheName, isValid)
    local compile = loadstring or load
    if not compile then return nil, "this executor has no loadstring" end
    local lastErr = "could not download " .. file

    local function try(body)
        if type(body) ~= "string" or #body <= 1000 then return nil end
        local fn, cerr = compile(body)
        if not fn then lastErr = tostring(cerr) return nil end
        local okRun, lib = pcall(fn)
        if not okRun or type(lib) ~= "table" or not isValid(lib) then
            lastErr = okRun and (file .. " is not compatible") or tostring(lib)
            return nil
        end
        return lib
    end

    for _, base in ipairs(REPO_BASES) do
        local okGet, body = pcall(function() return game:HttpGet(base .. file) end)
        local lib = okGet and try(body)
        if lib then return lib end
    end
    return nil, lastErr
end

local UI, uiErr = loadLib("NeverloseUI.lua", "NeverloseUI_cache.lua", function(lib)
    return lib.Name == "NeverloseUI" and lib:CheckAPI(1)
end)
if not UI then
    warn("[Prismatic Hub] NeverloseUI failed to load: " .. tostring(uiErr))
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "Prismatic Hub", Text = "NeverloseUI failed to load (see console)", Duration = 6})
    end)
    do return end
end
-- Symbols.lua: iconos de Cascade UI (solo los usados). Si no se puede descargar la interfaz funciona igual, sin iconos.
local Symbols = loadLib("Symbols.lua", nil, function(lib) return type(lib.document) == "string" end)


-- =====================================================================
-- AUDIO
-- =====================================================================
local SOUNDS = {
    Cybernetic = {ON = "rbxassetid://4590662766", OFF = "rbxassetid://4590662766", OFFSPEED = 0.8, CLICK = "rbxassetid://1222196719", vol = 0.35},
    Vintage    = {ON = "rbxassetid://130114053",  OFF = "rbxassetid://130114015",  CLICK = "rbxassetid://233155755",  vol = 0.5},
}
local function playSound(kind)
    local profile = SOUNDS[S.audio]
    if not profile then return end
    local snd = Instance.new("Sound")
    snd.SoundId = profile[kind] or profile.CLICK
    snd.Volume = profile.vol
    if kind == "OFF" and profile.OFFSPEED then snd.PlaybackSpeed = profile.OFFSPEED end
    snd.Parent = SoundService
    snd:Play()
    Debris:AddItem(snd, 1.5)
end

-- =====================================================================
-- CHARACTER + COSMETICS + ANIMATION LISTENER
-- =====================================================================
local character, rootPart
local dashVelocity, rootChildConn, animConn, humDiedConn
local npcList = {}
local isChecking = false
local checkConn = nil
local savedCollide = {}
local noclipReleaseToken = 0

-- Anchored pull bridge platform (no WeldConstraint, no extra anchor)
local pullPlatformPart = nil
local pullPlatformConn = nil
local pullNoCollideList = {}
local PullDebris = {conn = nil, max = 200}

-- DEBUG: registra las piezas nuevas que aparecen en Workspace justo después de un pull
local Dbg = {on = false, conn = nil, log = {}, pullStart = 0, max = 40}

function Dbg.describe(d)
    local ok, txt = pcall(function()
        local rel = "?"
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local v = d.Position - root.Position
            rel = string.format("%.1f,%.1f,%.1f", v.X, v.Y, v.Z)
        end
        return string.format("%s [%s] %s | size %.1f,%.1f,%.1f | relPos(from you) %s | anchored=%s collide=%s transp=%.2f | +%.2fs after pull start",
            d.Name, d.ClassName, d:GetFullName(), d.Size.X, d.Size.Y, d.Size.Z, rel,
            tostring(d.Anchored), tostring(d.CanCollide), d.Transparency, os.clock() - Dbg.pullStart)
    end)
    return ok and txt or tostring(d.Name)
end

function Dbg.onAdded(d)
    if not d:IsA("BasePart") or d:IsA("Terrain") then return end
    if #Dbg.log >= Dbg.max or Dbg.pullStart == 0 or os.clock() - Dbg.pullStart > 3 then return end
    if d.Name == "EgoPullBridgePlatform" or d.Name == "EgoKorbloxLeg" then return end
    if character and d:IsDescendantOf(character) then return end
    Dbg.log[#Dbg.log + 1] = "(pending)"
    local idx = #Dbg.log
    task.defer(function() Dbg.log[idx] = Dbg.describe(d) end)
end

function Dbg.setEnabled(on)
    Dbg.on = on and true or false
    if Dbg.conn then Dbg.conn:Disconnect() Dbg.conn = nil end
    if Dbg.on then Dbg.conn = Workspace.DescendantAdded:Connect(Dbg.onAdded) end
end

function Dbg.text()
    if #Dbg.log == 0 then return "No new parts appeared in the 3s after the last pull." end
    return "Parts spawned after pull (" .. #Dbg.log .. "):\n" .. table.concat(Dbg.log, "\n")
end

-- Tech Rebuild: LinearVelocity + Attachment
local pullLinearVel = nil
local pullCharAtt = nil

-- Frog Jump / Lock-On: se implementan mas abajo (necesitan la ventana); startPull los llama por esta tabla.
-- Un solo local para no gastar variables (limite de 200 en Lua).
local function noop() end
local Move = {endLock = noop, frogStart = noop, pullEnded = noop, reset = noop, unload = noop,
    lockChanged = noop, applyLockStyle = noop, applyFunStyle = noop, toggleLock = noop,
    tgt = {},                  -- cache de Target (ver selTargets)
    dash = {}}                 -- reloj del dash: curva, snapshot de velocidad y propiedades del dash (ver abajo)


local function getRoot()
    if rootPart and rootPart.Parent then return rootPart end
end

local function setHorizontalVelocityZero(r)
    if not r or not r.Parent then return end
    local curVel = r.AssemblyLinearVelocity
    r.AssemblyLinearVelocity = Vector3.new(0, curVel.Y, 0)
end

-- =====================================================================
-- RELOJ Y CURVA DEL DASH (el stepped decay de los tres pulls)
-- Medida en Dash_velocity.txt (el dash real, t desde que empieza a moverse): sube en ~0.03 s hasta el pico (141.47 studs/s), se queda
-- hasta el primer escalon (t = 0.04 s) y cada tick de 1/60 s multiplica x0.95 (34 escalones: 141.47 -> 24.73); despues frena en escalones
-- x0.62, x0.38, x0.17, x0.05, 0. dashSpeed(td) devuelve exactamente esa curva (con td = segundos desde que el dash empezo a moverse).
-- =====================================================================
do
    local DC = Move.dash
    local PEAK, TICK, DECAY = 141.47, 60, 0.95
    local RAMP, F0, FIRST_STEP, STEPS = 0.03, 0.466, 0.04, 34
    local BRAKE = {0.62, 0.38, 0.17, 0.05, 0}
    local START_LAG = 0.0535 -- el dash del log empieza a moverse 0.0535 s despues de la animacion (solo si no se vio su LinearVelocity)
    local MAX_AGE = 1.0      -- pasado este tiempo desde el dash ya no hay dash que sincronizar
    DC.PEAK, DC.TICK, DC.DECAY = PEAK, TICK, DECAY

    local cumBrake, acc = {}, 1
    for i, f in ipairs(BRAKE) do acc *= f cumBrake[i] = acc end

    function DC.dashSpeed(td)
        if td < 0 then return 0 end
        if td < RAMP then return PEAK * (F0 + (1 - F0) * td / RAMP) end
        if td < FIRST_STEP then return PEAK end
        local n = math.floor((td - FIRST_STEP) * TICK) + 1 -- escalones ya dados
        if n <= STEPS then return PEAK * DECAY ^ n end
        return PEAK * DECAY ^ STEPS * cumBrake[math.min(n - STEPS, #BRAKE)]
    end

    -- frenazo final del pull con la misma forma escalonada del dash: factor 1 -> 0 en los ultimos #BRAKE ticks
    function DC.endBrake(left)
        local window = #BRAKE / TICK
        if left >= window then return 1 end
        local idx = math.clamp(math.floor((window - math.max(left, 0)) * TICK) + 1, 1, #BRAKE)
        return cumBrake[idx]
    end

    -- instante en que el dash empezo a moverse (nil si no hay dash reciente)
    function DC.moveStart(now)
        local t0
        if DC.moveT0 and (not DC.animT0 or DC.moveT0 >= DC.animT0 - 0.05) then
            t0 = DC.moveT0
        elseif DC.animT0 then
            t0 = DC.animT0 + START_LAG
        end
        if t0 and now - t0 >= -0.05 and now - t0 <= MAX_AGE then return t0 end
        return nil
    end

    -- velocidad horizontal que llevas AHORA (la del propio dash si su constraint sigue vivo). Hay que tomarla antes de Dash Cancel,
    -- que pone la velocidad a 0.
    function DC.takeSnap()
        local r = getRoot()
        if not r then return end
        local speed
        local dv = dashVelocity
        if dv and dv.Parent then
            pcall(function()
                local vv
                if dv:IsA("LinearVelocity") then vv = dv.VectorVelocity elseif dv:IsA("BodyVelocity") then vv = dv.Velocity end
                if vv then speed = Vector3.new(vv.X, 0, vv.Z).Magnitude end
            end)
        end
        if not speed or speed < 1 then
            local lv = r.AssemblyLinearVelocity
            speed = Vector3.new(lv.X, 0, lv.Z).Magnitude
        end
        DC.snap = {t = os.clock(), speed = speed}
    end

    -- propiedades del dash del juego: limite de fuerza de su LinearVelocity / BodyVelocity (lo usa el tipo "Dash" de Max Force)
    function DC.readProps(inst)
        local ok, limit = pcall(function()
            if inst:IsA("LinearVelocity") then
                local mode = inst.ForceLimitMode
                if mode == Enum.ForceLimitMode.Magnitude then return inst.MaxForce end
                if mode == Enum.ForceLimitMode.PerAxis then local a = inst.MaxAxesForce return math.max(a.X, a.Z) end
                local p = inst.MaxPlanarAxesForce
                return math.max(p.X, p.Y)
            elseif inst:IsA("BodyVelocity") then
                local f = inst.MaxForce
                return math.max(f.X, f.Z)
            end
        end)
        if ok and type(limit) == "number" and limit > 0 then DC.props = {limit = limit} end
    end

    function DC.reset() DC.moveT0, DC.animT0, DC.snap = nil, nil, nil end
end

-- Max Force del LinearVelocity del pull: tipo x multiplicador. Se aplica a X, Y y Z.
do
    local TYPES = {Smooth = 1e5, Default = 1e6, Aggressive = 1e7, Extreme = 1e8, Infinite = math.huge}
    function Move.maxForce()
        local base
        if S.maxForceType == "Dash" then
            local p = Move.dash.props
            base = p and p.limit or TYPES.Default -- sin dash visto todavia: Default
        else
            base = TYPES[S.maxForceType] or TYPES.Default
        end
        return base * math.clamp(tonumber(S.maxForceMult) or 1, 0.1, 100)
    end
end

local function clearLinearMotion()
    if Move.dbgConn then -- Y Debug Log: cierra el log del pull que termina
        Move.dbgConn:Disconnect()
        Move.dbgConn = nil
        local rows = Move.dbgRows
        Move.dbgRows = nil
        if rows and #rows > 0 then
            Move.yLog = "-- Y debug (1 fila por Heartbeat durante el pull)\n" .. table.concat(rows, "\n")
            if writefile then pcall(writefile, "PrismaticHub_Y_log.txt", Move.yLog) end
        end
    end
    Move.pullVy = nil -- velocidad vertical que manda Land On Top (nil = ninguna)
    if Move.impConn then
        Move.impConn:Disconnect()
        Move.impConn = nil
    end
    if pullLinearVel then
        pcall(function() pullLinearVel:Destroy() end)
        pullLinearVel = nil
    end
    if pullCharAtt then
        pcall(function() pullCharAtt:Destroy() end)
        pullCharAtt = nil
    end
end

-- inert = true (Magnetic V1 / Strength V1): el LinearVelocity se crea igual pero apagado (sin fuerza). Sirve solo de "ficha" del pull en curso
-- (muchas comprobaciones usan pullLinearVel para saber si el pull sigue vivo / si empezo otro); la velocidad la escribe el pull directo en
-- AssemblyLinearVelocity. Magnetic V2 lo deja encendido: la velocidad la aplica el constraint.
local function setupLinearMotion(root, inert)
    clearLinearMotion()
    if not root or not root.Parent then return nil end

    local att0 = Instance.new("Attachment")
    att0.Name = "EgoPullLinearAttachment"
    att0.Parent = root

    local lv = Instance.new("LinearVelocity")
    lv.Name = "EgoPullLinearVelocity"
    lv.Attachment0 = att0
    lv.RelativeTo = Enum.ActuatorRelativeTo.World
    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
    local mf = Move.maxForce()
    lv.MaxAxesForce = inert and Vector3.zero or Vector3.new(mf, mf, mf) -- Max Force tambien en Y
    lv.VectorVelocity = Vector3.zero
    lv.Enabled = not inert
    lv.Parent = root

    pullCharAtt = att0
    pullLinearVel = lv

    local useImpulse = S.vImpulse and S.mode ~= "Pull Force" and S.mode ~= "Ego Physics" and true or false -- Pull Force: la Y la lleva solo el constraint

    -- Vertical Impulse: en cada paso de fisica del pull (PreSimulation) un ApplyImpulse hacia arriba hace tres cosas a la vez:
    --   1) frena la caida (la velocidad Y negativa vuelve a la que se mantiene)
    --   2) sostiene esa velocidad vertical: vImpulseLift (0 = solo mantiene tu altura)
    --   3) cancela la gravedad de ese paso (g * dt)
    -- Todo multiplicado por vImpulsePower (100% = no te hundes nunca). Si ya subes (salto, Frog Jump...) no se toca nada, asi los
    -- saltos siguen haciendo su arco. Vive igual que el pull: la crea esta funcion y clearLinearMotion la destruye al terminar.
    if useImpulse then
        local okSig, sig = pcall(function() return RunService.PreSimulation end)
        if not okSig or not sig then sig = RunService.Heartbeat end
        local conn
        conn = sig:Connect(function(dt)
            local r = getRoot()
            if not r or Move.impConn ~= conn then
                conn:Disconnect()
                return
            end
            local k = math.clamp((S.vImpulsePower or 100) / 100, 0, 1)
            if k <= 0 then return end
            local lift = Move.pullVy or math.clamp(S.vImpulseLift or 0, 0, 40) -- Land On Top: sostiene la velocidad vertical que va al objetivo
            local vy = r.AssemblyLinearVelocity.Y
            if vy > lift + 0.5 then return end -- ya subes: no se toca
            dt = math.clamp(tonumber(dt) or 1 / 60, 1 / 240, 0.1)
            local dv = (lift - vy + workspace.Gravity * dt) * k
            if dv <= 0 then return end
            local okI = pcall(r.ApplyImpulse, r, Vector3.new(0, r.AssemblyMass * dv, 0))
            if not okI then -- respaldo: si el ejecutor no deja ApplyImpulse se suma a la velocidad directamente
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = Vector3.new(v.X, v.Y + dv, v.Z)
            end
        end)
        Move.impConn = conn
    end

    -- Y Debug Log (ver S.yDebug): una fila por Heartbeat mientras dura el pull
    if S.yDebug then
        local rows, tStart, n = {}, os.clock(), 0
        local conn
        conn = RunService.Heartbeat:Connect(function()
            local r = getRoot()
            if not r or Move.dbgConn ~= conn then conn:Disconnect() return end
            n += 1
            local v = r.AssemblyLinearVelocity
            local hum = r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
            local lvv = pullLinearVel
            local f = lvv and lvv.Parent and lvv.MaxAxesForce
            rows[n] = string.format("#%03d | t=%.3fs | Y=%.2f | vY=%.2f | vXZ=%.1f | Hum=%s | RecvAge=%.3f | LV=%s F=(%s,%s,%s) | Imp=%s | Mode=%s",
                n, os.clock() - tStart, r.Position.Y, v.Y, math.sqrt(v.X * v.X + v.Z * v.Z),
                hum and tostring(hum:GetState()):gsub("Enum.HumanoidStateType.", "") or "?",
                r.ReceiveAge or -1,
                (lvv and lvv.Parent and lvv.Enabled) and "on" or "off",
                f and string.format("%g", f.X) or "-", f and string.format("%g", f.Y) or "-", f and string.format("%g", f.Z) or "-",
                Move.impConn and "on" or "off", tostring(S.mode))
        end)
        Move.dbgConn, Move.dbgRows = conn, rows
    end
    return lv
end

local function clearPullPlatform()
    PullDebris.stop()
    if pullPlatformConn then pullPlatformConn:Disconnect() pullPlatformConn = nil end
    for _, c in ipairs(pullNoCollideList) do
        if c and c.Parent then pcall(function() c:Destroy() end) end
    end
    table.clear(pullNoCollideList)
    if pullPlatformPart and pullPlatformPart.Parent then
        pullPlatformPart:Destroy()
    end
    pullPlatformPart = nil
end

local function getFeetOriginPos(root)
    local charModel = root and root.Parent
    local hum = charModel and charModel:FindFirstChildOfClass("Humanoid")
    local hipOffset = (hum and hum.HipHeight > 0 and hum.HipHeight) or 2
    return Vector3.new(root.Position.X, root.Position.Y - hipOffset - 0.5, root.Position.Z)
end

local function applyPlatformCollisionRules(plat, targetModel)
    if not plat then return end
    plat.CanCollide = true
    plat.CanTouch = true
    plat.CanQuery = false
    plat.CollisionGroup = "Default"

    if targetModel and targetModel.Parent then
        for _, d in ipairs(targetModel:GetDescendants()) do
            if d:IsA("BasePart") then
                local ncc = Instance.new("NoCollisionConstraint")
                ncc.Part0 = plat
                ncc.Part1 = d
                ncc.Parent = plat
                pullNoCollideList[#pullNoCollideList + 1] = ncc
            end
        end
    end
end

function PullDebris.should(plat, d, charModel, targetModel)
    if not d:IsA("BasePart") or d == plat or d:IsA("Terrain") then return false end
    if charModel and d:IsDescendantOf(charModel) then return false end
    if targetModel and d:IsDescendantOf(targetModel) then return false end
    local model = d:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then return false end
    return true
end

function PullDebris.add(plat, d)
    if #pullNoCollideList >= PullDebris.max then return end
    local ncc = Instance.new("NoCollisionConstraint")
    ncc.Part0 = plat
    ncc.Part1 = d
    ncc.Parent = plat
    pullNoCollideList[#pullNoCollideList + 1] = ncc
end

function PullDebris.start(plat, originPos, charModel, targetModel)
    PullDebris.stop()

    local ok, parts = pcall(function()
        return Workspace:GetPartBoundsInRadius(originPos, 45, OverlapParams.new())
    end)
    if ok and type(parts) == "table" then
        for _, d in ipairs(parts) do
            if not d.Anchored and PullDebris.should(plat, d, charModel, targetModel) then
                PullDebris.add(plat, d)
            end
        end
    end

    PullDebris.conn = Workspace.DescendantAdded:Connect(function(d)
        if not plat.Parent then return end
        if PullDebris.should(plat, d, charModel, targetModel) then
            PullDebris.add(plat, d)
        end
    end)
end

function PullDebris.stop()
    if PullDebris.conn then
        PullDebris.conn:Disconnect()
        PullDebris.conn = nil
    end
end

local function updatePullPlatformTransform(originPos, targetPos)
    if not pullPlatformPart or not pullPlatformPart.Parent then return end
    local delta = targetPos - originPos
    local dist = delta.Magnitude
    local length = math.max(0.5, dist)
    local midPoint = originPos + (delta * 0.5)

    if dist > 0.001 then
        pullPlatformPart.Size = Vector3.new(5.5, 0.4, length)
        pullPlatformPart.CFrame = CFrame.lookAt(midPoint, targetPos)
    else
        pullPlatformPart.Size = Vector3.new(5.5, 0.4, 0.5)
        pullPlatformPart.CFrame = CFrame.new(originPos)
    end
end

local function createPullPlatform(root, targetModel, targetNode)
    clearPullPlatform()
    if not S.platform then return nil end -- Platform apagado: no se crea el puente
    if not root or not root.Parent then return nil end

    -- Platform -Y: el inicio (tus pies) NO se mueve; solo baja el extremo del HRP del enemigo
    local drop = Vector3.new(0, S.platformY or 0, 0)
    local originPos = getFeetOriginPos(root)

    local plat = Instance.new("Part")
    plat.Name = "EgoPullBridgePlatform"
    plat.Size = Vector3.new(5.5, 0.4, 1)
    plat.Anchored = true
    plat.CanCollide = true
    plat.Transparency = 1
    plat.Material = Enum.Material.SmoothPlastic
    plat.CFrame = CFrame.new(originPos)
    plat.Parent = Workspace
    pullPlatformPart = plat

    applyPlatformCollisionRules(plat, targetModel)
    PullDebris.start(plat, originPos, root.Parent, targetModel)

    local targetHrp = targetModel and (targetModel:FindFirstChild("HumanoidRootPart") or targetNode)
    if targetHrp and targetHrp.Parent then
        updatePullPlatformTransform(originPos, targetHrp.Position - drop)
    end

    pullPlatformConn = RunService.Heartbeat:Connect(function()
        if not alive or not pullPlatformPart or not pullPlatformPart.Parent then
            clearPullPlatform()
            return
        end
        local hrp = (targetModel and targetModel.Parent and (targetModel:FindFirstChild("HumanoidRootPart") or targetNode)) or targetNode
        if not hrp or not hrp.Parent then return end
        plat.CanCollide = true
        updatePullPlatformTransform(originPos, hrp.Position - drop)
    end)

    return originPos
end

local function restoreNoclip()
    noclipReleaseToken += 1
    for part, orig in pairs(savedCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
        savedCollide[part] = nil
    end
    -- NoCollisionConstraint: todas las restricciones viven en una carpeta, borrarla las quita todas
    if Move.nccFolder then
        pcall(function() Move.nccFolder:Destroy() end)
        Move.nccFolder = nil
    end
end

-- Que partes del cuerpo atraviesan cosas durante el pull (se elige en Settings > Noclip Parts).
-- Los nombres cubren R6 y R15. Se aplica a tu personaje y al del objetivo.
local NoclipParts = {
    map = {
        Head = "noclipHead",
        Torso = "noclipTorso", UpperTorso = "noclipTorso", LowerTorso = "noclipTorso",
        HumanoidRootPart = "noclipRoot",
        ["Left Arm"] = "noclipArms", ["Right Arm"] = "noclipArms",
        LeftUpperArm = "noclipArms", LeftLowerArm = "noclipArms", LeftHand = "noclipArms",
        RightUpperArm = "noclipArms", RightLowerArm = "noclipArms", RightHand = "noclipArms",
        ["Left Leg"] = "noclipLegs", ["Right Leg"] = "noclipLegs",
        LeftUpperLeg = "noclipLegs", LeftLowerLeg = "noclipLegs", LeftFoot = "noclipLegs",
        RightUpperLeg = "noclipLegs", RightLowerLeg = "noclipLegs", RightFoot = "noclipLegs",
    },
}

function NoclipParts.should(p)
    if S.noclipAll then return true end
    local key = NoclipParts.map[p.Name]
    if key then return S[key] == true end
    if p.Parent and p.Parent:IsA("Accoutrement") then return S.noclipAccessories == true end
    return false -- partes desconocidas: solo con "All"
end

-- partes con colision de un modelo que entran en el noclip (segun Noclip Parts)
local function noclipPartsOf(model, out)
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide and NoclipParts.should(p) then
            out[#out + 1] = p
        end
    end
    return out
end

-- Noclip con NoCollisionConstraint: una restriccion por cada par (parte tuya x parte del objetivo). Solo dejan de chocar entre
-- si; el suelo, las paredes y el resto de jugadores siguen igual (con CanCollide = false tus piernas tambien atravesaban el suelo).
local NCC_MAX = 600
local function applyNoCollisionPairs(root, targetModel)
    if not (root and root.Parent and targetModel and targetModel.Parent) then return end
    local mine = noclipPartsOf(root.Parent, {})
    local theirs = noclipPartsOf(targetModel, {})
    if #mine == 0 or #theirs == 0 then return end
    local folder = Instance.new("Folder")
    folder.Name = "EgoNoCollide"
    local n = 0
    for _, a in ipairs(mine) do
        for _, b in ipairs(theirs) do
            if n >= NCC_MAX then break end
            local ncc = Instance.new("NoCollisionConstraint")
            ncc.Part0 = a
            ncc.Part1 = b
            ncc.Parent = folder
            n += 1
        end
    end
    folder.Parent = Workspace
    Move.nccFolder = folder
end

local function applyNoclipForModel(targetModel)
    local root = getRoot()
    if S.noclipMethod == "CanCollide" then
        -- metodo antiguo: las partes elegidas dejan de colisionar con TODO hasta que termine el pull
        local models = {}
        if root and root.Parent then models[#models + 1] = root.Parent end
        if targetModel and targetModel.Parent then models[#models + 1] = targetModel end
        for _, model in ipairs(models) do
            for _, p in ipairs(noclipPartsOf(model, {})) do
                if savedCollide[p] == nil then
                    savedCollide[p] = p.CanCollide
                    p.CanCollide = false
                end
            end
        end
    else
        applyNoCollisionPairs(root, targetModel)
    end
    if pullPlatformPart and pullPlatformPart.Parent then
        savedCollide[pullPlatformPart] = nil
        pullPlatformPart.CanCollide = true
    end
end

local function scheduleNoclipRestore(extraSec)
    noclipReleaseToken += 1
    local mine = noclipReleaseToken
    local waitTime = math.max(0, tonumber(extraSec) or 0)
    if waitTime <= 0 then
        restoreNoclip()
        return
    end
    task.delay(waitTime, function()
        if mine == noclipReleaseToken then
            restoreNoclip()
        end
    end)
end

local function stopCheck()
    isChecking = false
    if checkConn then checkConn:Disconnect() checkConn = nil end
end

-- Headless / Korblox viven en Cosmetics.lua (modulo bajo demanda, ver mas abajo: Cosmetics = Remote.make)

-- =====================================================================
-- TARGETING (Head / Neck / Torso + Cleaned Detection + Players & NPCs)
-- =====================================================================
-- Neck: en R6 / R15 no existe una pieza "cuello". El cuello es donde la Head se une al torso,
-- o sea la base de la Head: se usa la Head bajada media altura. Todas las lecturas de posicion del
-- objetivo pasan por nodePos(), asi el resto del pull no necesita saber nada del cuello.
--
-- Target es multi-select (S.targetPart = set {Head, Neck, Torso}). Con una sola parte todo funciona como siempre; con varias
-- el objetivo es el PUNTO MEDIO de esas partes (nodePos promedia). selTargets() devuelve la lista ordenada (Head, Neck, Torso)
-- y se cachea por identidad de la tabla (la UI crea una tabla nueva en cada cambio).
local function selTargets()
    local src, c = S.targetPart, Move.tgt
    if c.src ~= src then
        c.src, c.list = src, {}
        if type(src) == "table" then
            for _, name in ipairs({"Head", "Neck", "Torso"}) do
                if src[name] then c.list[#c.list + 1] = name end
            end
        elseif type(src) == "string" then
            c.list[1] = src
        end
        if #c.list == 0 then c.list[1] = "Torso" end
    end
    return c.list
end

local function targetPartPos(model, name)
    if name == "Torso" then
        local t = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
        return t and t.Position
    end
    local h = model:FindFirstChild("Head")
    if not h then return nil end
    if name == "Neck" then return h.Position - h.CFrame.UpVector * (h.Size.Y / 2) end
    return h.Position
end

local function nodePos(p)
    local list = selTargets()
    if #list == 1 then
        if list[1] == "Neck" and p.Name == "Head" then
            return p.Position - p.CFrame.UpVector * (p.Size.Y / 2)
        end
        return p.Position
    end
    local model = p:FindFirstAncestorOfClass("Model")
    if model then
        local sum, count = Vector3.zero, 0
        for _, name in ipairs(list) do
            local pos = targetPartPos(model, name)
            if pos then sum += pos count += 1 end
        end
        if count > 0 then return sum / count end
    end
    return p.Position
end

local function getTargetNode(targetModel)
    if not targetModel or not targetModel.Parent then return nil end
    local first = selTargets()[1] -- con varias partes la "principal" es la primera (Head < Neck < Torso); nodePos ya promedia
    if first == "Head" or first == "Neck" then
        return targetModel:FindFirstChild("Head") or targetModel:FindFirstChild("HumanoidRootPart")
    end
    return targetModel:FindFirstChild("Torso") or targetModel:FindFirstChild("UpperTorso") or targetModel:FindFirstChild("HumanoidRootPart")
end

-- META UNICA: cuanto sube la meta sobre el nodo del objetivo. La usan la deteccion (Range / Stick Distance / Facing), el aim del pull, la
-- comprobacion de llegada, el snap y el velocity 0: todos miden contra el mismo punto.
--   Height Clearance + Land Height (siempre, aunque Land On Top este OFF) + la altura automatica de Land On Top (solo con Land On Top ON):
--   Strength V1 = encima de su torso, como Ego Dash Hub; Magnetic V1 / V2 = 2.5 studs sobre el torso (1.5 si apuntas a la cabeza).
local function goalLift(targetModel, node)
    local lift = (tonumber(S.heightClearance) or 0) + (tonumber(S.landAdjust) or 0)
    if S.landOnTop then
        local okL, res = pcall(function()
            if S.mode == "Strength V1" or S.mode == "Ego Physics" then
                local rootP = getRoot()
                local torso = (targetModel and (targetModel:FindFirstChild("UpperTorso") or targetModel:FindFirstChild("Torso")
                    or targetModel:FindFirstChild("HumanoidRootPart"))) or node
                local cf, size = torso.CFrame, torso.Size
                local halfUp = (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
                local hum = rootP and rootP.Parent and rootP.Parent:FindFirstChildOfClass("Humanoid")
                local stand = 3
                if hum and rootP and hum.RigType ~= Enum.HumanoidRigType.R6 then stand = hum.HipHeight + rootP.Size.Y / 2 end
                return (torso.Position.Y + halfUp + stand) - nodePos(node).Y
            end
            local first = selTargets()[1]
            return (first == "Head" or first == "Neck") and 1.5 or 2.5
        end)
        if okL and type(res) == "number" then lift += math.clamp(res, -2, 6) end
    end
    return lift
end

local function getTargetPosition(targetModel)
    local node = getTargetNode(targetModel)
    if not node then return nil end
    local basePos = nodePos(node) + Vector3.new(0, goalLift(targetModel, node), 0)
    local ping = 0
    local okPing, pv = pcall(player.GetNetworkPing, player) -- sin closure: esta funcion se llama varias veces por frame durante la ventana del pull
    if okPing and pv then ping = pv end
    if ping > 0 then
        local hrp = targetModel:FindFirstChild("HumanoidRootPart")
        if hrp then
            local verticalVelY = hrp.AssemblyLinearVelocity.Y
            basePos = basePos + Vector3.new(0, verticalVelY * ping, 0)
        end
    end
    return basePos
end

local function isFacingTarget(targetModel)
    local root = getRoot()
    if not targetModel or not root then return false end
    local pos = getTargetPosition(targetModel)
    if not pos then return false end

    local localPos = root.CFrame:PointToObjectSpace(pos)
    local forwardDist = -localPos.Z
    local sideDist = math.abs(localPos.X)
    return (forwardDist > -0.5 and forwardDist <= S.checkLength) and (sideDist <= S.checkWidth)
end

-- Decide si el pull debe arrancar ya. Se llama cada frame dentro de la ventana de deteccion (Window Start - Window End, a <= Stick Distance).
-- S.detectMode (se cambia en Settings > General > Pull):
--   Facing  = la caja de siempre delante de ti (isFacingTarget: Check Length x Check Width).
--   Raycast = un rayo desde tu root en la direccion de tu dash. Solo cuenta si el rayo TOCA al objetivo y el golpe esta a <= Check Length
--             studs de ti (1.5 por defecto): si lo toca pero mas lejos, no arranca. El rayo se lanza cada Raycast Interval frames
--             (2 por defecto, minimo 1); en los frames intermedios no se hace nada (cuesta cero).
--             El filtro es SOLO el modelo del objetivo (Include), asi que las paredes no tapan el rayo y los colliders de Hitbox.lua
--             (hijos del cuerpo) tambien cuentan. El RaycastParams se crea una vez y el filtro solo se reasigna si cambia el objetivo.
local Detect = {frames = math.huge}

-- al empezar cada ventana de deteccion: el primer frame lanza el rayo sin esperar al intervalo
function Detect.reset()
    Detect.frames = math.huge
    Detect.target = nil
end

function Detect.raycast(targetModel)
    local root = getRoot()
    if not root or not targetModel then return false end
    local interval = math.max(math.floor((tonumber(S.raycastInterval) or 2) + 0.5), 1)
    Detect.frames += 1
    if Detect.frames < interval then return false end
    Detect.frames = 0

    -- direccion del rayo: tu movimiento horizontal (el dash); si el motor aun no lo refleja se lee del constraint del dash;
    -- y si todavia no te mueves, hacia donde miras
    local v = root.AssemblyLinearVelocity
    local dir = Vector3.new(v.X, 0, v.Z)
    if dir.Magnitude < 5 then
        local dv = dashVelocity
        if dv and dv.Parent then
            local okV, val = pcall(function()
                if dv:IsA("LinearVelocity") then return dv.VectorVelocity end
                return dv.Velocity
            end)
            if okV and typeof(val) == "Vector3" then dir = Vector3.new(val.X, 0, val.Z) end
        end
    end
    if dir.Magnitude < 1 then
        local look = root.CFrame.LookVector
        dir = Vector3.new(look.X, 0, look.Z)
    end
    if dir.Magnitude < 0.001 then return false end

    local params = Detect.params
    if not params then
        params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.IgnoreWater = true
        Detect.params = params
    end
    if Detect.target ~= targetModel then
        Detect.target = targetModel
        params.FilterDescendantsInstances = {targetModel}
    end

    local range = math.max(tonumber(S.checkLength) or 1.5, 0.1)
    local length = math.max(tonumber(S.stickDistance) or 6.5, range) -- el rayo llega hasta el limite de la ventana; el rango lo decide Check Length
    local hit = Workspace:Raycast(root.Position, dir.Unit * length, params)
    return hit ~= nil and hit.Distance <= range
end

local function detectPull(target)
    if S.detectMode == "Raycast" then return Detect.raycast(target) end
    return isFacingTarget(target)
end

local function findClosest(rangeOverride)
    local root = getRoot()
    if not root then return nil end
    local maxR = rangeOverride or S.range
    local myPos = root.Position
    local shortestDistance = math.huge
    local closestModel = nil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                local dist = (myPos - hrp.Position).Magnitude
                if dist < shortestDistance and dist > 0 and dist <= maxR then
                    shortestDistance = dist
                    closestModel = plr.Character
                end
            end
        end
    end

    for _, npcRoot in ipairs(npcList) do
        if npcRoot and npcRoot.Parent then
            local hum = npcRoot.Parent:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (myPos - npcRoot.Position).Magnitude
                if dist < shortestDistance and dist > 0 and dist <= maxR then
                    shortestDistance = dist
                    closestModel = npcRoot.Parent
                end
            end
        end
    end

    return closestModel
end

local function updateNpcCache()
    local newNpcs = {}
    local function scan(folder)
        if not folder then return end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Model") and child ~= character then
                local hum = child:FindFirstChildOfClass("Humanoid")
                local hrp = child:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    newNpcs[#newNpcs + 1] = hrp
                end
            end
        end
    end
    scan(Workspace)
    scan(Workspace:FindFirstChild("Live"))
    scan(Workspace:FindFirstChild("Characters"))
    npcList = newNpcs
end

-- =====================================================================
-- PULL (LinearVelocity + Attachment Tech Rebuild)
-- =====================================================================
local Ghost = {conn = nil, names = {VelocityPrediction = true}}

function Ghost.hide(d)
    if not d:IsA("BasePart") then return end
    pcall(function() d.LocalTransparencyModifier = 1 end)
    pcall(function()
        d.Transparency = 1
        d:GetPropertyChangedSignal("Transparency"):Connect(function()
            if S.hideGhosts and d.Transparency < 1 then d.Transparency = 1 end
        end)
    end)
    pcall(function()
        for _, c in ipairs(d:GetDescendants()) do
            if c:IsA("Decal") or c:IsA("Texture") then
                c.Transparency = 1
            elseif c:IsA("Highlight") or c:IsA("ParticleEmitter") or c:IsA("Beam") or c:IsA("Trail")
                or c:IsA("SurfaceGui") or c:IsA("BillboardGui") then
                c.Enabled = false
            elseif c:IsA("SelectionBox") or c:IsA("BoxHandleAdornment") then
                c.Visible = false
            end
        end
    end)
end

function Ghost.stop()
    if Ghost.conn then Ghost.conn:Disconnect() Ghost.conn = nil end
end

function Ghost.start()
    if not S.hideGhosts or Ghost.conn then return end
    local thrown = Workspace:FindFirstChild("Thrown")
    if thrown then
        for _, c in ipairs(thrown:GetChildren()) do
            if Ghost.names[c.Name] then Ghost.hide(c) end
        end
    end
    Ghost.conn = Workspace.DescendantAdded:Connect(function(d)
        if Ghost.names[d.Name] then Ghost.hide(d) end
    end)
end

local pullConn
Move.pulse = function(on) end -- se reasigna cuando existe la ventana (win:SetIslandPulse): halo que late mientras haya pull

local function stopPull(keepExtraNoclip)
    Move.pulse(false)
    if pullConn then pullConn:Disconnect() pullConn = nil end
    clearLinearMotion()
    clearPullPlatform()
    if keepExtraNoclip then
        scheduleNoclipRestore(S.noclipExtra)
    else
        restoreNoclip()
    end
end

local function dashCancel()
    stopPull(false)
    if dashVelocity and dashVelocity.Parent then dashVelocity:Destroy() end
    setHorizontalVelocityZero(getRoot())
end

-- Velocity 0: pone a 0 lo MISMO que el pull con Zero Velocity On Snap (ajuste Zero Velocity Mode: Horizontal = X/Z, Vertical = Y, Angular = giro)
function Move.zeroByMode(r)
    if not r or not r.Parent then return end
    local z = S.zeroVelMode
    if type(z) ~= "table" then z = {Horizontal = true, Vertical = true, Angular = true} end
    if z.Horizontal or z.Vertical then
        local v = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = Vector3.new(z.Horizontal and 0 or v.X, z.Vertical and 0 or v.Y, z.Horizontal and 0 or v.Z)
    end
    if z.Angular then r.AssemblyAngularVelocity = Vector3.zero end
end

-- Boton Dash Cancel de la pestana Fun: Normal / Velocity 0 / Both
function Move.dashCancelMode(mode)
    mode = mode or S.dcMode
    if mode == "Velocity 0" then
        Move.zeroByMode(getRoot())
    elseif mode == "Both" then -- las dos cosas a la vez, en el mismo instante
        Move.zeroByMode(getRoot())
        dashCancel()
        Move.zeroByMode(getRoot())
    else
        dashCancel()
    end
end

local function getSelectedOrTorsoPart(targetModel, fallbackPart)
    if targetModel and targetModel.Parent then
        local list = selTargets()
        if #list > 1 then return fallbackPart end -- varias partes: nodePos(fallbackPart) ya es el punto medio
        if list[1] == "Torso" then
            return targetModel:FindFirstChild("Torso") or targetModel:FindFirstChild("UpperTorso") or fallbackPart
        elseif list[1] == "Head" or list[1] == "Neck" then
            return targetModel:FindFirstChild("Head") or fallbackPart
        end
    end
    return fallbackPart
end

-- =====================================================================
-- PING PREDICTION ENGINE (motor de compensación de ping)
-- Predice dónde estará cada jugador cuando tu acción llegue al servidor:
-- ping adaptativo con jitter, velocidad suavizada, aceleración, gravedad en el aire y comprobación de paredes/suelo.
-- Dentro de una función para no gastar variables locales del script (límite de 200 en Lua).
-- =====================================================================
local PingPred = (function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer

local cfg = {
	active = true,
	visual = false, -- fijo en false (ver M.setVisual)
	compFactor = 0.7,
	jitterW = 0.6,
	maxCompMs = 350,
	maxOfs = 18,
	smooth = 7,
	blendUp = 2.5,
	blendDn = 4.0,
	dirUp = 2.0,
	dirDn = 3.5,
	velMin = 1.5,
	velAlpha = 17.0,
	tpDist = 50,
	rttA = 0.08,
	jitA = 0.06,
	yDamp = 0.1,
	spdClamp = 1.15,
	boundsCheck = true,
	maxOfsRate = 0.8,
	pingFadeLo = 0.03,
	pingFadeHi = 0.07,
	minDt = 1 / 300,
	maxDt = 1 / 15,
	owThresh = 0.05,
	accelAlpha = 3.5,
	accelScale = 0.3,
	staleRate = 1.5,
	staleFade = 0.6,
	groundUp = 10,
	groundDown = 80,
	bodyRadius = 1.2, -- ancho del cuerpo para chocar con paredes
	maxStep = 4,      -- diferencia máxima de altura del suelo (más = borde/vacío: el clon se detiene)
	detailRange = 220, -- más lejos que esto no se valida paredes/suelo (no se usa)
	adaptSmoothMin = 3,
	adaptSmoothMax = 12,
	adaptJitScale = 120,
	velEstimate = true, -- estima la velocidad con los cambios de posicion (si el juego mueve por CFrame / tweens, la reportada llega en 0)
	estWindow = 0.18,   -- ventana (s) para medir el cambio de posicion
}

local net = { rtt = 0, jit = 0.01 }
local ents = {}
local conns = {}
local running = false
local rcP = RaycastParams.new()
rcP.FilterType = Enum.RaycastFilterType.Exclude
pcall(function() rcP.RespectCanCollide = true end) -- ignora piezas sin colisión (efectos, triggers)
local filterTable = {}

local function expAlpha(rate, dt)
	return 1 - math.exp(-rate * dt)
end

local function pingFade(rtt)
	local hi = math.max(cfg.pingFadeHi, net.jit * 2.5)
	if rtt <= cfg.pingFadeLo then return 0 end
	if rtt >= hi then return 1 end
	return (rtt - cfg.pingFadeLo) / (hi - cfg.pingFadeLo)
end

local function compT()
	local raw = net.rtt * 0.5 * cfg.compFactor + net.jit * cfg.jitterW
	local v = math.min(raw * pingFade(net.rtt), cfg.maxCompMs / 1000)
	if v ~= v or v < 0 then return 0 end
	return v
end

local function updateNet()
	local r = lp:GetNetworkPing() * 2
	if r ~= r or r < 0 then r = 0 end
	net.rtt = net.rtt == 0 and r or net.rtt + cfg.rttA * (r - net.rtt)
	net.jit = net.jit + cfg.jitA * (math.abs(r - net.rtt) - net.jit)
end

local function newE()
	return {
		engPos = nil,
		readCF = CFrame.identity,
		lastPP = nil,
		vel = Vector3.zero,
		sVel = Vector3.zero,
		dir = Vector3.zero,
		dcon = 0,
		bld = 0,
		ofs = Vector3.zero,
		pred = CFrame.identity,
		char = nil,
		root = nil,
		hum = nil,
		alive = false,
		ok = false,
		accel = Vector3.zero,
		prevVel = nil,
		airborne = false,
		stale = 0,
		conf = 0,
	}
end

local function rstE(e)
	e.vel = Vector3.zero
	e.sVel = Vector3.zero
	e.dir = Vector3.zero
	e.dcon = 0
	e.bld = 0
	e.ofs = Vector3.zero
	e.ok = false
	e.engPos = nil
	e.lastPP = nil
	e.accel = Vector3.zero
	e.prevVel = nil
	e.airborne = false
	e.stale = 0
	e.conf = 0
end

local function getWS(e)
	return (e.hum and e.hum.WalkSpeed) or 16
end

local function groundY(pt)
	local hit = Workspace:Raycast(pt + Vector3.new(0, 0.5, 0), Vector3.new(0, -12, 0), rcP)
	return hit and hit.Position.Y or nil
end

-- Recorta el destino para que NO atraviese paredes (esfera del ancho del cuerpo) ni se salga del suelo
-- (si bajo el trayecto no hay suelo, o cambia más de maxStep, el destino se queda en el borde).
local function validatePos(origin, target, airborne)
	if not cfg.boundsCheck then return target end
	local disp = target - origin
	local dist = disp.Magnitude
	if dist < 0.15 then return target end
	local dir = disp / dist

	-- 1) paredes
	local okS, wh = pcall(function() return Workspace:Spherecast(origin, cfg.bodyRadius, disp, rcP) end)
	if okS then
		-- ignora el choque inicial si ya te alejas de esa superficie
		if wh and not (wh.Distance < 0.05 and wh.Normal:Dot(dir) >= 0) then
			dist = math.max(wh.Distance - 0.05, 0)
			target = origin + dir * dist
		end
	else
		local rh = Workspace:Raycast(origin, disp, rcP)
		if rh then
			dist = math.max(rh.Distance - 1.2, 0)
			target = origin + dir * dist
		end
	end
	if dist < 0.15 then return target end

	-- 2) bordes / vacío (solo en el suelo; en el aire manda la gravedad)
	if not airborne then
		local g0 = groundY(origin)
		if g0 then
			local n = math.clamp(math.ceil(dist / 2.5), 1, 6)
			local lastOk = 0
			for i = 1, n do
				local gy = groundY(origin + dir * (dist * i / n))
				if not gy or math.abs(gy - g0) > cfg.maxStep then break end
				lastOk = i
			end
			if lastOk < n then
				target = origin + dir * (dist * lastOk / n)
			end
		end
	end
	return target
end

local watched, watchConn = {}, nil -- partes que se estan midiendo (M.watch / M.estVel) y su conexion; M.stop los suelta

-- Estimador de velocidad por cambio de posicion. h = {ts = {}, ps = {}}: tiempos y posiciones recientes.
-- Usa la muestra mas antigua dentro de cfg.estWindow (en vez de frame a frame): asi el ruido y las actualizaciones a saltos se promedian.
local function pushSample(h, p, now)
	local ts, ps = h.ts, h.ps
	local n = #ts
	if n > 0 and (p - ps[n]).Magnitude > cfg.tpDist then -- teleport: se empieza de cero
		table.clear(ts)
		table.clear(ps)
		n = 0
	end
	n = n + 1
	ts[n], ps[n] = now, p
	while n > 2 and now - ts[1] > 0.3 do
		table.remove(ts, 1)
		table.remove(ps, 1)
		n = n - 1
	end
	for i = 1, n - 1 do
		local age = now - ts[i]
		if age <= cfg.estWindow then
			if age < 0.04 then return nil end -- muy poco tiempo para medir
			local v = (p - ps[i]) / age
			local m = v.Magnitude
			if m ~= m or m > 5000 then return nil end
			return v
		end
	end
	return nil
end

local function updE(e, dt)
	local root = e.root
	local cf = root.CFrame
	local p = cf.Position
	local rv = root.AssemblyLinearVelocity
	local rvm = rv.Magnitude
	if rvm ~= rvm or rvm > 5000 then rv = Vector3.zero end

	-- velocidad por cambio de posicion: si no concuerda con la reportada (juego que mueve por CFrame / tweens), manda la estimada
	if cfg.velEstimate then
		local h = e.vh
		if not h then
			h = {ts = {}, ps = {}}
			e.vh = h
		end
		local ev = pushSample(h, p, os.clock())
		if ev and (rv - ev).Magnitude > math.max(4, ev.Magnitude * 0.4) then
			rv = ev
		end
	end

	e.readCF = cf

	local freshData = false
	local engP
	if cfg.visual and e.lastPP and e.engPos then
		if (p - e.lastPP).Magnitude > cfg.owThresh then
			engP = p
			freshData = true
		else
			engP = e.engPos + rv * dt
		end
	else
		engP = p
		freshData = true
	end

	if e.engPos and (engP - e.engPos).Magnitude > cfg.tpDist then
		rstE(e)
		engP = p
		freshData = true
	end

	e.engPos = engP

	local va = expAlpha(cfg.velAlpha, dt)
	e.sVel = e.sVel:Lerp(rv, va)

	local ws = getWS(e)
	local maxSpd = ws * cfg.spdClamp
	local hRaw = Vector3.new(e.sVel.X, 0, e.sVel.Z)
	local hMag = hRaw.Magnitude

	if hMag > maxSpd then
		local s = maxSpd / hMag
		e.vel = Vector3.new(e.sVel.X * s, e.sVel.Y, e.sVel.Z * s)
	else
		e.vel = e.sVel
	end

	if e.prevVel then
		local rawAccel = (e.vel - e.prevVel) / dt
		local ram = rawAccel.Magnitude
		if ram ~= ram or ram > 5000 then rawAccel = Vector3.zero end
		e.accel = e.accel:Lerp(rawAccel, expAlpha(cfg.accelAlpha, dt))
	end
	e.prevVel = e.vel

	e.airborne = e.hum and e.hum.FloorMaterial == Enum.Material.Air

	local hv = Vector3.new(e.vel.X, 0, e.vel.Z)
	local hspd = hv.Magnitude

	if hspd > cfg.velMin then
		local nv = hv.Unit
		if e.dir.Magnitude < 0.1 then
			e.dir = nv
			e.dcon = 0.2
		else
			local dot = math.clamp(nv:Dot(e.dir), 0, 1)
			e.dcon = e.dcon + cfg.dirUp * dt * (dot - e.dcon)
			local nd = e.dir:Lerp(nv, math.clamp(5 * dt, 0, 1))
			e.dir = nd.Magnitude > 0.001 and nd.Unit or nv
		end
		e.bld = math.min(e.bld + cfg.blendUp * dt, 1)
	else
		e.dcon = math.max(e.dcon - cfg.dirDn * dt, 0)
		e.bld = math.max(e.bld - cfg.blendDn * dt, 0)
		if e.bld < 0.01 then e.dir = Vector3.zero end
	end

	if freshData then
		e.stale = 0
	else
		e.stale = e.stale + dt * cfg.staleRate
	end
	local staleMul = math.max(1 - e.stale * cfg.staleFade, 0)

	local sc = e.bld * e.dcon * staleMul
	local ct = compT()
	local adaptSmooth = math.clamp(cfg.smooth - net.jit * cfg.adaptJitScale, cfg.adaptSmoothMin, cfg.adaptSmoothMax)
	local tgt
	if sc > 0.01 then
		local t = ct * sc
		local pv
		if e.airborne then
			local grav = Workspace.Gravity
			pv = e.vel * t + Vector3.new(0, -grav * 0.5 * t * t, 0) + Vector3.new(e.accel.X, 0, e.accel.Z) * (cfg.accelScale * 0.5 * t * t)
		else
			local dampedVel = Vector3.new(e.vel.X, e.vel.Y * cfg.yDamp, e.vel.Z)
			pv = dampedVel * t + Vector3.new(e.accel.X, 0, e.accel.Z) * (cfg.accelScale * 0.5 * t * t)
		end
		tgt = pv
		local m = tgt.Magnitude
		local dynMax = math.min(cfg.maxOfs, ws * ct * cfg.spdClamp)
		if m > dynMax then tgt = tgt * (dynMax / m) end
	else
		tgt = Vector3.zero
	end

	local a = expAlpha(adaptSmooth, dt)
	local desired = e.ofs:Lerp(tgt, a)
	local delta = desired - e.ofs
	local deltaMag = delta.Magnitude
	local maxDelta = maxSpd * dt * cfg.maxOfsRate
	if deltaMag > maxDelta and deltaMag > 0.001 then
		desired = e.ofs + delta * (maxDelta / deltaMag)
	end

	e.ofs = desired
	local ofsMag = e.ofs.Magnitude
	if ofsMag ~= ofsMag then
		e.ofs = Vector3.zero
		ofsMag = 0
	elseif ofsMag < 0.01 then
		e.ofs = Vector3.zero
		ofsMag = 0
	end

	if ofsMag > 0.01 and sc > 0.05 then
		e.conf = math.min(e.conf + 2.0 * dt, 1)
	else
		e.conf = math.max(e.conf - 3.0 * dt, 0)
	end

	local predPos = e.far and (engP + e.ofs) or validatePos(engP, engP + e.ofs, e.airborne)
	e.pred = (cf - p) + predPos
	e.ok = true
end

local M = {}

function M.start()
	if running then return end
	running = true

	conns.leave = Players.PlayerRemoving:Connect(function(pl)
		ents[pl] = nil
	end)

	conns.hb = RunService.Heartbeat:Connect(function(rawDt)
		if not cfg.active then return end
		local dt = math.clamp(rawDt, cfg.minDt, cfg.maxDt)
		updateNet()

		local pls = Players:GetPlayers()
		table.clear(filterTable)
		local fi = 0
		for i = 1, #pls do
			local ch = pls[i].Character
			if ch then fi = fi + 1; filterTable[fi] = ch end
		end
		local thrown = Workspace:FindFirstChild("Thrown") -- efectos del juego: no cuentan como paredes
		if thrown then fi = fi + 1; filterTable[fi] = thrown end
		rcP.FilterDescendantsInstances = filterTable

		local mc = lp.Character
		local mr = mc and mc:FindFirstChild("HumanoidRootPart")
		local myPos = mr and mr.Position

		for i = 1, #pls do
			local pl = pls[i]
			if pl ~= lp then
				local ch = pl.Character
				if ch then
					local root = ch:FindFirstChild("HumanoidRootPart")
					local hum = ch:FindFirstChild("Humanoid")
					if root and hum and hum.Health > 0 then
						local e = ents[pl]
						if not e then e = newE(); ents[pl] = e end
						if e.char ~= ch then
							rstE(e)
							e.char = ch
						end
						e.root = root
						e.far = myPos ~= nil and (root.Position - myPos).Magnitude > cfg.detailRange
						e.hum = hum
						e.alive = true
						updE(e, dt)
						if cfg.visual and root.Parent then
							root.CFrame = e.pred
							e.lastPP = e.pred.Position
						else
							e.lastPP = nil
						end
					else
						local e = ents[pl]
						if e and e.alive then
							e.alive = false
							if cfg.visual and e.ok and e.root and e.root.Parent and e.engPos then
								e.root.CFrame = (e.readCF - e.readCF.Position) + e.engPos
							end
						end
					end
				else
					local e = ents[pl]
					if e then e.alive = false end
				end
			end
		end
	end)
end

function M.stop()
	running = false
	if watchConn then watchConn:Disconnect() watchConn = nil end
	table.clear(watched)
	for k, c in pairs(conns) do c:Disconnect(); conns[k] = nil end
	for _, e in pairs(ents) do
		if cfg.visual and e.ok and e.root and e.root.Parent and e.engPos then
			e.root.CFrame = (e.readCF - e.readCF.Position) + e.engPos
		end
	end
	table.clear(ents)
	table.clear(filterTable)
	rcP.FilterDescendantsInstances = filterTable
end

function M.predicted(pl)
	local e = ents[pl]
	return e and e.ok and e.pred.Position or nil
end

function M.predictedCF(pl)
	local e = ents[pl]
	return e and e.ok and e.pred or nil
end

function M.partPos(pl, name)
	local e = ents[pl]
	if not e or not e.ok or not e.char or not e.engPos then return nil end
	local pt = e.char:FindFirstChild(name)
	if not pt then return nil end
	return e.pred.Position + (pt.Position - e.readCF.Position)
end

function M.headPos(pl)
	return M.partPos(pl, "Head")
end

function M.leadPoint(pl, projSpd)
	local e = ents[pl]
	if not e or not e.ok then return nil end
	if not projSpd or projSpd <= 0 then return e.pred.Position end
	local mc = lp.Character
	local mr = mc and mc:FindFirstChild("HumanoidRootPart")
	if not mr then return e.pred.Position end
	local d = (e.pred.Position - mr.Position).Magnitude
	local t = d / projSpd + net.rtt * 0.5
	return e.pred.Position + e.vel * t + e.accel * (cfg.accelScale * 0.5 * t * t)
end

function M.nearest(fov, rng, los)
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	fov = fov or 15
	rng = rng or 500
	local o = cam.CFrame.Position
	local l = cam.CFrame.LookVector
	local best, bs = nil, math.huge
	for pl, e in pairs(ents) do
		if e.ok and e.alive then
			local dv = e.pred.Position - o
			local dm = dv.Magnitude
			if dm > 0.1 and dm < rng then
				local ang = math.deg(math.acos(math.clamp(l:Dot(dv / dm), -1, 1)))
				if ang < fov then
					if los then
						local hit = Workspace:Raycast(o, dv, rcP)
						if hit then continue end
					end
					local sc = ang + dm * 0.01
					if sc < bs then best, bs = pl, sc end
				end
			end
		end
	end
	return best
end

function M.velocity(pl)
	local e = ents[pl]
	return e and e.vel or nil
end

function M.moving(pl, t)
	local e = ents[pl]
	return e ~= nil and e.vel.Magnitude > (t or cfg.velMin)
end

function M.offset(pl)
	local e = ents[pl]
	return e and e.ofs or nil
end

function M.confidence(pl)
	local e = ents[pl]
	return e and e.conf or 0
end

function M.stats()
	return {
		rtt = net.rtt,
		rttMs = net.rtt * 1000,
		jitter = net.jit,
		jitterMs = net.jit * 1000,
		compMs = compT() * 1000,
		oneWayMs = net.rtt * 500,
	}
end

function M.allPreds()
	local r = {}
	for pl, e in pairs(ents) do
		if e.ok and e.alive then
			r[pl] = {
				position = e.pred.Position,
				cframe = e.pred,
				velocity = e.vel,
				offset = e.ofs,
				acceleration = e.accel,
				confidence = e.conf,
				airborne = e.airborne,
			}
		end
	end
	return r
end

function M.setVisual(on)
	-- DESACTIVADO: reescribir el CFrame real de otros jugadores cada frame rompe colisiones y animaciones
	-- y los teletransporta al apagarlo. La predicción se usa solo para apuntar el pull (invisible).
	if true then cfg.visual = false return end
	if not on and cfg.visual then
		for _, e in pairs(ents) do
			if e.ok and e.root and e.root.Parent and e.engPos then
				e.root.CFrame = (e.readCF - e.readCF.Position) + e.engPos
			end
			e.ofs = Vector3.zero
			e.lastPP = nil
			e.stale = 0
			e.conf = 0
		end
	end
	cfg.visual = on
end

function M.setActive(on)
	cfg.active = on
	if not on then M.setVisual(false) end
end

function M.config()
	return cfg
end

-- Añadidos para integrarlo con el pull
-- ===== velocidad estimada de CUALQUIER parte (NPCs y objetivos que no son jugadores) =====
local function bodyPart(part) -- se mide el cuerpo (HumanoidRootPart) aunque el pull apunte al torso o la cabeza
	local m = part:FindFirstAncestorOfClass("Model")
	return (m and m:FindFirstChild("HumanoidRootPart")) or part
end

local function watchStep()
	local now = os.clock()
	for part, w in pairs(watched) do
		if not part.Parent or now - w.q > 2 then
			watched[part] = nil
		else
			w.vel = pushSample(w, part.Position, now)
		end
	end
	if next(watched) == nil and watchConn then
		watchConn:Disconnect()
		watchConn = nil
	end
end

-- empieza a medir esta parte (dejar de consultarla durante 2 s la suelta sola)
function M.watch(part)
	if not part or not part.Parent then return end
	part = bodyPart(part)
	local w = watched[part]
	if not w then
		w = {ts = {}, ps = {}, q = 0}
		watched[part] = w
	end
	w.q = os.clock()
	if not watchConn then watchConn = RunService.Heartbeat:Connect(watchStep) end
end

-- La mejor velocidad conocida: la que reporta la fisica, salvo que no concuerde con el movimiento real (entonces la estimada)
function M.estVel(part)
	if not part or not part.Parent then return Vector3.zero end
	local body = bodyPart(part)
	M.watch(body)
	local okV, rv = pcall(function() return body.AssemblyLinearVelocity end)
	if not okV or not rv then rv = Vector3.zero end
	local w = watched[body]
	local ev = w and w.vel
	if cfg.velEstimate and ev and (rv - ev).Magnitude > math.max(4, ev.Magnitude * 0.4) then
		return ev
	end
	return rv
end

function M.delta(pl) -- desplazamiento predicho (posición predicha - posición real), ya validado contra paredes
	local e = ents[pl]
	if not e or not e.ok then return nil end
	return e.pred.Position - e.readCF.Position
end
function M.comp() return compT() end           -- segundos de adelanto que se aplican hoy (ping + jitter, ya con tope)
function M.validate(origin, target, airborne) return validatePos(origin, target, airborne) end
function M.isAirborne(pl) local e = ents[pl] return e ~= nil and e.airborne == true end
function M.isVisual() return cfg.visual end    -- si es true, la posición real ya viene predicha en pantalla
function M.setCompFactor(f) cfg.compFactor = f end

return M
end)()


-- Teletransporte exacto por CFrame sobre el objetivo. Conserva la rotación del personaje.
-- La camara NO se toca (como Ego Dash Hub): el script de camara de Roblox ya recalcula su posicion cada frame desde tu personaje.
local function snapRootTo(r, goalPos)
    pcall(function()
        local rot = r.CFrame - r.CFrame.Position
        r.Parent:PivotTo(CFrame.new(goalPos) * rot)
    end)
end

-- =====================================================================
-- IK (los tres pulls): cinematica inversa analitica en el plano X/Z
-- =====================================================================
-- Un personaje no tiene cadena de huesos que resolver, asi que el "IK" aqui es el equivalente que si cabe en el motor: dado el
-- efector (tu root) y la meta (el objetivo, que se mueve), se calcula en forma CERRADA (sin iterar, O(1) por frame) la velocidad
-- que lo lleva a la meta. Tres pasos, los mismos que usa un IK de verdad:
--   1) SOLUCION: interceptacion analitica. Se resuelve |r + v t| = s t  (r = posicion relativa del objetivo, v = su velocidad,
--      s = tu velocidad) -> (v.v - s^2) t^2 + 2 (r.v) t + r.r = 0. La raiz positiva mas pequena es el tiempo de contacto t, y el
--      punto al que se apunta es objetivo + v t. Si no hay solucion (el objetivo huye mas rapido que tu) se apunta directo.
--   2) LIMITE DE GIRO ("joint rate"): la direccion gira hacia la solucion con una ganancia alta (TURN) para filtrar el ruido de la
--      velocidad del objetivo; cerca de la meta (< NEAR studs) la ganancia sube a 1 y apunta directo, asi llegas exacto.
--   3) LIMITE DE ALCANCE ("reach"): quien llama nunca deja que la velocidad supere distancia / dt, asi no te pasas del objetivo.
-- Sin Instance, sin tablas nuevas por frame y sin raycasts: solo aritmetica. Lo usan Magnetic V1, Magnetic V2 y Strength V1.
local IK = {TURN = 60, NEAR = 3}

-- tiempo de interceptacion (0 = sin solucion); tMax = tope de cuanto se adelanta (s)
function IK.intercept(rx, rz, vx, vz, speed, tMax)
    local a = vx * vx + vz * vz - speed * speed
    local b = 2 * (rx * vx + rz * vz)
    local c = rx * rx + rz * rz
    local t
    if math.abs(a) < 1e-4 then
        if math.abs(b) > 1e-6 then t = -c / b end
    else
        local disc = b * b - 4 * a * c
        if disc >= 0 then
            local sq = math.sqrt(disc)
            local t1, t2 = (-b - sq) / (2 * a), (-b + sq) / (2 * a)
            if t1 > 0 and t2 > 0 then t = math.min(t1, t2) elseif t1 > 0 then t = t1 elseif t2 > 0 then t = t2 end
        end
    end
    if not t or t ~= t or t <= 0 then return 0 end
    return math.min(t, tMax)
end

-- Giro de la direccion hacia la solucion con SLERP PLANO. Las direcciones del pull son siempre horizontales (X/Z), asi que el slerp se
-- reduce a girar `cur` una fraccion `a` del angulo con signo que lo separa de `ideal`: el mismo resultado que CFrame:Lerp en yaw (velocidad
-- angular constante), pero con puro math.atan2 / cos / sin: sin CFrame, sin tablas, nada que recoger por frame. A diferencia del
-- Vector3:Lerp, en un giro de casi 180 grados no se queda sin longitud ni salta de golpe: gira de forma continua. Lo usan los tres pulls.
function IK.turn(cur, ideal, a)
    local cx, cz, ix, iz = cur.X, cur.Z, ideal.X, ideal.Z
    local ang = math.atan2(cx * iz - cz * ix, cx * ix + cz * iz) * a -- angulo con signo de cur a ideal, por la fraccion a
    local c, s = math.cos(ang), math.sin(ang)
    local x, z = cx * c - cz * s, cx * s + cz * c
    local m = math.sqrt(x * x + z * z)
    if m < 1e-6 then return ideal end
    return Vector3.new(x / m, 0, z / m)
end

-- st = estado del pull ({dir}); rp = tu posicion; aim = donde esta el objetivo ahora (ya con la compensacion de ping);
-- tv = velocidad X/Z del objetivo (nil = sin prediccion); speed = la velocidad con la que de verdad vas a ir (el tiempo de contacto sale de ella);
-- devuelve (direccion unitaria X/Z, distancia horizontal al punto de contacto)
function IK.solve(st, rp, aim, tv, speed, dt, tMax)
    local rx, rz = aim.X - rp.X, aim.Z - rp.Z
    local vx, vz = 0, 0
    if tv then vx, vz = tv.X, tv.Z end
    local t = (vx ~= 0 or vz ~= 0) and IK.intercept(rx, rz, vx, vz, speed, tMax) or 0
    local ax, az = rx + vx * t, rz + vz * t
    local am = math.sqrt(ax * ax + az * az)
    if am < 1e-4 then return st.dir or Vector3.zero, 0 end
    local ideal = Vector3.new(ax / am, 0, az / am)
    local dir = st.dir
    if dir then
        local a = 1 - math.exp(-dt * IK.TURN)
        a = 1 - (1 - a) * math.clamp(am / IK.NEAR, 0, 1)
        dir = IK.turn(dir, ideal, a)
    else
        dir = ideal -- el primer frame sale directo a la solucion
    end
    st.dir = dir
    return dir, am
end

-- =====================================================================
-- PULL
--   Magnetic V1  = AssemblyLinearVelocity (X/Z) directo cada frame, a Pull Speed
--   Magnetic V2  = LinearVelocity (constraint), a Pull Speed
--   Strength V1  = Ego Dash Hub: velocidad propia = Pull Strength (15-100), escrita en AssemblyLinearVelocity (X/Z; la Y queda libre).
--                  Ademas: Smooth End de Ego Dash Hub
-- Los tres: direccion por IK (arriba); Deceleration / Smooth / Curve / Flow / Magnet Blend / Natural Pull como siempre; y, si Braking esta ON,
-- el stepped decay del dash (x0.95 por tick de 1/60 s + el frenazo final en escalones, ver "RELOJ Y CURVA DEL DASH"; apagado por defecto).
-- En todos la Y la llevan Vertical Impulse / Max Force.
-- =====================================================================
-- Curvas del arranque / frenado (x de 0 a 1). Se usan cuando Smooth esta ON.
local CURVES = {
    ["Linear"] = function(x) return x end,
    ["In"] = function(x) return x * x end,
    ["Out"] = function(x) return x * (2 - x) end,
    ["In-Out"] = function(x) return x * x * (3 - 2 * x) end,
    ["Expo"] = function(x) if x >= 1 then return 1 end return 1 - 2 ^ (-10 * x) end,
}
local function curveShape(x)
    x = math.clamp(x, 0, 1)
    return (CURVES[S.curve] or CURVES["In-Out"])(x)
end

-- =====================================================================
-- EGO PIVOT (en la tabla Move para no gastar variables locales del script)
-- =====================================================================
-- Entraste en el Pivot Range? Distancia horizontal a la meta, mirando tambien el tramo recorrido desde el frame anterior: con un dash
-- rapido puedes cruzar un rango de 0.1 studs entre dos frames. st = estado de este pull.
function Move.pivotHit(st, pos, aim)
    local rel = pos - aim
    local prev = st.rel or rel
    st.rel = rel
    local dx, dz = rel.X - prev.X, rel.Z - prev.Z
    local len2 = dx * dx + dz * dz
    local k = 1
    if len2 > 1e-8 and len2 < 225 then k = math.clamp(-(prev.X * dx + prev.Z * dz) / len2, 0, 1) end -- salto > 15 studs: no cuenta el tramo
    local x, z = prev.X + dx * k, prev.Z + dz * k
    local range = math.clamp(tonumber(S.pivotRange) or 1, 0.1, 2) + 0.001
    return x * x + z * z <= range * range and math.abs(rel.Y) <= 8
end

-- cancela el dash: el guardado y cualquier otro mover del root que no sea el del pull
function Move.killDash(r)
    if dashVelocity and dashVelocity.Parent then pcall(function() dashVelocity:Destroy() end) end
    dashVelocity = nil
    for _, v in ipairs(r:GetChildren()) do
        if v.Name ~= "EgoPullLinearVelocity" and (v:IsA("BodyVelocity") or v:IsA("LinearVelocity")) then pcall(function() v:Destroy() end) end
    end
end

-- PivotTo a la meta + tu desplazamiento (derecha / arriba / delante DEL OBJETIVO) y quieto ahi.
-- Siempre cancela el dash y pone la velocidad a 0. Pivot Intensity = que parte del camino hasta ese punto recorre.
function Move.doPivot(r, aim, part, targetModel)
    local body = (targetModel and targetModel:FindFirstChild("HumanoidRootPart")) or part
    local look = body.CFrame.LookVector
    local front = Vector3.new(look.X, 0, look.Z)
    front = front.Magnitude > 0.001 and front.Unit or Vector3.new(0, 0, -1)
    local right = Vector3.new(-front.Z, 0, front.X)
    local point = aim + right * (tonumber(S.pivotX) or 0) + Vector3.new(0, tonumber(S.pivotY) or 0, 0) + front * (tonumber(S.pivotZ) or 0)
    Move.killDash(r)
    local k = math.clamp((tonumber(S.pivotIntensity) or 100) / 100, 0.1, 1)
    snapRootTo(r, r.Position:Lerp(point, k))
    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero
end

local function startPull(part)
    local DC = Move.dash
    -- Ego Physics: si el modulo aun no ha bajado, no se empieza un pull a medias
    local physMod = nil
    if S.mode == "Ego Physics" and S.egoPivot ~= "Pivot Only" then
        physMod = Move.physMod and Move.physMod.get()
        if not physMod then
            if Move.physMod then Move.physMod.sync() end
            Move.notify("Ego Physics", "Module is still loading", {Kind = "warn", Duration = 2})
            return
        end
    end
    stopPull(false)
    Dbg.pullStart, Dbg.log = os.clock(), {}
    Ghost.start()
    local root = getRoot()
    if not root or not part or not part.Parent then return end

    local targetModel = part:FindFirstAncestorOfClass("Model")
    Move.endLock() -- un pull nuevo suelta el lock (como en Ego Dash Hub)
    local pivotOnly = S.egoPivot == "Pivot Only" -- sin pull: PivotTo directo (en automatico, cuando Facing detecta dentro de la ventana)
    local pivotAfter = S.egoPivot == "Pull + Pivot" -- corre el pull elegido y el pivot entra al llegar al rango
    -- Frog Jump: la ventana cubre el pull y luego Frog Window segundos mas (se alarga al terminar el pull)
    Move.frogStart(pivotOnly and 0 or S.pullDuration)
    if not pivotOnly then createPullPlatform(root, targetModel, part) end
    applyNoclipForModel(targetModel)

    if not pivotOnly and S.dashCancel and dashVelocity and dashVelocity.Parent then
        pcall(function() dashVelocity:Destroy() end)
    end

    -- La meta sube goalLift (Height Clearance + Land Height + altura automatica de Land On Top): la MISMA que usa la deteccion. Constante durante el pull.
    Move.pullVy = nil
    local clearanceOffset = Vector3.new(0, goalLift(targetModel, part), 0)
    local vertTrack = S.mode == "Pull Force" or S.landOnTop or (tonumber(S.landAdjust) or 0) ~= 0 -- hay que subir / bajar hasta la meta (si no, la altura no llega a cerrarse)

    -- velocidad horizontal del objetivo (limitada para ignorar valores absurdos por lag)
    local function flatVelOf(p)
        local tv = PingPred.estVel(p) -- reportada o, si no concuerda con el movimiento real (CFrame / tweens), estimada
        local flat = Vector3.new(tv.X, 0, tv.Z)
        if flat.Magnitude > 150 then flat = flat.Unit * 150 end
        return flat
    end

    -- Ping Compensation: jugadores -> motor de predicción; NPCs -> velocidad x retraso de red
    local targetPlayer = targetModel and Players:GetPlayerFromCharacter(targetModel)

    local function compensatedPos(p)
        local pos = nodePos(p)
        if not S.pingComp then return pos end
        if targetPlayer then
            if PingPred.isVisual() then return pos end -- en modo visual la posición ya viene predicha
            local pp = PingPred.partPos(targetPlayer, p.Name)
            return pp and (pp + (pos - p.Position)) or pos -- (pos - p.Position) = bajada del cuello, 0 en el resto
        end
        local c = PingPred.comp()
        if c > 0 then return pos + flatVelOf(p) * c end
        return pos
    end

    local function targetFlatVel(p)
        if targetPlayer then
            local v = PingPred.velocity(targetPlayer)
            if v then return Vector3.new(v.X, 0, v.Z) end
        end
        return flatVelOf(p)
    end

    if pivotOnly then
        local aim = nodePos(part) + clearanceOffset
        if S.pingComp then
            local off = compensatedPos(part) + clearanceOffset - aim
            if off.Magnitude > 2 then off = off.Unit * 2 end
            aim += off
        end
        Move.doPivot(root, aim, part, targetModel)
        Move.pullEnded(targetModel)
        stopPull(true)
        return
    end
    setHorizontalVelocityZero(root)

    -- Mode (se fija al empezar el pull). Solo cambia COMO se aplica la velocidad y de DONDE sale su valor; la direccion (IK), el frenado
    -- (stepped decay), el snap, Inertia, Zero Velocity... son los mismos en los tres.
    local useStrength = S.mode == "Strength V1"
    -- Strength V1 puede usar el constraint LinearVelocity en vez de escribir AssemblyLinearVelocity (strVel)
    local useConstraint = useStrength and S.strVel == "LinearVelocity"
    local useDirect = physMod ~= nil or (S.mode == "Magnetic V1") or (useStrength and not useConstraint) -- true = AssemblyLinearVelocity, false = LinearVelocity
    local useForce = S.mode == "Pull Force" -- LinearVelocity en los 3 ejes
    local pfGain = math.clamp(tonumber(S.pfGain) or 15, 5, 40)
    local fixedMode = useStrength and S.fixedGoal and true or false -- Fixed Goal: la meta se fija en el primer frame
    local fixedAim = nil
    local lv = setupLinearMotion(root, useDirect)
    if not lv then return end
    if physMod then Move.killDash(root) end -- la fisica propia necesita ser la unica que mueve
    local phys = nil -- sesion de Ego Physics de este pull

    local duration = S.pullDuration
    local timeLimit = duration -- Ego Physics puede alargarlo (Max Speed)
    local strength = math.clamp(math.floor((tonumber(S.pullStrength) or 35) + 0.5), 15, 100)

    -- Velocidad base: Magnetic V1 / V2 = Pull Speed; Strength V1 = Pull Strength (15-100).
    local baseSpeed = useStrength and strength or math.max(tonumber(S.pullSpeed) or 160, 1)
    local maxSpeed = baseSpeed -- velocidad de referencia del pull (Inertia y Natural Pull parten de ella)

    -- STRENGTH V1, velocidad segun la distancia horizontal que queda respecto a la de salida (x = 1 lejos, 0 encima del objetivo).
    --   Far Fast:  factor = (1 - I) + 2*I*x      Near Fast: factor = (1 + I) - 2*I*x
    --   I = Distance Intensity; velocidad = Pull Strength x factor, siempre entre Min Speed y Max Speed.
    --   Con I = 0 (y Speed Mode = Intensity) no hay ley: velocidad constante con Deceleration / Smooth.
    local dI = math.clamp((tonumber(S.strDistIntensity) or 60) / 100, 0, 1)
    local minS = math.clamp(tonumber(S.strMinSpeed) or 8, 1, 200)
    local maxS = math.clamp(tonumber(S.strMaxSpeed) or 120, 5, 400)
    if minS > maxS then minS = maxS end
    local startDistRef = nil -- distancia al empezar (referencia de la ley)
    local nearFar = useStrength and S.strSpeedMode == "Near / Far"
    local distLaw = useStrength and (nearFar or dI > 0)
    local farFast = S.strCurve ~= "Near Fast"
    local nearS, farS = 0, 0
    if nearFar then
        nearS = math.clamp(tonumber(S.strNear) or 15, 5, 250)
        farS = math.clamp(tonumber(S.strFar) or 55, 5, 250)
        maxSpeed = math.max(nearS, farS) -- referencia para Flow / Natural Pull / Inertia
    end
    local speedsUp = (nearFar and nearS > farS) or (not nearFar and distLaw and not farFast) -- acelera al acercarse
    local function lawSpeed(d)
        local x = 1
        if d and startDistRef then x = math.clamp(d / math.max(startDistRef, 2), 0, 1) end
        if nearFar then return nearS + (farS - nearS) * x end
        local f = farFast and ((1 - dI) + 2 * dI * x) or ((1 + dI) - 2 * dI * x)
        return math.clamp(baseSpeed * f, minS, maxS)
    end

    -- Reloj del dash (solo cuenta con Braking ON). Sync ON: los escalones del stepped decay caen en los mismos ticks que los del dash.
    -- Sync OFF (o sin dash reciente): los escalones se cuentan desde que empieza el pull.
    local now0 = os.clock()
    local mt0 = DC.moveStart(now0)
    local dcSynced = (S.sync and mt0 ~= nil) and true or false
    local dcTick0 = dcSynced and math.floor((now0 - mt0) * DC.TICK) or 0

    local function applyPullVel(v) -- v = velocidad X/Z deseada (la Y de v se ignora; la vertical es Move.pullVy si Land On Top la manda)
        if useDirect then
            local r0 = getRoot()
            if r0 then
                local c = r0.AssemblyLinearVelocity
                -- Y con un solo escritor: con Vertical Impulse + Land On Top la Y la lleva solo el impulso (lee Move.pullVy); si no, la escribe el pull
                local y = (Move.pullVy and not Move.impConn) and Move.pullVy or c.Y
                r0.AssemblyLinearVelocity = Vector3.new(v.X, y, v.Z)
            end
        elseif pullLinearVel and pullLinearVel.Parent then
            -- Max Force en X, Y y Z. La Y sostiene tu altura (velocidad vertical = Impulse Lift si Vertical Impulse esta ON, si no 0) y se suelta
            -- mientras subes (salto / Frog Jump) para no frenar esos saltos; al llegar arriba vuelve a sostenerte.
            local mf = Move.maxForce()
            local lift = Move.pullVy or (S.vImpulse and math.clamp(S.vImpulseLift or 0, 0, 40) or 0)
            local r0 = getRoot()
            local fy = (r0 and r0.AssemblyLinearVelocity.Y > lift + 1) and 0 or mf
            if Move.pullVy and Move.impConn then fy = 0 end -- Y con un solo escritor: el impulso
            if useForce and r0 then -- nunca suelta la Y, y la fuerza siempre supera tu peso (3x) aunque Max Force sea bajo
                lift = Move.pullVy or 0
                fy = math.max(mf, r0.AssemblyMass * workspace.Gravity * 3)
            end
            pullLinearVel.MaxAxesForce = Vector3.new(mf, fy, mf)
            pullLinearVel.VectorVelocity = Vector3.new(v.X, lift, v.Z)
        end
    end

    local t0 = os.clock()
    local stopDist = 0.1
    local LEAD_MAX = 0.2 -- tope de cuanto se adelanta el IK al objetivo (s)
    local SNAP_MAX = math.clamp(tonumber(S.snapRange) or 0.1, 0.1, 2) -- el snap solo corrige cuando estas a SNAP_MAX studs (horizontal) del objetivo (Snap Range)
    local MAG_LIMIT = math.max(stopDist * 2.5, 1.25, SNAP_MAX) -- limite 3D para comprobar que llegaste (crece si subes el Snap Range)
    local POS_LIMIT = math.max(stopDist * 3, 1.5, SNAP_MAX)
    local SNAP_COMP_MAX = 2.0 -- máximo desplazamiento extra del snap por la compensación de ping
    local finishingZeroVel = false
    local ik = {} -- estado del IK de este pull (la direccion filtrada)
    local decelRadius = 5.0
    local startDist = nil -- distancia horizontal al empezar el pull
    local lastVel = Vector3.zero -- ultima velocidad X/Z aplicada (Smooth Velocity To 0 baja desde ella)
    local ramp = nil -- {t0, T, v0, conn}: bajada suave de la velocidad al terminar el pull
    local lastH = nil -- distancia horizontal del frame anterior (la usa la ley de velocidad de Strength V1 antes de resolver el IK)
    local lastSpeed = nil -- velocidad horizontal que se aplico el frame anterior (la usa el IK para calcular el tiempo de contacto)
    local flowDir, flowSpeed = nil, 0 -- Flow: direccion y velocidad suavizadas
    local natVel = nil -- Natural Pull: velocidad X/Z que se aplica de verdad (aceleracion limitada)
    local pivotState = {} -- Pull + Pivot: posicion relativa del frame anterior
    local INSTANT_DIST = 0.3  -- Instant Stop: "pegado" = a 0.3 studs (horizontal) del objetivo REAL
    local INSTANT_SPEED = 6   -- ... y con velocidad calculada de 6 studs/s o menos
    local instantCount = 0    -- frames seguidos cumpliendo lo anterior (hacen falta 2)

    -- Inercia: despues del pull sigue empujando hacia la posicion ACTUAL del objetivo
    -- (asi te quedas pegado aunque se mueva) y la velocidad baja a 0 en Inertia Time.
    local function inertiaPhase(myLV)
        local amount = math.clamp((S.inertiaAmount or 0) / 100, 0, 1.5)
        local T = S.inertiaTime or 0
        local okS, sig = pcall(function() return RunService.PreSimulation end)
        if not okS or not sig then sig = RunService.Heartbeat end
        local tStart = os.clock()
        while alive do
            local dt = sig:Wait()
            local r2 = getRoot()
            local el = os.clock() - tStart
            if not r2 or el >= T or not myLV.Parent then break end
            local refP = (part and part.Parent and part) or getTargetNode(targetModel)
            if not refP or not refP.Parent then break end
            local goal = nodePos(refP) + clearanceOffset
            local to = Vector3.new(goal.X - r2.Position.X, 0, goal.Z - r2.Position.Z)
            local h = to.Magnitude
            local g = math.clamp(1 - el / T, 0, 1)
            g = g * g * (3 - 2 * g) -- baja suave hasta 0
            local safeDt = math.max(dt or (1 / 60), 1 / 240)
            local fs = math.min(maxSpeed * amount * g, h / safeDt) -- nunca pasarse del objetivo
            -- feedforward del IK: ademas de corregir hacia donde esta el objetivo, llevas SU velocidad (peso = Inertia Strength, hasta 100%, y baja
            -- a 0 con g). Asi sigues pegado aunque corra, en vez de ir siempre un paso detras de el.
            local ff = targetFlatVel(refP) * (math.min(amount * 3, 1) * g)
            applyPullVel(((h > 0.001) and ((to / h) * fs) or Vector3.zero) + ff)
        end
    end

    -- Que hacer despues del pull: solo Inertia
    local function tailMode()
        if S.inertia and (S.inertiaAmount or 0) > 0 and (S.inertiaTime or 0) > 0 then return "inertia" end
        return nil
    end
    local function runTail(mode, myLV)
        inertiaPhase(myLV)
    end

    -- Zero Velocity On Snap: con snap (el snap solo ocurre a <= SNAP_MAX = Snap Range studs del objetivo) la velocidad se pone a 0
    -- segun Zero Velocity Mode (por defecto All = lineal y angular, tambien la Y). Sin snap (fuera de ese rango) se pasa a "dash velocity a 0":
    -- se destruye la velocidad del dash del juego y X/Z a 0 (la Y queda como esta).
    -- Zero Velocity Mode es multi-select (set): Horizontal = X/Z, Vertical = Y, Angular = giro. Puedes elegir 1, 2 o los 3.
    local function zeroSet()
        local z = S.zeroVelMode
        if type(z) ~= "table" then return {Horizontal = true, Vertical = true, Angular = true} end
        return z
    end
    local function zeroByMode(r, skipH) -- skipH: la bajada suave ya se ocupa de la velocidad horizontal
        local z = zeroSet()
        local zh = z.Horizontal and not skipH
        if zh or z.Vertical then
            local v = r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity = Vector3.new(zh and 0 or v.X, z.Vertical and 0 or v.Y, zh and 0 or v.Z)
        end
        if z.Angular then
            r.AssemblyAngularVelocity = Vector3.zero
        end
    end

    -- SMOOTH VELOCITY TO 0 (como Smooth End): al terminar el pull la velocidad X/Z no cae de golpe a 0, baja con smoothstep desde la que llevabas.
    -- Intensidad 0-100 %: duracion 30 ms a 300 ms y deslizamiento maximo permitido tras el snap (0.25 a 1.5 studs). El deslizamiento es
    -- velocidad x duracion / 2, asi que con una velocidad alta la bajada se acorta sola para no pasarte del objetivo (si queda < 20 ms se corta como siempre).
    -- Solo en finish() (Instant Stop corta al instante y con Inertia ON ella lleva el final). La conexion vive en pullConn: stopPull la corta.
    local function rampRunning()
        return ramp ~= nil and ramp.conn ~= nil and ramp.conn.Connected and not ramp.done
    end
    local function startRamp()
        if not S.smoothZero or ramp then return rampRunning() end
        local amt = math.clamp((tonumber(S.smoothZeroAmount) or 50) / 100, 0, 1)
        local T = 0.03 + 0.27 * amt
        local hs = lastVel.Magnitude
        if hs > 0.5 then T = math.min(T, 2 * (0.25 + 1.25 * amt) / hs) end
        if T < 0.02 then return false end
        local okS, sig = pcall(function() return RunService.PreSimulation end)
        if not okS or not sig then sig = RunService.Heartbeat end
        local rr = {t0 = os.clock(), T = T, v0 = lastVel, done = false}
        ramp = rr
        rr.conn = sig:Connect(function()
            local k = (os.clock() - rr.t0) / rr.T
            if k >= 1 then
                rr.done = true
                rr.conn:Disconnect()
                applyPullVel(Vector3.zero)
                return
            end
            applyPullVel(rr.v0 * (1 - k * k * (3 - 2 * k)))
        end)
        pullConn = rr.conn
        return true
    end

    local function settleAfterSnap(r, snapped)
        if not S.snapZeroVel or not r or not r.Parent then return end
        if snapped then
            if zeroSet().Horizontal and not rampRunning() then
                applyPullVel(Vector3.zero)
            end
            zeroByMode(r, rampRunning())
        else
            local dv = dashVelocity
            dashVelocity = nil
            if dv and dv.Parent then pcall(function() dv:Destroy() end) end
            if not rampRunning() then setHorizontalVelocityZero(r) end
        end
    end

    local function finish()
        if finishingZeroVel then return end
        finishingZeroVel = true
        Move.pullVy = nil
        if pullConn then pullConn:Disconnect() pullConn = nil end

        local tail = tailMode()
        local myLV = pullLinearVel

        -- Freno inmediato: la ultima velocidad (hasta la del dash / Pull Strength)
        -- seguia activa durante los frames de comprobacion y arrastraba al personaje. Con Smooth Velocity To 0 baja suave en vez de cortarse.
        -- (Con Inertia activa no se frena aqui: ella se encarga del final.)
        if not tail then
            if not startRamp() then
                applyPullVel(Vector3.zero)
                setHorizontalVelocityZero(getRoot())
            end
        end

        task.spawn(function()
            local r = getRoot()
            if not r then
                stopPull(true)
                return
            end

            -- Frame 1: mira si está en posición según .Magnitude
            RunService.Heartbeat:Wait()
            if not alive or not r.Parent then
                stopPull(true)
                return
            end

            local refPart = (part and part.Parent and part) or getTargetNode(targetModel)
            if not refPart then
                stopPull(true)
                return
            end

            local magDist = (r.Position - (nodePos(refPart) + clearanceOffset)).Magnitude
            local magOk = magDist <= MAG_LIMIT

            -- Frame 2: mira si está en la posición seleccionada / torso
            RunService.Heartbeat:Wait()
            if not alive or not r.Parent then
                stopPull(true)
                return
            end

            local torsoOrSelectedPart = getSelectedOrTorsoPart(targetModel, refPart)
            local posOk = false
            if torsoOrSelectedPart and torsoOrSelectedPart.Parent then
                local selectedGoal = nodePos(torsoOrSelectedPart) + clearanceOffset
                local posDist = (r.Position - selectedGoal).Magnitude
                posOk = posDist <= POS_LIMIT
            end

            local snapped = false
            if magOk and posOk then
                -- 1) Snap: CFrame exacto sobre el objetivo (solo aquí: dentro del pull y ya muy cerca)
                if S.tpSnap then
                    local visible = nodePos(refPart) + clearanceOffset
                    local snapH = Vector3.new(r.Position.X - visible.X, 0, r.Position.Z - visible.Z).Magnitude
                    if snapH <= SNAP_MAX then
                        local goal = visible
                        -- Ping Compensation: el snap cae donde el objetivo estará cuando llegue al servidor
                        if S.pingComp then
                            local off = (compensatedPos(refPart) + clearanceOffset) - visible
                            if off.Magnitude > SNAP_COMP_MAX then off = off.Unit * SNAP_COMP_MAX end
                            goal = visible + off
                        end
                        snapRootTo(r, goal)
                        snapped = true
                    end
                end
            end
            settleAfterSnap(r, snapped)

            -- 2) Inercia (si esta activa): sigue empujando un momento
            if tail and myLV and myLV.Parent then
                runTail(tail, myLV)
                if pullLinearVel ~= myLV then return end -- se cancelo o empezo otro pull
            end

            -- 3) Velocity a 0: siempre termina quieto, haya llegado o no (si la bajada suave sigue en marcha, se espera a que acabe)
            while rampRunning() do RunService.Heartbeat:Wait() end
            if not alive or not r.Parent then
                stopPull(true)
                return
            end
            applyPullVel(Vector3.zero)
            setHorizontalVelocityZero(r)

            Move.pullEnded(targetModel)
            stopPull(true)
        end)
    end

    -- INSTANT STOP: cierre inmediato. Snap (si aplica) -> inercia (si esta ON) -> velocity 0 y fin del pull
    -- EN EL MISMO INSTANTE (sin los 2 frames de espera de finish()).
    local function instantEnd()
        if finishingZeroVel then return end
        finishingZeroVel = true
        Move.pullVy = nil
        if pullConn then pullConn:Disconnect() pullConn = nil end

        local r = getRoot()
        local myLV = pullLinearVel
        if not r then
            stopPull(true)
            return
        end

        local function closeOut()
            applyPullVel(Vector3.zero)
            setHorizontalVelocityZero(getRoot())
            Move.pullEnded(targetModel)
            stopPull(true)
        end

        -- 1) Snap con su regla de siempre (SNAP_MAX), en este mismo frame
        local refPart = (part and part.Parent and part) or getTargetNode(targetModel)
        local snapped = false
        if S.tpSnap and refPart then
            local visible = nodePos(refPart) + clearanceOffset
            local magOk = (r.Position - visible).Magnitude <= MAG_LIMIT
            local snapH = Vector3.new(r.Position.X - visible.X, 0, r.Position.Z - visible.Z).Magnitude
            if magOk and snapH <= SNAP_MAX then
                local goal = visible
                if S.pingComp then
                    local off = (compensatedPos(refPart) + clearanceOffset) - visible
                    if off.Magnitude > SNAP_COMP_MAX then off = off.Unit * SNAP_COMP_MAX end
                    goal = visible + off
                end
                snapRootTo(r, goal)
                snapped = true
            end
        end
        settleAfterSnap(r, snapped)

        -- 2) Inercia (si esta ON) y 3) velocity 0 + fin: el ultimo paso cierra todo a la vez
        local tail = tailMode()
        if tail and myLV and myLV.Parent then
            task.spawn(function()
                runTail(tail, myLV)
                if pullLinearVel ~= myLV then return end -- se cancelo o empezo otro pull
                closeOut()
            end)
        else
            closeOut()
        end
    end

    -- BRAKING (stepped decay del dash). Factor 0..1 que multiplica la velocidad; 1 siempre si Braking esta OFF (por defecto).
    -- ON: x0.95 por tick de 1/60 s (Sync ON: los ticks caen alineados con los del dash) y el frenazo final en escalones
    -- (DC.endBrake), que termina justo al acabar Pull Duration.
    local function brakeAt(now, el)
        if not S.brake then return 1 end
        local n
        if dcSynced then
            n = math.max(math.floor((now - mt0) * DC.TICK) - dcTick0, 0)
        else
            n = math.floor(el * DC.TICK)
        end
        return DC.DECAY ^ n * DC.endBrake(duration - el)
    end

    -- SMOOTH END de Ego Dash Hub (solo Strength V1): el pull se apaga con smoothstep en el ultimo 35% de Pull Duration y se suaviza
    -- dentro de 1 stud del punto (a menos de 0.15 studs ya no empuja). Quita el temblor del final.
    local function smoothEndScale(el, dist)
        local sc = 1
        local k = el / math.max(duration, 0.05)
        if k > 0.65 then
            local t = math.min((k - 0.65) / 0.35, 1)
            sc = 1 - t * t * (3 - 2 * t)
        end
        return math.min(sc, math.clamp((dist - 0.15) / 0.85, 0, 1))
    end

    -- Perfil de velocidad 0..1 segun la distancia horizontal que queda: Deceleration + Smooth (con Curve) + arranque suave.
    local function profile(dist, startD, sm, elapsed)
        local k = 1
        if S.deceleration then
            local distFactor = math.clamp(dist / decelRadius, 0, 1)
            local remainingTime = math.max(0, duration - elapsed)
            local timeFactor = math.clamp(remainingTime / math.max(duration, 0.05), 0, 1)
            local f = math.min(distFactor, timeFactor)
            if sm > 0 then f = f + (curveShape(f) - f) * sm end -- frenado con la curva elegida (Curve)
            k = math.max(f, 0.08)
        elseif sm > 0 then
            -- Smooth sin Deceleration: velocidad completa y frenado suave solo al final.
            -- La zona de frenado se adapta a la distancia con la que arranco el pull:
            -- min(decelRadius, 60% de la distancia inicial), asi funciona con cualquier Check Length / Stick Distance.
            local zone = math.max(math.min(decelRadius, (startD or dist) * 0.6), 0.05)
            local f = math.clamp(dist / zone, 0, 1)
            k = math.max(1 + (curveShape(f) - 1) * sm, 0.08) -- Smooth Intensity: 0% sin efecto, 100% curva completa
        end
        if sm > 0 then
            -- arranque suave: sube la velocidad en pocos milisegundos (max. 0.04 s a 100%), con la curva elegida
            k = k * math.max(curveShape(math.clamp(elapsed / (0.04 * sm), 0, 1)), 0.35)
        end
        return k
    end

    -- Fin del pegado: sin snap; conservas la altura y el control
    local function release()
        finishingZeroVel = true
        if pullConn then pullConn:Disconnect() pullConn = nil end
        local r0 = getRoot()
        if r0 and not (dashVelocity and dashVelocity.Parent) then setHorizontalVelocityZero(r0) end
        Move.pullEnded(targetModel)
        stopPull(true)
    end

    local function step(dt)
        if finishingZeroVel then return end
        local r = getRoot()
        if not r or not part or not part.Parent or (os.clock() - t0) >= timeLimit then
            if phys and phys.sticking then release() else finish() end
            return
        end

        -- donde esta el objetivo ahora (con Ping Compensation)
        local aim
        if fixedMode then
            fixedAim = fixedAim or (S.pingComp and (compensatedPos(part) + clearanceOffset) or (nodePos(part) + clearanceOffset))
            aim = fixedAim
        else
            aim = S.pingComp and (compensatedPos(part) + clearanceOffset) or (nodePos(part) + clearanceOffset)
        end

        local now = os.clock()
        local elapsed = now - t0
        local safeDt = math.max(dt or (1 / 60), 1 / 240)
        local fdt = math.max(dt or (1 / 60), 1 / 240)

        -- velocidad base de este frame (Pull Speed / Pull Strength) con el frenado en escalones si Braking esta ON
        local brk = brakeAt(now, elapsed)
        local sp0 = (distLaw and lawSpeed(lastH) or baseSpeed) * brk

        -- Pull + Pivot: en cuanto el pull te mete en el Pivot Range, PivotTo y fin del pull (sin snap ni inercia, que te sacarian del punto)
        if pivotAfter and Move.pivotHit(pivotState, r.Position, aim) then
            finishingZeroVel = true
            Move.pullVy = nil
            if pullConn then pullConn:Disconnect() pullConn = nil end
            Move.doPivot(r, aim, part, targetModel)
            Move.pullEnded(targetModel)
            stopPull(true)
            return
        end

        -- EGO PHYSICS: la velocidad (X, Y y Z) sale entera del modulo; no pasa por IK, perfiles, Flow, Magnet Blend ni Natural Pull
        if physMod then
            if not phys then
                phys = physMod.new({pos = r.Position, goal = aim, duration = duration, predict = S.predictTarget})
                timeLimit = phys.limit + 0.1
            end
            local hum = r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
            local walk = Vector3.zero
            if phys.sticking then
                -- se suelta si haces otro dash (o el juego mete un empuje), saltas o el enemigo muere
                local th = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
                if (dashVelocity and dashVelocity.Parent) or (hum and hum.Jump) or (th and th.Health <= 0) then
                    release()
                    return
                end
                if hum then walk = hum.MoveDirection * hum.WalkSpeed end
            elseif dashVelocity and dashVelocity.Parent then
                Move.killDash(r)
            end
            local gv = targetFlatVel(part) + Vector3.new(0, math.clamp(PingPred.estVel(part).Y, -50, 50), 0)
            local was = phys.sticking
            local done, v = phys:step(fdt, r.Position, aim, gv, walk)
            if done then
                if was or phys.sticking then release() return end
                r.AssemblyLinearVelocity = Vector3.zero
                lastVel = Vector3.zero
                if S.physReport then Move.notify("Ego Physics", phys:report(), {Duration = 3}) end
                if S.instantStop then instantEnd() else finish() end
                return
            end
            if phys.sticking and not was then
                timeLimit = math.huge -- desde aqui manda el modulo (Stick Time / Break Distance)
                clearPullPlatform()
                if S.physReport then Move.notify("Ego Physics", phys:report(), {Duration = 3}) end
            end
            r.AssemblyLinearVelocity = v
            lastVel = Vector3.new(v.X, 0, v.Z)
            return
        end

        -- IK: direccion hacia el punto de contacto (Predict Target = intercepcion; apagado = apunta a donde esta ahora). La direccion gira con slerp.
        -- El tiempo de contacto se calcula con la velocidad que de verdad llevas (la del frame anterior, tras Smooth / Flow / Natural Pull / Blend)
        -- y no con la teorica: asi el punto de contacto es el real (en las pruebas el error final baja de 0.47 a 0.05 studs sin Smooth / Natural).
        local ikSpeed = lastSpeed and math.max(lastSpeed, sp0 * 0.25) or sp0
        local dir, hDist = IK.solve(ik, r.Position, aim, (S.predictTarget and not fixedMode) and targetFlatVel(part) or nil, ikSpeed, safeDt, LEAD_MAX)
        if not startDist then startDist = hDist startDistRef = hDist end
        lastH = hDist
        local yDone = not useForce or math.abs(aim.Y - r.Position.Y) <= 0.5 -- Pull Force: no termina hasta llegar tambien en altura
        if hDist <= stopDist and yDone then
            if S.instantStop then instantEnd() else finish() end
            return
        end

        -- Smooth: mezcla el perfil lineal con una curva suave (Curve). 0% = perfil lineal
        local smoothI = S.smooth and math.clamp((S.smoothAmount or 0) / 100, 0, 1) or 0
        -- Strength V1: la ley de la distancia sustituye a Deceleration / Smooth (si no, se anularian entre si)
        local speed = distLaw and (lawSpeed(hDist) * brk) or (sp0 * profile(hDist, startDist, smoothI, elapsed))
        if useStrength and S.smoothEnd and not pivotAfter then speed = speed * smoothEndScale(elapsed, hDist) end
        if useForce then -- proporcional a lo que falta (tope Pull Speed), nunca mas lento que el objetivo
            local tv = targetFlatVel(part).Magnitude
            speed = math.min(baseSpeed, math.max(hDist * pfGain, tv)) * brk
        end

        -- alcance del IK: nunca mas rapido que la distancia que queda en este frame
        local finalSpeed = math.min(speed, hDist / safeDt)

        -- Instant Stop: pegado al objetivo (posicion real) y casi sin velocidad, 2 frames seguidos
        if S.instantStop and not pivotAfter then
            local real = nodePos(part) + clearanceOffset
            local realH = Vector3.new(real.X - r.Position.X, 0, real.Z - r.Position.Z).Magnitude
            if realH <= INSTANT_DIST and finalSpeed <= INSTANT_SPEED and yDone then
                instantCount += 1
                if instantCount >= 2 then
                    instantEnd()
                    return
                end
            else
                instantCount = 0
            end
        end

        local vel = dir * finalSpeed

        -- Flow (fluidez): en vez de apuntar de golpe, la direccion se mueve hacia la del IK con suavizado (curvas naturales si el objetivo
        -- se mueve; el arranque parte de la direccion que ya llevabas) y la velocidad sube en pocos milisegundos en vez de saltar.
        -- Cerca del objetivo (< 3 studs) vuelve a apuntar directo para llegar exacto. Solo limita la SUBIDA de velocidad: el frenado
        -- lo sigue mandando Deceleration / Smooth. El giro es slerp.
        local fl = useForce and 0 or math.clamp((S.flow or 0) / 100, 0, 1)
        if fl > 0 then
            if not flowDir then
                local cur = r.AssemblyLinearVelocity
                local curFlat = Vector3.new(cur.X, 0, cur.Z)
                if curFlat.Magnitude > 1 then
                    flowDir, flowSpeed = curFlat.Unit, curFlat.Magnitude
                else
                    flowDir, flowSpeed = dir, 0
                end
            end
            local turnRate = 60 - 46 * fl -- 14 a 60 por segundo
            local a = 1 - math.exp(-fdt * turnRate)
            a = 1 - (1 - a) * math.clamp(hDist / 3, 0, 1)
            flowDir = IK.turn(flowDir, dir, a)
            if finalSpeed > flowSpeed then
                local rampTime = math.max(fl * 0.08, 0.005) -- hasta 80 ms para llegar a toda velocidad
                flowSpeed = math.min(finalSpeed, flowSpeed + (maxSpeed / rampTime) * fdt)
            else
                flowSpeed = finalSpeed
            end
            vel = flowDir * math.min(flowSpeed, finalSpeed)
        end

        -- Magnet Blend (adaptado de A2): newVel = tuVelocidadActual:Lerp(vel, mezcla) en X/Z; Y intacta. Sin amortiguacion (Pull Damping eliminado).
        -- El valor de A2 era por frame (60 FPS): se escala con dt para que se sienta igual a cualquier FPS. Inertia no pasa por aqui.
        if S.magnetBlend and not useForce then
            local cur = r.AssemblyLinearVelocity
            local fr = math.clamp(fdt * 60, 0.25, 4)
            local mix = 1 - (1 - math.clamp((S.magnetSmooth or 60) / 100, 0, 1)) ^ fr
            vel = Vector3.new(cur.X + (vel.X - cur.X) * mix, cur.Y, cur.Z + (vel.Z - cur.Z) * mix)
        end

        -- Natural Pull: ultima etapa, sobre la velocidad que dejaron todas las demas. Hace que el pull se mueva como algo con masa:
        --   1) ACELERACION LIMITADA: la velocidad aplicada solo puede cambiar accel*dt por frame (accel = velocidad base / rampT).
        --   2) LLEGADA: la velocidad nunca supera sqrt(2 * accel * distancia): frena de forma continua y llega casi a 0 pegado al objetivo.
        --   rampT va de 0.03 s (0%) a min(0.30 s, 60% de Pull Duration) (100%).
        if S.natural and not speedsUp and not useForce then -- si acelera al acercarse, el limite de llegada de Natural Pull lo frenaria
            local amt = math.clamp((S.naturalAmount or 40) / 100, 0, 1)
            local rampMax = math.min(0.30, math.max(duration * 0.6, 0.06))
            local rampT = 0.03 + (rampMax - 0.03) * amt
            local accel = maxSpeed / rampT
            if not natVel then
                local cur = r.AssemblyLinearVelocity
                natVel = Vector3.new(cur.X, 0, cur.Z) -- parte de lo que ya llevabas
            end
            local want = vel.Magnitude
            local ndir = (want > 0.001) and (vel / want) or dir
            want = math.min(want, math.sqrt(2 * accel * hDist))
            want = math.max(want, math.min(8, hDist / fdt)) -- suelo de 8 studs/s para no quedarse \"arrastrandose\" cerca
            local delta = ndir * want - natVel
            local maxStep = accel * fdt
            if delta.Magnitude > maxStep then delta = delta.Unit * maxStep end
            natVel = natVel + delta
            local cap = hDist / fdt -- nunca pasarse del objetivo en este frame
            if natVel.Magnitude > cap then natVel = natVel.Unit * cap end
            vel = natVel
        end

        lastSpeed = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
        lastVel = Vector3.new(vel.X, 0, vel.Z)

        -- IK vertical (Land On Top): la velocidad Y lleva tu altura a la de la meta a la vez que avanzas (linea recta en 3D, como el Magnetic V1 original):
        -- ritmo = velocidad horizontal / distancia horizontal (llegas arriba justo cuando llegas al objetivo), con un minimo de 8/s para cerrar el hueco
        -- aunque Smooth End / el frenado casi te paren, y sin pasarte de la altura en este frame. Aritmetica pura.
        if vertTrack then
            local dy = aim.Y - r.Position.Y
            local rate = useForce and pfGain or math.max(lastSpeed / math.max(hDist, 0.05), 8)
            local reach = math.abs(dy) / safeDt
            Move.pullVy = math.clamp(dy * rate, -math.min(reach, 120), math.min(reach, 120))
        end

        applyPullVel(vel)
    end

    local okSig, stepSignal = pcall(function() return RunService.PreSimulation end)
    if not okSig or not stepSignal then stepSignal = RunService.Heartbeat end

    if not physMod then step(1 / 60) end -- Ego Physics cuenta el tiempo solo con pasos de fisica reales
    if finishingZeroVel or not pullLinearVel then return end
    pullConn = stepSignal:Connect(step)
    Move.pulse(true)
end

local lastPull = 0
local function executePullToClosest()
    if os.clock() - lastPull < 0.28 then return end
    lastPull = os.clock()
    local model = findClosest()
    if not model then return end
    local part = getTargetNode(model)
    if part then startPull(part) end
end

local function pullAction()
    if not S.enabled then return end
    executePullToClosest()
end

local function manualPullAction()
    executePullToClosest()
end

local function doTPAndStick()
    if not alive or not S.enabled or isChecking then return end
    if os.clock() - lastPull < 0.28 then return end

    local root = getRoot()
    if not root then return end

    local lockedTarget = findClosest()
    if not lockedTarget then return end
    local lockedBody = lockedTarget:FindFirstChild("HumanoidRootPart")
    if lockedBody then PingPred.watch(lockedBody) end -- historial de posiciones durante la ventana (velocidad estimada)

    local initialPos = getTargetPosition(lockedTarget)
    if not initialPos or (root.Position - initialPos).Magnitude > S.range then return end

    isChecking = true
    Detect.reset() -- ventana nueva: el primer frame lanza el rayo (Raycast) sin esperar al intervalo
    local dashStartTime = os.clock()

    if checkConn then checkConn:Disconnect() checkConn = nil end
    checkConn = RunService.Heartbeat:Connect(function(dt)
        local r = getRoot()
        local elapsed = os.clock() - dashStartTime

        if not alive or not S.enabled or not r or elapsed > S.windowEnd or not lockedTarget or not lockedTarget.Parent then
            stopCheck()
            return
        end

        if elapsed >= S.windowStart and elapsed <= S.windowEnd then
            local currentPos = getTargetPosition(lockedTarget)
            if not currentPos then return end

            if (r.Position - currentPos).Magnitude <= S.stickDistance then
                -- Pivot Only siempre usa Facing; los pulls usan el Detection Mode elegido
                local found
                if S.egoPivot == "Pivot Only" then found = isFacingTarget(lockedTarget) else found = detectPull(lockedTarget) end
                if found then
                    stopCheck()
                    lastPull = os.clock()

                    if S.dashCancel then dashCancel() end
                    local part = getTargetNode(lockedTarget)
                    if part then startPull(part) end
                end
            end
        end
    end)
end

local function bindCharacter(char)
    character = char
    Move.reset()
    stopCheck()
    stopPull(false)
    dashVelocity = nil
    Move.dash.reset()
    if rootChildConn then rootChildConn:Disconnect() rootChildConn = nil end
    if animConn then animConn:Disconnect() animConn = nil end
    if humDiedConn then humDiedConn:Disconnect() humDiedConn = nil end

    rootPart = char:WaitForChild("HumanoidRootPart", 10)
    if rootPart then
        rootChildConn = rootPart.ChildAdded:Connect(function(v)
            if v.Name ~= "EgoPullLinearVelocity" and (v:IsA("BodyVelocity") or v:IsA("LinearVelocity")) then
                dashVelocity = v
                Move.dash.moveT0 = os.clock() -- reloj del dash: acaba de empezar a moverse
                Move.dash.readProps(v)
            end
        end)
    end

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
    if hum then
        humDiedConn = hum.Died:Connect(function()
            stopCheck()
            stopPull(false)
        end)
        local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 10)
        if animator then
            animConn = animator.AnimationPlayed:Connect(function(animTrack)
                if not alive then return end
                local id = animTrack.Animation and animTrack.Animation.AnimationId or ""
                if not S.enabled then return end
                for targetId, enabledAnim in pairs(S.targetAnimations) do
                    if enabledAnim and string.find(id, targetId) then
                        Move.dash.animT0 = os.clock() -- reloj del dash: animacion del dash
                        task.wait(0.01)
                        doTPAndStick()
                        break
                    end
                end
            end)
        end
    end
end

-- =====================================================================
-- FPS BOOST
-- =====================================================================
local fpsToken, fpsLog, fpsSaved = 0, {}, {}
local function setFpsBoost(on)
    fpsToken += 1
    local mine = fpsToken
    if on then
        fpsSaved.shadows = Lighting.GlobalShadows
        Lighting.GlobalShadows = false
        if Terrain then
            fpsSaved.waveSize, fpsSaved.reflect = Terrain.WaterWaveSize, Terrain.WaterReflectance
            Terrain.WaterWaveSize, Terrain.WaterReflectance = 0, 0
        end
        pcall(function()
            fpsSaved.quality = settings().Rendering.QualityLevel
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        task.spawn(function()
            local n = 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                if mine ~= fpsToken then return end
                if d:IsA("BasePart") and d ~= Terrain then
                    if d.Material ~= Enum.Material.SmoothPlastic then
                        fpsLog[#fpsLog + 1] = {d, "Material", d.Material}
                        d.Material = Enum.Material.SmoothPlastic
                    end
                elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
                    if d.Enabled then
                        fpsLog[#fpsLog + 1] = {d, "Enabled", true}
                        d.Enabled = false
                    end
                end
                n += 1
                if n % 400 == 0 then task.wait() end
            end
        end)
    else
        if fpsSaved.shadows ~= nil then Lighting.GlobalShadows = fpsSaved.shadows end
        if Terrain and fpsSaved.waveSize then
            Terrain.WaterWaveSize, Terrain.WaterReflectance = fpsSaved.waveSize, fpsSaved.reflect
        end
        if fpsSaved.quality then pcall(function() settings().Rendering.QualityLevel = fpsSaved.quality end) end
        task.spawn(function()
            local log = fpsLog
            fpsLog = {}
            for i = 1, #log do
                if mine ~= fpsToken then return end
                local e = log[i]
                if e[1].Parent then pcall(function() e[1][e[2]] = e[3] end) end
                if i % 400 == 0 then task.wait() end
            end
        end)
    end
end

-- =====================================================================
-- FONTS (Javier Font): el motor vive en Fonts.lua (modulo bajo demanda, ver FontsMod mas abajo)
-- Aqui solo queda la tabla que comparten el script y el modulo, para que la pestana funcione aunque el modulo aun no este cargado.
-- =====================================================================
local Fonts = {
    rowRefreshers = {}, list = {}, byId = {}, active = false, current = nil,
    status = S.fontsEnabled and "Loading fonts..." or "Off. Turn on Enable Fonts to load them.",
}
Fonts.applyCurrent = function() end -- el modulo las reemplaza al cargarse
Fonts.stop = function() end
Fonts.rescan = function() end
Fonts.restart = function() return "Turn on Enable Fonts first" end

-- =====================================================================
-- UI (NeverloseUI): ventana, boton PULL flotante, estado, paginas
-- =====================================================================
local win = UI:CreateWindow({
    Name = "PrismaticHub", Title = "PRISMATIC HUB",
    Icon = 88681167082950, -- logo de Claude: solo en la isla / control rapido (la cabecera ya no lleva icono ni version)
    Symbols = Symbols,     -- iconos de la barra lateral y de la barra de titulo
    Config = S,
    OnConfigChanged = saveSettings, -- EgoUI guarda solo despues de cada fila con Table + Key
    Sound = playSound,              -- y hace el sonido: ON / OFF en toggles, CLICK en elecciones y teclas
    IslandText = "Prismatic Hub", Footer = "",
})
local H = win.Helpers

local function notify(title, msg, opts)
    if alive then win:Notify(title, msg, opts) end
end
Move.notify = notify -- startPull se define antes que notify

-- ---------------------------------------------------------------------
-- MANUAL FLOATING PULL CIRCLE (funciona aunque S.enabled este apagado)
-- ---------------------------------------------------------------------
-- Fase 3: el aspecto, el arrastre, el bloqueo de posicion y el limite de pantalla del boton PULL viven en EgoUI (win:AddFloatButton).
-- Aqui solo se dice que hacer al pulsarlo.
local pullBtn = win:AddFloatButton({
    Name = "PrismaticHubPull", Text = "PULL", Table = S,
    KeyX = "manualPullPosX", KeyY = "manualPullPosY", KeySize = "manualPullSize",
    KeyVisible = "manualPullVisible", KeyLocked = "manualPullLocked",
    KeyAlpha = "buttonTransparency", KeyRound = "roundness",
    OnTap = function() manualPullAction() end,
})

local function applyManualPullStyle()
    pullBtn.Apply()
    Move.applyLockStyle() -- Button Transparency / Roundness tambien valen para el boton Lock
end

-- ---------------------------------------------------------------------
-- FROG JUMP + LOCK-ON (de Ego Dash Hub, adaptados). Todo vive dentro de este do...end.
-- ---------------------------------------------------------------------
do
    local RENDER_NAME = "PrismaticHubLock"
    local frog, lock = nil, nil
    local savedAutoRotate = nil

    local function getHum() return character and character:FindFirstChildOfClass("Humanoid") end
    local function nameOfModel(model)
        local plr = Players:GetPlayerFromCharacter(model)
        return plr and plr.DisplayName or model.Name
    end

    -- el humanoide no debe pelear contra el giro del lock: AutoRotate apagado mientras el lock esta activo
    local function setRotateHold(on)
        local hum = getHum()
        if not hum then return end
        if on then
            if savedAutoRotate == nil then savedAutoRotate = hum.AutoRotate end
            hum.AutoRotate = false
        elseif savedAutoRotate ~= nil then
            hum.AutoRotate = savedAutoRotate
            savedAutoRotate = nil
        end
    end

    -- ------------------------------ boton Lock (igual que el circulo de Pull manual)
    local lockBtn = H.create("TextButton", {
        Name = "PrismaticHubLockButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(S.lockButtonPosX, S.lockButtonPosY),
        Size = UDim2.fromOffset(S.lockButtonSize, S.lockButtonSize),
        Text = "LOCK", Font = Enum.Font.GothamBold, TextSize = 13,
        AutoButtonColor = false, BorderSizePixel = 0, Visible = S.lockButtonVisible, Active = true, ZIndex = 45,
    }, win.Gui)
    local lockCorner = H.round(lockBtn, 999)
    local lockStroke = H.create("UIStroke", {Thickness = 2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, lockBtn)
    H.bind(lockBtn, "BackgroundColor3", function() return lock and H.T("accent") or H.T("off") end)
    H.bind(lockBtn, "TextColor3", function() return lock and H.T("onacc") or H.T("fg") end)
    local function lockStrokeColor() return S.lockButtonLocked and H.T("fg") or H.T("sub") end
    H.bind(lockStroke, "Color", lockStrokeColor)

    function Move.applyLockStyle()
        lockBtn.Visible = S.lockButtonVisible
        lockBtn.Size = UDim2.fromOffset(S.lockButtonSize, S.lockButtonSize)
        lockBtn.TextSize = math.clamp(math.floor(S.lockButtonSize * 0.21), 10, 22)
        lockBtn.BackgroundTransparency = math.clamp(S.buttonTransparency, 0, 0.92)
        local maxR = math.floor(S.lockButtonSize * 0.5)
        lockCorner.CornerRadius = UDim.new(0, math.clamp(math.floor(S.roundness or maxR), 0, maxR))
        lockBtn.Position = UDim2.fromScale(math.clamp(S.lockButtonPosX, 0.05, 0.95), math.clamp(S.lockButtonPosY, 0.08, 0.92))
        lockStroke.Color = lockStrokeColor()
    end

    function Move.lockChanged()
        local on = lock ~= nil
        lockBtn.Text = on and "LOCKED" or "LOCK"
        H.play(lockBtn, H.TI.fast, {
            BackgroundColor3 = on and H.T("accent") or H.T("off"),
            TextColor3 = on and H.T("onacc") or H.T("fg"),
        })
    end
    Move.applyLockStyle()

    -- ------------------------------ lock-on (gira SOLO el personaje, en yaw)
    function Move.endLock()
        if not lock then return end
        lock = nil
        setRotateHold(false)
        Move.lockChanged()
    end

    local function beginLock(model, delay)
        lock = {model = model, active = false, activateAt = os.clock() + (delay or 0)}
        Move.lockChanged()
    end

    local function stepLock(dt)
        local l = lock
        local root = getRoot()
        local tRoot = l.model and l.model:FindFirstChild("HumanoidRootPart")
        local tHum = l.model and l.model:FindFirstChildOfClass("Humanoid")
        if not root or not tRoot or not tRoot.Parent or (tHum and tHum.Health <= 0) then
            Move.endLock()
            return
        end
        if (tRoot.Position - root.Position).Magnitude > S.lockRange then
            Move.endLock()
            return
        end

        local now = os.clock()
        if now < l.activateAt then return end
        if not l.active then
            l.active = true
            setRotateHold(true)
            notify("Lock-On", "Locked on " .. nameOfModel(l.model), {Duration = 1.2})
        end

        local hum = getHum()
        if S.lockCancelOnMove and hum and hum.MoveDirection.Magnitude > 0.1 and now - l.activateAt > 0.15 then
            Move.endLock()
            return
        end

        local alpha = (S.lockSpeed >= 60) and 1 or (1 - math.exp(-dt * S.lockSpeed))
        local pos = root.Position
        local flat = Vector3.new(tRoot.Position.X - pos.X, 0, tRoot.Position.Z - pos.Z)
        if flat.Magnitude > 0.05 then
            local base = CFrame.new(pos) * (root.CFrame - pos)
            root.CFrame = base:Lerp(CFrame.lookAt(pos, pos + flat.Unit), alpha)
        end
    end
    -- antes de la camara (como Ego Dash Hub): la camara nunca se toca
    RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Camera.Value - 1, function(dt)
        if alive and lock then stepLock(math.min(dt, 1 / 20)) end
    end)

    function Move.toggleLock()
        if not alive then return end
        if lock then
            Move.endLock()
            notify("Lock-On", "Lock released", {Duration = 1.2})
            return
        end
        if pullLinearVel then return end -- no mientras hay un pull en marcha
        local model = findClosest(S.lockRange)
        if not model then
            notify("Lock-On", "No target in range", {Kind = "warn", Duration = 1.5})
            return
        end
        beginLock(model, 0) -- manual: se mantiene hasta soltarlo / perder el objetivo
    end

    -- ------------------------------ frog jump
    function Move.frogStart(pullTime)
        if not S.frogJump then frog = nil return end
        frog = {untilT = os.clock() + (pullTime or 0) + S.frogWindow, left = S.frogJumps, nextAt = 0}
    end

    function Move.pullEnded(model)
        -- la ventana del frog jump cuenta desde que termina el pull de verdad (Inertia alarga el pull)
        if frog then frog.untilT = math.max(frog.untilT, os.clock() + S.frogWindow) end
        if S.lockOn and model and model.Parent then beginLock(model, S.lockDelay) end
    end

    track(UserInputService.JumpRequest:Connect(function()
        if not frog or not S.frogJump or not alive then return end
        local now = os.clock()
        if now > frog.untilT then frog = nil return end
        if frog.left <= 0 or now < frog.nextAt then return end
        local root, hum = getRoot(), getHum()
        if not root or not hum then return end
        if hum.FloorMaterial ~= Enum.Material.Air then return end -- en el suelo / plataforma: el salto normal ya funciona

        frog.left -= 1
        frog.nextAt = now + 0.15
        local jumpVelocity = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * Workspace.Gravity * hum.JumpHeight)
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, jumpVelocity * S.frogPower, v.Z)
    end))

    -- ------------------------------ boton: click = toggle, arrastrar = mover
    local drag, moved, dStart, dScale = false, false, nil, nil
    lockBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            moved = false
            dStart = input.Position
            dScale = Vector2.new(S.lockButtonPosX, S.lockButtonPosY)
            drag = not S.lockButtonLocked
        end
    end)
    lockBtn.MouseButton1Click:Connect(function()
        if not moved then
            Move.toggleLock()
            playSound("CLICK")
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        local t = input.UserInputType
        if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
        if drag and dStart and dScale then
            local d = input.Position - dStart
            if d.Magnitude > 6 then moved = true end
            local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            S.lockButtonPosX = math.clamp(dScale.X + d.X / math.max(vp.X, 1), 0.05, 0.95)
            S.lockButtonPosY = math.clamp(dScale.Y + d.Y / math.max(vp.Y, 1), 0.08, 0.92)
            lockBtn.Position = UDim2.fromScale(S.lockButtonPosX, S.lockButtonPosY)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            if drag and moved then saveSettings() end
            drag, dStart, dScale = false, nil, nil
        end
    end))

    -- ------------------------------ respawn / unload
    function Move.reset()
        frog, lock, savedAutoRotate = nil, nil, nil
        Move.lockChanged()
    end
    function Move.unload()
        lock, frog = nil, nil
        pcall(function() RunService:UnbindFromRenderStep(RENDER_NAME) end)
        setRotateHold(false)
    end
end

-- ---------------------------------------------------------------------
-- BOTON ABRIR UI (imagen) + BOTON DASH CANCEL FLOTANTE (pestana Fun)
-- Los dos se arrastran (salvo que su posicion este fijada); tocar = accion.
-- ---------------------------------------------------------------------
do
    local OPEN_IMAGE = "rbxassetid://134196336534219" -- 512x512

    -- los botones nunca salen de la pantalla: la posicion (fraccion, centro del boton) se limita con la mitad del tamano real en px
    local function clampToScreen(x, y, size)
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local m = size / 2 + 4
        local lx, hx = m / math.max(vp.X, 1), 1 - m / math.max(vp.X, 1)
        local ly, hy = m / math.max(vp.Y, 1), 1 - m / math.max(vp.Y, 1)
        return (lx <= hx) and math.clamp(x, lx, hx) or 0.5, (ly <= hy) and math.clamp(y, ly, hy) or 0.5
    end

    -- arrastrar (si no esta fijado) / tocar = onTap. Las posiciones se guardan como fraccion de la pantalla en S[keyX] / S[keyY]
    local function makeDraggable(btn, keyX, keyY, lockKey, sizeKey, onTap)
        local drag, moved, dStart, dScale = false, false, nil, nil
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                moved = false
                dStart = input.Position
                dScale = Vector2.new(S[keyX], S[keyY])
                drag = not S[lockKey]
            end
        end)
        btn.MouseButton1Click:Connect(function()
            if not moved then onTap() end
        end)
        track(UserInputService.InputChanged:Connect(function(input)
            local t = input.UserInputType
            if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
            if drag and dStart and dScale then
                local d = input.Position - dStart
                if d.Magnitude > 6 then moved = true end
                local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                S[keyX], S[keyY] = clampToScreen(dScale.X + d.X / math.max(vp.X, 1), dScale.Y + d.Y / math.max(vp.Y, 1), S[sizeKey])
                btn.Position = UDim2.fromScale(S[keyX], S[keyY])
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            local t = input.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                if drag and moved then saveSettings() end
                drag, dStart, dScale = false, nil, nil
            end
        end))
    end

    -- ------------------------------ boton de imagen: abre / cierra la UI
    local openBtn = H.create("ImageButton", {
        Name = "PrismaticHubOpen",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(S.openBtnPosX, S.openBtnPosY),
        Size = UDim2.fromOffset(S.openBtnSize, S.openBtnSize),
        BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false,
        Image = OPEN_IMAGE, ScaleType = Enum.ScaleType.Fit, Active = true, ZIndex = 46,
    }, win.Gui)
    H.pressable(openBtn)
    makeDraggable(openBtn, "openBtnPosX", "openBtnPosY", "openBtnLocked", "openBtnSize", function()
        win:Toggle() -- Show cierra el control rapido si estaba abierto
        playSound("CLICK")
    end)

    -- ------------------------------ boton Dash Cancel
    local dcBtn = H.create("TextButton", {
        Name = "PrismaticHubDashCancel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(S.dcButtonPosX, S.dcButtonPosY),
        Size = UDim2.fromOffset(S.dcButtonSize, S.dcButtonSize),
        Text = "DASH\nCANCEL", Font = Enum.Font.GothamBold, TextSize = 11, TextWrapped = true,
        AutoButtonColor = false, BorderSizePixel = 0, Visible = S.dcButtonVisible, Active = true, ZIndex = 45,
    }, win.Gui)
    local dcCorner = H.round(dcBtn, 999)
    local dcStroke = H.create("UIStroke", {Thickness = 2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, dcBtn)
    H.bind(dcBtn, "BackgroundColor3", "off")
    H.bind(dcBtn, "TextColor3", "fg")
    local function dcStrokeColor() return S.dcButtonLocked and H.T("fg") or H.T("sub") end
    H.bind(dcStroke, "Color", dcStrokeColor)

    -- tamano / redondez / transparencia / posicion. La transparencia es SOLO del fondo: el borde (UIStroke) no cambia.
    function Move.applyFunStyle()
        openBtn.Size = UDim2.fromOffset(S.openBtnSize, S.openBtnSize)
        S.openBtnPosX, S.openBtnPosY = clampToScreen(S.openBtnPosX, S.openBtnPosY, S.openBtnSize)
        openBtn.Position = UDim2.fromScale(S.openBtnPosX, S.openBtnPosY)

        dcBtn.Visible = S.dcButtonVisible
        dcBtn.Size = UDim2.fromOffset(S.dcButtonSize, S.dcButtonSize)
        dcBtn.TextSize = math.clamp(math.floor(S.dcButtonSize * 0.18), 8, 20)
        dcBtn.BackgroundTransparency = math.clamp(S.dcButtonTransparency, 0, 0.92)
        local maxR = math.floor(S.dcButtonSize * 0.5)
        dcCorner.CornerRadius = UDim.new(0, math.clamp(math.floor(S.dcButtonRoundness), 0, maxR))
        S.dcButtonPosX, S.dcButtonPosY = clampToScreen(S.dcButtonPosX, S.dcButtonPosY, S.dcButtonSize)
        dcBtn.Position = UDim2.fromScale(S.dcButtonPosX, S.dcButtonPosY)
        dcStroke.Color = dcStrokeColor()
    end
    Move.applyFunStyle()

    -- si la pantalla cambia (girar el movil, redimensionar) los botones vuelven dentro
    if Workspace.CurrentCamera then
        track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() Move.applyFunStyle() end))
    end

    -- si la imagen no carga (id invalido / sin permiso), el boton NO queda invisible: sale un circulo con la letra P
    task.spawn(function()
        local t0 = os.clock()
        while alive and openBtn.Parent and not openBtn.IsLoaded and os.clock() - t0 < 5 do task.wait(0.25) end
        if alive and openBtn.Parent and not openBtn.IsLoaded then
            openBtn.BackgroundTransparency = 0
            H.bind(openBtn, "BackgroundColor3", "accent")
            H.round(openBtn, 999)
            local l = H.create("TextLabel", {
                BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "P", Font = Enum.Font.GothamBlack, TextSize = 24,
            }, openBtn)
            H.bind(l, "TextColor3", "onacc")
        end
    end)

    -- imagen del boton de abrir segun el tema: Icons/<Tema>.png del repo (Mint, Obsidian, Aurora, Amethyst, Rose, Frost, Void).
    -- Solo se baja la del tema activo y se guarda en la carpeta PrismaticHub_Icons (getcustomasset necesita un archivo).
    -- Si algo falla (sin red, sin soporte de archivos, imagen que falta) se queda la imagen por defecto y todo sigue funcionando.
    do
        local ga = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
        local ICON_DIR = "PrismaticHub_Icons"
        local assets = {}
        local function fetchIcon(theme)
            if assets[theme] then return assets[theme] end
            if not (ga and type(writefile) == "function" and type(makefolder) == "function" and type(isfolder) == "function") then return nil end
            local body
            for _, base in ipairs(REPO_BASES) do
                local ok, res = pcall(function() return game:HttpGet(base .. "Icons/" .. theme .. ".png") end)
                if ok and type(res) == "string" and #res > 1000 and res:sub(2, 4) == "PNG" then body = res break end
            end
            if not body then return nil end
            local ok, url = pcall(function()
                if not isfolder(ICON_DIR) then makefolder(ICON_DIR) end
                local path = ICON_DIR .. "/" .. theme .. ".png"
                writefile(path, body)
                return ga(path)
            end)
            if ok and type(url) == "string" and url ~= "" then
                assets[theme] = url
                return url
            end
            return nil
        end
        local function applyThemeIcon()
            local theme = S.Theme
            task.spawn(function()
                local url = fetchIcon(theme == "Neverlose" and "Obsidian" or theme) -- Neverlose usa el icono azul
                -- si mientras bajaba cambiaste otra vez de tema, no pisa la imagen del tema nuevo
                if url and alive and openBtn.Parent and S.Theme == theme then openBtn.Image = url end
            end)
        end
        applyThemeIcon()
        win:OnTheme(applyThemeIcon)
    end

    makeDraggable(dcBtn, "dcButtonPosX", "dcButtonPosY", "dcButtonLocked", "dcButtonSize", function()
        pcall(Move.dashCancelMode, S.dcMode)
        playSound("CLICK")
        H.play(dcBtn, H.TI.fast, {BackgroundColor3 = H.T("accent"), TextColor3 = H.T("onacc")})
        task.delay(0.18, function()
            if dcBtn.Parent then H.play(dcBtn, H.TI.med, {BackgroundColor3 = H.T("off"), TextColor3 = H.T("fg")}) end
        end)
    end)
end

-- ---------------------------------------------------------------------
-- MODULOS EN GITHUB (Auto Block y Auto Dash): se descargan bajo demanda, solo cuando activas algo que los usa
-- (https://gitlab.com/aristooey/open-source). Cada modulo vive en la RAIZ del repo (AutoBlock.lua, AutoDash.lua). Cada vez que
-- se carga se descarga de GitHub y NO se guarda copia en disco. Un solo cargador sirve para los dos.
-- ---------------------------------------------------------------------
local Remote = {}
do
    local function download(url, minSize)
        local ok, body = pcall(function()
            if httpRequest then
                local res = httpRequest({Url = url .. "?t=" .. tostring(os.time()), Method = "GET", Headers = {["Cache-Control"] = "no-cache"}})
                if res and res.StatusCode == 200 and type(res.Body) == "string" then return res.Body end
            else
                return game:HttpGet(url)
            end
        end)
        if ok and type(body) == "string" and #body > minSize then return body end
    end

    -- cfg = {label, files = {rutas en el repo, la primera es la buena}, api, minSize, wanted = fn -> bool}
    -- devuelve {sync(isRetry), stop()}
    function Remote.make(cfg)
        local obj = {}
        local engine, loading, retries = nil, false, 0

        local function fetchSource()
            local body
            for _, base in ipairs(REPO_BASES) do
                for _, f in ipairs(cfg.files) do
                    body = download(base .. f, cfg.minSize)
                    if body then break end
                end
                if body then break end
            end
            return body -- nada se guarda en disco (ver loadLib): solo queda la configuracion
        end

        local function loadModule()
            local body = fetchSource()
            if not body then return nil end
            local compile = loadstring or load
            local fn = compile and compile(body)
            if not fn then return nil end
            local ok, mod = pcall(fn)
            if not ok or type(mod) ~= "table" or mod.API ~= cfg.api or type(mod.build) ~= "function" then return nil end
            local env = {
                S = S, Players = Players, RunService = RunService, UserInputService = UserInputService, notify = notify,
                getRoot = getRoot, isAlive = function() return alive end,
                saveSettings = saveSettings, httpRequest = httpRequest,
            }
            for k, v in pairs(cfg.extra or {}) do env[k] = v end -- datos propios de cada modulo (p. ej. la tabla Fonts)
            local okb, built = pcall(mod.build, env)
            return okb and built or nil
        end

        function obj.sync(isRetry)
            if engine then
                pcall(engine.sync)
                return
            end
            if loading or not cfg.wanted() then return end
            if isRetry ~= true then retries = 0 end
            loading = true
            task.spawn(function()
                -- pcall: si loadModule lanzaba un error, "loading" se quedaba en true para siempre y el modulo nunca mas arrancaba
                local okL, built = pcall(loadModule)
                engine = okL and built or nil
                loading = false
                if not alive then
                    if engine then pcall(engine.stop) end
                    return
                end
                if engine then
                    pcall(engine.sync)
                else
                    notify(cfg.label, "Could not load the " .. cfg.label .. " module", {Kind = "warn", Duration = 3})
                    -- reintenta solo (red lenta, GitHub caido...) hasta 3 veces mientras siga encendido
                    if retries < 3 then
                        retries += 1
                        task.delay(5, function()
                            if alive and not engine and cfg.wanted() then obj.sync(true) end
                        end)
                    end
                end
            end)
        end

        function obj.stop()
            if engine then pcall(engine.stop) end
        end

        -- el motor ya descargado (nil mientras se descarga o si fallo)
        function obj.get() return engine end

        return obj
    end
end

local AutoBlock = Remote.make({
    label = "Auto Block", api = 1, minSize = 2000,
    -- OJO: el archivo esta en la RAIZ del repo. La ruta antigua modules/AutoBlock.lua da 404 (queda solo como respaldo)
    files = {"AutoBlock.lua", "modules/AutoBlock.lua"},
    wanted = function() return S.autoBlock or S.abRotate end,
})
local AutoDash = Remote.make({
    label = "Auto Dash", api = 1, minSize = 500,
    files = {"AutoDash.lua"},
    wanted = function() return S.autoDash or S.autoJump end,
})
-- AbsoluteSync.lua: se descarga al arrancar si Absolute Sync esta encendido (por defecto si) y muestra "Absolute Sync Loaded"
local AbsoluteSync = Remote.make({
    label = "Absolute Sync", api = 1, minSize = 2000,
    files = {"AbsoluteSync.lua"},
    wanted = function() return S.absSync end,
})
-- Hitbox.lua: colliders invisibles en los demas jugadores (Hitbox) y Hitbox Expander. Se descarga al arrancar si alguno de los dos esta encendido
local HitboxMod = Remote.make({
    label = "Hitbox", api = 1, minSize = 1500,
    files = {"Hitbox.lua"},
    wanted = function() return S.hitbox or S.hbxOn end,
})
-- EgoPhysics.lua: fisica propia del modo "Ego Physics". Va en Move para que startPull (definido antes) lo vea
Move.physMod = Remote.make({
    label = "Ego Physics", api = 1, minSize = 1500,
    files = {"EgoPhysics.lua"},
    wanted = function() return S.mode == "Ego Physics" end,
})
-- Cosmetics.lua: Headless / Korblox. Se descarga al arrancar si ya estaban encendidos o en cuanto enciendes uno
local Cosmetics = Remote.make({
    label = "Cosmetics", api = 1, minSize = 500,
    files = {"Cosmetics.lua"},
    wanted = function() return S.headless or S.korblox end,
})
-- Fonts.lua: motor de fuentes. Se descarga al arrancar si Enable Fonts esta encendido o en cuanto lo enciendes.
-- Si no se puede descargar sale un aviso y todo lo demas sigue funcionando.
local FontsMod = Remote.make({
    label = "Fonts", api = 1, minSize = 3000,
    files = {"Fonts.lua"},
    wanted = function() return S.fontsEnabled end,
    extra = {Fonts = Fonts},
})
-- Clones.lua: Visual Clones. Se descarga al arrancar si estaba encendido o en cuanto lo enciendes (Automation > Visual Clones).
-- Usa el motor de ping (PingPred) de este script, por eso se le pasa en "extra".
local ClonesMod = Remote.make({
    label = "Visual Clones", api = 1, minSize = 3000,
    files = {"Clones.lua"},
    wanted = function() return S.cloneVisual end,
    extra = {PingPred = PingPred},
})

-- ---------------------------------------------------------------------
-- ESTADO: isla, pill de estado, repintado
-- ---------------------------------------------------------------------
local function updateStatus()
    local on = S.enabled
    win:SetIsland(nil, on) -- la isla siempre dice Prismatic Hub; el estado va en el pill de la cabecera
    win:SetStatus(S.enabled and "ACTIVE" or "STANDBY", on)
end

local function refreshAll()
    win:Refresh()
    for _, fn in ipairs(Fonts.rowRefreshers) do fn() end
    applyManualPullStyle()
    Move.applyFunStyle()
    Move.physMod.sync() -- un preset puede haber cambiado el modo
    updateStatus()
end

-- ms / fps en el footer (solo mientras la ventana esta visible)
local fpsConn, frames = nil, 0
local function stopDiag()
    if fpsConn then fpsConn:Disconnect() fpsConn = nil end
end
task.spawn(function()
    while alive do
        task.wait(1)
        if not alive then break end
        if win:IsVisible() then
            if not fpsConn then
                frames = 0
                fpsConn = RunService.RenderStepped:Connect(function() frames += 1 end)
            else
                local ok, ping = pcall(function() return math.round(player:GetNetworkPing() * 1000) end)
                win:SetFooter(string.format("%s ms · %d fps", ok and tostring(ping) or "--", frames))
                frames = 0
            end
        else
            stopDiag()
        end
    end
end)

-- ---------------------------------------------------------------------
-- UNLOAD
-- ---------------------------------------------------------------------
local function unload()
    if not alive then return end
    alive = false
    stopCheck()
    stopPull(false)
    stopDiag()
    if S.fpsBoost then setFpsBoost(false) end
    Cosmetics.stop()
    FontsMod.stop()
    Dbg.setEnabled(false)
    Ghost.stop()
    PingPred.stop()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if rootChildConn then rootChildConn:Disconnect() end
    if animConn then animConn:Disconnect() end
    if humDiedConn then humDiedConn:Disconnect() end
    env.__PrismaticHubUnload = nil
    pcall(AutoBlock.stop)
    pcall(AutoDash.stop)
    pcall(AbsoluteSync.stop)
    pcall(HitboxMod.stop)
    pcall(Move.physMod.stop)
    pcall(ClonesMod.stop)
    pcall(Move.editor.stop)
    pcall(Move.unload)
    pcall(function() win:Destroy() end)
end
env.__PrismaticHubUnload = unload

-- ---------------------------------------------------------------------
-- Constructores declarativos de filas (valor en S, sonido y guardado incluidos)
-- ---------------------------------------------------------------------
-- PivotEditor.lua: editor 3D del punto del Ego Pivot. Se descarga la primera vez que lo abres
Move.editorState = {want = false}
Move.editor = Remote.make({
    label = "Pivot Editor", api = 1, minSize = 3000,
    files = {"PivotEditor.lua"},
    wanted = function() return Move.editorState.want end,
    extra = {
        state = Move.editorState,
        -- la misma meta que usa el pull: nodo del objetivo + goalLift
        goalFor = function(model)
            local node = getTargetNode(model)
            return nodePos(node) + Vector3.new(0, goalLift(model, node), 0)
        end,
        refresh = function() refreshAll() end,
        onOpen = function() win:Hide() end,
        onClose = function() if alive then win:Show() end end,
    },
})

-- =====================================================================
-- IDIOMAS (English / Spanish): viven en el modulo Lang.lua del repo
-- =====================================================================
local I18N
do
    local lang = loadLib("Lang.lua", "PrismaticHub_Lang.lua", function(m) return m.API == 1 and type(m.new) == "function" end)
    I18N = lang and lang.new(win.Gui, function() return S.language end, track, win.IslandGui) or {apply = function() end, start = function() end}
    win.Translate = I18N.translate
    if not lang then warn("[Prismatic Hub] Lang.lua no se pudo cargar: la interfaz queda en ingles") end
end

local function pct(v) return string.format("%d%%", math.floor(v + 0.5)) end
local function studs(v) return string.format("%.1f studs", v) end
local function secs(v) return string.format("%.2f s", v) end
local function px(v) return string.format("%d px", math.floor(v)) end
local function sps(v) return string.format("%d studs/s", math.floor(v + 0.5)) end
local function desc(row, text) row.Desc = text return row end

local CURVE_INFO = {
    ["Linear"] = "<b>Linear</b>: no smoothing, speed changes at a constant rate.",
    ["In"] = "<b>In</b>: slow start and early braking. Very gentle arrival, but a bit later.",
    ["Out"] = "<b>Out</b>: sharp start and late braking. You arrive fast and brake almost at the end.",
    ["In-Out"] = "<b>In-Out</b>: smooth leaving and arriving (the classic one, smoothstep).",
    ["Expo"] = "<b>Expo</b>: explosive start and a hard stop at the end. The most aggressive.",
}

-- Fase 2: EgoUI guarda los ajustes, hace el sonido y formatea los valores; aqui cada opcion es una linea.
-- GUARDADO: EgoUI solo guarda solo las filas cuya Table NO es la del Config, y aqui el Config es S (la misma tabla), asi que ninguna fila
-- guardaba al cambiar (Pull Speed, toggles, etc. solo se guardaban si algo mas llamaba a saveSettings despues). Cada fila ahora guarda ella misma
-- (saveSettings espera 0.5 s sin cambios, asi que arrastrar un slider no escribe en cada paso).
local function saved(after) return function(v) saveSettings() if after then after(v) end end end
local function tog(title, key, after) return {Type = "Toggle", Title = title, Table = S, Key = key, Callback = saved(after)} end
local function sld(title, key, min, max, step, fmt, after)
    return {Type = "Slider", Title = title, Table = S, Key = key, Min = min, Max = max, Step = step, Format = fmt, Callback = saved(after)}
end
local function pick(title, key, options, after) return {Type = "Choice", Title = title, Table = S, Key = key, Options = options, Callback = saved(after)} end
-- Multi-select: varias opciones a la vez; el valor es un set {Opcion = true} (siempre queda al menos una)
local function pickMulti(title, key, options, after) return {Type = "Choice", Multi = true, Title = title, Table = S, Key = key, Options = options, Callback = saved(after)} end
local function keybind(title, field, prefix) return {Type = "Keybind", Title = title, Prefix = prefix, Table = S, Key = field, Callback = saved()} end

-- ---------------------------------------------------------------------
-- MAIN
-- ---------------------------------------------------------------------
saveNotify = notify -- ahora saveSettings puede avisar si el executor no deja guardar
local tabMain = win:AddTab("Combat", {Section = "Gameplay", Icon = "bolt"})
tabMain:Build({
    {Type = "SubTab", Title = "Pull"},
    {Type = "Info", Height = 64, Text = "by Javier", TextSize = 30, Bold = true, Align = "Center", Color = "accent"}, -- banner (inicio de Main)
    {Type = "Section", Title = "Control"},
    tog("Pull", "enabled", function(v)
        if not v then stopCheck() stopPull(false) end
        refreshAll()
        notify("Prismatic Hub", v and "Pull module active" or "Pull module standby")
    end),
    tog("Dash Cancel", "dashCancel"),
    desc(pick("Mode", "mode", {"Magnetic V1", "Magnetic V2", "Strength V1", "Pull Force", "Ego Physics"}, function(v) Move.physMod.sync() notify("Mode", "Movement set to " .. v) end),
        "Magnetic V1 = AssemblyLinearVelocity each frame (direct), at Pull Speed. Magnetic V2 = a LinearVelocity constraint (firmer), at Pull Speed. Strength V1 = Ego Dash Hub style: its own speed, Pull Strength (15-100), with Smooth End; Speed Curve sets how its speed changes with the distance. All aim with IK."),
    {Type = "Info", Height = 92, Text = "<b>IK</b> solves, every frame and in closed form, the direction that lands you on the target's predicted position, turns it with slerp at a limited rate and never lets your speed go past the distance that is left. <b>Braking</b> (off by default) adds the dash's stepped decay: x0.95 every 1/60 s."},

    {Type = "Section", Title = "Magnetic V1"},
    {Type = "Info", Height = 58, Text = "<b>AssemblyLinearVelocity</b> written every frame, at <b>Pull Speed</b>. Direction by IK."},
    desc(sld("Pull Speed", "pullSpeed", 40, 400, 5, function(v) return tostring(v) end),
        "Speed of the pull in studs/s. Used by Magnetic V1 and V2."),

    {Type = "Section", Title = "Magnetic V2"},
    {Type = "Info", Height = 58, Text = "A <b>LinearVelocity</b> constraint (firmer than V1), at <b>Pull Speed</b>. Direction by IK."},
    desc(pick("Max Force", "maxForceType", {"Smooth", "Default", "Aggressive", "Extreme", "Infinite", "Dash"}),
        "Force limit of the pull constraint on X, Y and Z (LinearVelocity: Magnetic V2, Pull Force, and Strength V1 if set to it). Smooth 1e5, Default 1e6, Aggressive 1e7, Extreme 1e8, Infinite = no limit, Dash = the game's own dash limit. Y holds your height and lets go while you rise (jumps)."),
    desc(sld("Max Force Multiplier", "maxForceMult", 0.5, 10, 0.5, function(v) return string.format("x%g", v) end), "Multiplies the Max Force type. Default x2 = 2e6. Infinite ignores it."),

    {Type = "Section", Title = "Ego Pivot"},
    desc(pick("Ego Pivot", "egoPivot", {"Off", "Pull + Pivot", "Pivot Only"}),
        "PivotTo onto the target; it always cancels the dash and zeroes your velocity. Pull + Pivot = your selected pull runs first and pivots inside Pivot Range. Pivot Only = no pull: it pivots as soon as Facing detects the target between Window Start and Window End."),
    desc(sld("Pivot Range", "pivotRange", 0.1, 2, 0.1, studs), "Pull + Pivot only. Horizontal distance to the pull goal that triggers the pivot."),
    desc(sld("Pivot Intensity", "pivotIntensity", 10, 100, 5, pct), "How much of the way to the pivot point the PivotTo moves you. 100% = exactly onto it."),
    {Type = "Button", Title = "Pivot Editor 3D", Desc = "Choose where the pivot puts you: body, grid and a circle you move in 3D.", Label = "OPEN", Callback = function()
        Move.editorState.want = true
        Move.editor.sync()
    end},

    {Type = "Section", Title = "Strength V1"},
    {Type = "Info", Height = 58, Text = "<b>Ego Dash Hub</b> pull: its own speed, <b>Pull Strength</b>, written in AssemblyLinearVelocity (X/Z, Y stays free). Direction by IK."},
    desc(sld("Pull Strength", "pullStrength", 15, 100, 1, function(v) return tostring(math.floor(v + 0.5)) end),
        "Strength V1 pull speed in studs/s (15 to 100, steps of 1). Distance Intensity scales it with the distance."),
    desc(pick("Speed Curve", "strCurve", {"Far Fast", "Near Fast"}),
        "Far Fast = fast when the target is far, slow when close. Near Fast = slow when far, fast when close. Only with Speed Mode = Intensity."),
    desc(pick("Speed Mode", "strSpeedMode", {"Intensity", "Near / Far"}),
        "Intensity = Pull Strength scaled by Distance Intensity, between Min and Max Speed. Near / Far = you set the far and near speed yourself."),
    desc(sld("Distance Intensity", "strDistIntensity", 0, 100, 5, pct), "How much the distance changes the speed. 0% = constant speed, using Deceleration / Smooth."),
    desc(sld("Min Speed", "strMinSpeed", 1, 60, 1, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end), "Slowest the pull can go, so it never crawls."),
    desc(sld("Max Speed", "strMaxSpeed", 20, 250, 5, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end), "Fastest the pull can go, so it never gets too violent."),
    desc(sld("Far Speed", "strFar", 5, 250, 5, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end),
        "Speed when the pull starts, far from the target. Only with Speed Mode = Near / Far."),
    desc(sld("Near Speed", "strNear", 5, 250, 5, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end),
        "Speed as you reach the target. Only with Speed Mode = Near / Far."),
    desc(pick("Strength Velocity", "strVel", {"AssemblyLinearVelocity", "LinearVelocity"}),
        "AssemblyLinearVelocity = written every frame, Y stays free. LinearVelocity = constraint (firmer), uses Max Force and holds your height."),
    desc(tog("Fixed Goal", "fixedGoal"), "Strength modes only. Ego Dash Hub style: the point you are pulled to is fixed when the pull starts (no chasing, no IK lead). Off = it follows the target. With no initial teleport, a moving target can end up far from the fixed point."),
    desc(tog("Smooth End", "smoothEnd"), "Strength modes only. Removes the shake at the end of the pull: the speed eases to zero over the last part of Pull Duration and softens within 1 stud of the target. Off = raw ending."),

    {Type = "Section", Title = "Ego Physics"},
    {Type = "Info", Height = 76, Text = "Own 3D physics: each frame covers the share of the <b>remaining</b> distance the curve asks for. Uses <b>Pull Duration</b>; ignores Deceleration, Smooth, Flow, Blend and Natural Pull."},
    desc(pick("Physics Curve", "physCurve", {"Far Fast", "Constant", "Soft", "Near Fast", "Expo", "Sine"}),
        "Far Fast = fast start, soft arrival. Constant = same speed. Soft / Sine = ease in and out. Near Fast = slow start, hits fast. Expo = explosive start."),
    desc(sld("Arc Height", "physArc", 0, 10, 0.5, studs), "Jumps in an arc this high on the way. 0 = straight line."),
    desc(sld("Physics Max Speed", "physMaxSpeed", 20, 400, 5, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end),
        "Speed limit. If the curve needs more, the pull takes longer instead of being clipped."),
    desc(tog("Physics Report", "physReport"), "After each pull: average and maximum error between the command and your real position, and the final distance."),
    desc(pick("Stick Mode", "physStick", {"Off", "Timed", "Always"}),
        "What happens on arrival. Off = the pull ends. Timed = stay with the enemy for Stick Time. Always = until you jump, dash, cancel or get past Break Distance."),
    desc(sld("Stick At", "physStickAt", 0.1, 5, 0.1, studs), "Distance to the goal where sticking starts."),
    desc(sld("Enemy Velocity", "physEnemyPct", 1, 100, 1, pct), "How much of the enemy's velocity is added to yours while stuck."),
    desc(sld("Stick Correction", "physCorrect", 0, 100, 5, pct), "Pull back toward the goal while stuck. 0% = only velocity is added."),
    desc(sld("Stick Time", "physStickTime", 0.1, 10, 0.1, secs), "Timed mode only."),
    desc(sld("Break Distance", "physBreak", 2, 30, 1, studs), "Sticking ends if the enemy gets this far."),

    {Type = "Section", Title = "Pull Force"},
    {Type = "Info", Height = 76, Text = "A <b>LinearVelocity</b> on X, Y and Z: it never lets go of your height. Uses <b>Pull Speed</b> and <b>Max Force</b>."},
    desc(sld("Arrive Sharpness", "pfGain", 5, 40, 1, function(v) return tostring(math.floor(v + 0.5)) end),
        "Pull Force only. Higher = stays fast longer and brakes harder. Lower = softer arrival, may need more Pull Duration."),

    {Type = "Section", Title = "Braking"},
    desc(tog("Braking", "brake", function(v) notify("Braking", v and "Stepped decay ON" or "Stepped decay OFF") end),
        "All three pulls. The dash's stepped decay: the speed drops x0.95 every 1/60 s and ends with the dash's stepped brake, finishing right at Pull Duration. Off = the speed is not braked this way (default). Sync is in Settings > General > Pull."),

    {Type = "Section", Title = "Target"},
    desc(pickMulti("Target", "targetPart", {"Head", "Neck", "Torso"}, function() notify("Target", "Aiming at " .. table.concat(selTargets(), " + ")) end),
        "Where you aim. Pick several to aim at their midpoint. Neck = where head meets torso."),

    {Type = "Section", Title = "Aiming"},
    desc(tog("Predict Target", "predictTarget"), "IK intercept: aims where the target will be when you arrive. Off = aims at where they are now."),

    {Type = "Section", Title = "Ping Compensation"},
    tog("Ping Compensation", "pingComp", function(v)
        if v then
            PingPred.start()
            task.delay(1, function()
                local st = PingPred.stats()
                notify("Ping Comp", string.format("Ping ~%d ms | jitter ~%d ms | lead ~%d ms",
                    math.floor(st.rttMs + 0.5), math.floor(st.jitterMs + 0.5), math.floor(st.compMs + 0.5)))
            end)
        else
            PingPred.stop()
        end
    end),
    sld("Ping Comp Amount", "pingCompAmount", 0, 150, 10, pct, function(v) PingPred.setCompFactor(0.7 * v / 100) end),

    {Type = "Section", Title = "Platform"},
    tog("Platform", "platform"),
    sld("Platform -Y", "platformY", 0, 10, 0.1, function(v) return v > 0 and string.format("-%.1f studs", v) or "0.0 studs" end),

    {Type = "SubTab", Title = "Motion"},
    {Type = "Section", Title = "Motion"},
    tog("Deceleration", "deceleration"),
    tog("Smooth", "smooth"),
    sld("Smooth Intensity", "smoothAmount", 0, 100, 5, pct),
    desc(sld("Flow Intensity", "flow", 0, 100, 5, pct), "Natural curves + soft start. 0% = off."),
    desc(tog("Natural Pull", "natural"), "Speeds up and brakes smoothly, curving in instead of a straight dash. Off = raw pull."),
    desc(sld("Natural Amount", "naturalAmount", 0, 100, 5, pct), "Softer start and landing. Higher = a bit slower pull."),
    desc(pick("Curve", "curve", {"Linear", "In", "Out", "In-Out", "Expo"}, function() win:Refresh() end),
        "Shape of the launch and braking (needs Smooth ON)."),
    {Type = "Info", Height = 54, Text = function() return CURVE_INFO[S.curve] or CURVE_INFO["In-Out"] end},

    {Type = "SubTab", Title = "Magnet"},
    {Type = "Section", Title = "Magnet"},
    desc(tog("Magnet Blend", "magnetBlend"), "Eases your speed into the pull. Off = raw speed."),
    desc(sld("Blend Strength", "magnetSmooth", 10, 100, 5, pct), "How fast your speed follows the pull."),

    {Type = "SubTab", Title = "Finish"},
    {Type = "Section", Title = "End of Pull"},
    tog("Instant Stop", "instantStop"),
    desc(tog("Zero Velocity On Snap", "snapZeroVel"), "Snap in range: stop dead. Else: kill dash."),
    desc(sld("Snap Range", "snapRange", 0.1, 2, 0.1, studs), "Distance to the target where the snap (and zero velocity) kicks in."),
    desc(pickMulti("Zero Velocity Mode", "zeroVelMode", {"Horizontal", "Vertical", "Angular"}), "What the snap zeroes. Pick any: Horizontal = X/Z, Vertical = Y, Angular = spin."),
    desc(tog("Smooth Velocity To 0", "smoothZero"), "At the end of the pull your speed fades to 0 like Smooth End instead of dropping at once. A fast pull shortens the fade by itself so you don't slide past the target. Instant Stop and Inertia keep their own ending."),
    desc(sld("Smooth Zero Intensity", "smoothZeroAmount", 0, 100, 5, pct), "Longer fade and a little more slide allowed after the snap. 0% = very short, 100% = up to 0.3 s."),
    tog("Inertia", "inertia"),
    sld("Inertia Strength", "inertiaAmount", 0, 100, 5, pct),
    sld("Inertia Time", "inertiaTime", 0.05, 0.5, 0.01, secs),

    {Type = "Section", Title = "Frog Jump"},
    desc(tog("Frog Jump", "frogJump"), "Jump again in mid-air right after a pull."),
    desc(sld("Jump Window", "frogWindow", 0.2, 2, 0.05, secs), "How long after the pull you can frog jump."),
    desc(sld("Extra Jumps", "frogJumps", 1, 4, 1, function(v) return tostring(math.floor(v + 0.5)) end), "Mid-air jumps allowed inside the window."),
    desc(sld("Jump Power", "frogPower", 0.5, 2, 0.05, function(v) return pct(v * 100) end), "Strength of each frog jump."),

    {Type = "SubTab", Title = "Tuning"},
    {Type = "Section", Title = "Tuning"},
    sld("Max Range", "range", 1, 20, 0.5, studs),
    desc(tog("Y Debug Log", "yDebug"), "Records height, vertical speed and Humanoid state every frame of each pull (saved to PrismaticHub_Y_log.txt)."),
    {Type = "Button", Title = "Copy Y Log", Desc = "Copies the log of the last pull to the clipboard.", Label = "COPY", Callback = function()
        local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if not Move.yLog then notify("Y Debug Log", "No log yet: turn on Y Debug Log and do a pull", {Kind = "warn", Duration = 4}) return end
        local ok = clip and pcall(clip, Move.yLog)
        notify("Y Debug Log", ok and "Log copied" or "No clipboard here: see PrismaticHub_Y_log.txt", {Kind = ok and "success" or "warn", Duration = 4})
    end},
    desc(tog("Vertical Impulse", "vImpulse"), "Upward impulses every physics step keep you from sinking during the pull."),
    desc(sld("Impulse Strength", "vImpulsePower", 0, 100, 5, pct), "How much of the fall each impulse cancels. 100% = you never sink."),
    desc(sld("Impulse Lift", "vImpulseLift", 0, 20, 0.5, function(v) return string.format("%.1f studs/s", v) end), "Holds a slow upward speed during the pull. 0 = just keeps your height."),
    sld("Pull Duration", "pullDuration", 0.1, 3, 0.01, secs),
    sld("Noclip Extra Time", "noclipExtra", 0, 1, 0.01, secs),
    desc(tog("Land On Top", "landOnTop"), "The pull leaves you ON TOP of the target (Magnetic: 2.5 studs above the torso, Strength: standing on it like Ego Dash Hub) and climbs / drops there while you move in. Off = you end at torso height."),
    desc(sld("Land Height", "landAdjust", -4, 4, 0.1, function(v) return string.format("%+.1f studs", v) end),
        "Fine tune of the landing height. It is added to the target like Height Clearance, so detection, aim, snap and velocity 0 all use it, even with Land On Top off. Negative = lower, positive = higher. Default -1.0."),
    sld("Height Clearance", "heightClearance", 0, 4, 0.1, studs),

    {Type = "Section", Title = "Detection Window"},
    sld("Window Start", "windowStart", 0, 0.76, 0.01, secs),
    sld("Window End", "windowEnd", 0.1, 1.5, 0.01, secs),
    sld("Stick Distance", "stickDistance", 1, 20, 0.5, studs),
    desc(sld("Check Length", "checkLength", 0.2, 10, 0.1, studs), "Facing: how far in front of you the box reaches. Raycast: the ray only counts if it hits the enemy within this many studs (1.5 by default)."),
    desc(sld("Check Width", "checkWidth", 1, 15, 0.5, studs), "Facing mode only."),

    {Type = "Info", Height = 64, Text = "by Javier", TextSize = 30, Bold = true, Align = "Center", Color = "accent"}, -- banner (final de Main)
})

-- ---------------------------------------------------------------------
-- VISUALS
-- ---------------------------------------------------------------------
-- ---------------------------------------------------------------------
-- LOCK-ON (de Ego Dash Hub; sin Lock Duration)
-- ---------------------------------------------------------------------
local tabLock = win:AddTab("Targeting", {Section = "Gameplay", Icon = "scope"})
tabLock:Build({
    {Type = "Section", Title = "After-Dash Lock-On"},
    {Type = "Info", Height = 58, Text = "Lock-on only turns your <b>character</b> to face the target. Your camera is never moved, rotated or changed."},
    desc(tog("Lock On After Dash", "lockOn"), "Faces them once the pull finishes."),
    desc(sld("Activation Delay", "lockDelay", 0, 3, 0.05, function(v) return v <= 0 and "Instant" or secs(v) end), "Wait this long after the pull ends."),
    desc(sld("Turn Speed", "lockSpeed", 1, 60, 1, function(v) return v >= 60 and "Instant" or tostring(math.floor(v + 0.5)) end), "Higher snaps around faster. Max = instant."),
    desc(sld("Break Range", "lockRange", 5, 100, 1, function(v) return string.format("%d studs", math.floor(v + 0.5)) end), "Lock drops if they get farther than this."),
    desc(tog("Release On Move", "lockCancelOnMove"), "Walking releases the lock early."),

    {Type = "Section", Title = "Lock Button"},
    desc(tog("Lock Button", "lockButtonVisible", function() Move.applyLockStyle() end), "Floating button to lock / unlock."),
    tog("Lock Button Pos", "lockButtonLocked", function() Move.applyLockStyle() end),
    sld("Lock Button Size", "lockButtonSize", 44, 110, 2, px, function() Move.applyLockStyle() end),
})

-- ---------------------------------------------------------------------
-- ---------------------------------------------------------------------
local tabBlock = win:AddTab("Defense", {Section = "Gameplay", Icon = "shield"})
tabBlock:Build({
    {Type = "Section", Title = "Auto Block"},
    {Type = "Info", Height = 78, Text = "Reads enemy attack animations and holds your block key (F) at the right moment.."},
    desc(tog("Auto Block", "autoBlock", function(v)
        AutoBlock.sync()
        notify("Auto Block", v and "Auto Block ON" or "Auto Block OFF")
    end), "Blocks incoming attacks for you (key F)."),

    {Type = "Section", Title = "What to Block"},
    tog("M1's", "abM1"),
    tog("Dashes", "abDash"),
    tog("Consecutive Punches", "abPunches"),
    tog("Lethal Whirlwind Stream", "abWhirlwind"),
    tog("Binding Cloth", "abCloth"),
    desc(tog("Only Block If Facing Me", "abFacing"), "Ignores attacks that can't reach you."),
    desc(tog("Auto M1 After Block", "abAutoM1"), "Counter-attacks right after a block."),

    {Type = "Section", Title = "Auto Rotate"},
    desc(tog("Auto Rotate to Target", "abRotate", function() AutoBlock.sync() end), "Turns you toward the attacker."),
    desc(pick("Rotate Method", "abRotateMethod", {"BodyGyro", "Camera"}, function() AutoBlock.sync() end),
        "BodyGyro turns you. Camera turns the camera."),

    {Type = "Section", Title = "Network"},
    desc(tog("Network Flags", "abNetFlags", function() AutoBlock.sync() end), "Faster physics sending while Auto Block is on."),
})

local tabAutoDash = win:AddTab("Automation", {Section = "Gameplay", Icon = "sparkles"})
tabAutoDash:Build({
    {Type = "Section", Title = "Uppercut Dash"},
    {Type = "Info", Height = 58, Text = "When your <b>uppercut</b> animation plays, the dash remote fires by itself after the delay you choose."},
    desc(tog("Auto Dash", "autoDash", function(v) AutoDash.sync() notify("Auto Dash", v and "Auto Dash ON" or "Auto Dash OFF") end), "Dashes for you right after an uppercut."),
    desc(sld("Dash Delay", "autoDashDelay", 0, 1, 0.01, function(v) return v <= 0 and "Instant" or secs(v) end), "Wait after the uppercut is detected. 0 = instant."),
    desc(sld("Dash Cooldown", "autoDashCooldown", 0, 7, 0.1, function(v) return v <= 0 and "Off" or string.format("%.1f s", v) end), "Wait this long before it can dash again. 0 to 7 s."),

    {Type = "Section", Title = "Auto Jump"},
    desc(tog("Auto Jump", "autoJump", function(v) AutoDash.sync() notify("Auto Jump", v and "Auto Jump ON" or "Auto Jump OFF") end), "Also jumps right after an uppercut."),
    desc(sld("Jump Delay", "autoJumpDelay", 0, 1, 0.01, function(v) return v <= 0 and "Instant" or secs(v) end), "Wait after the uppercut is detected. 0 = instant."),
    desc(sld("Auto Jump Power", "autoJumpPower", 10, 200, 5, function(v) return string.format("%d studs/s", math.floor(v + 0.5)) end), "How hard the auto jump launches you up. 50 = a normal Roblox jump."),

    {Type = "Section", Title = "Absolute Sync"},
    {Type = "Info", Height = 58, Text = "Moves your character a little ahead of your real position based on your <b>ping</b> and your speed, and stops it at walls."},
    desc(tog("Absolute Sync", "absSync", function(v)
        AbsoluteSync.sync()
        notify("Absolute Sync", v and "Absolute Sync ON" or "Absolute Sync OFF")
    end), "Loads on start. Turn it off to remove the lead completely."),
    desc(sld("Sync Horizontal", "absSyncXZ", 0, 3, 0.05, function(v) return string.format("x%.2f", v) end), "How far ahead you are moved sideways. 1 = your ping."),
    desc(sld("Sync Vertical", "absSyncY", 0, 3, 0.05, function(v) return string.format("x%.2f", v) end), "Same, for jumping and falling."),
    desc(sld("Sync Smoothness", "absSyncLerp", 0.01, 1, 0.01, function(v) return string.format("%.2f", v) end), "Low = smoother, high = reacts faster."),

    {Type = "Section", Title = "Visual Clones"},
    {Type = "Info", Height = 82, Text = "Draws a <b>copy</b> of each nearby enemy at the position your <b>ping</b> predicts. The real player is never moved: it is only hidden on your screen while its clone exists. It uses the Ping Compensation engine (starts by itself)."},
    desc(tog("Visual Clones", "cloneVisual", function(v)
        ClonesMod.sync()
        notify("Visual Clones", v and "Predicted-position clones ON" or "Visual clones OFF")
    end), "Shows where each enemy will be when your action reaches the server. Off = they fade back to their real position."),
    desc(sld("Clone Range", "cloneRange", 20, 200, 10, function(v) return string.format("%d studs", math.floor(v + 0.5)) end), "Only players closer than this get a clone; the rest look normal (saves performance)."),
    desc(sld("Max Clones", "cloneMax", 1, 20, 1, function(v) return tostring(math.floor(v + 0.5)) end), "At most this many clones at once (the nearest players)."),
    desc(tog("Enemies Only", "cloneTeamCheck"), "Players on your team keep their real look (no clone)."),
    desc(tog("Clone Smooth", "cloneSmooth"), "Interpolates each clone's path between snapshots so enemies move smoothly. The delay is compensated with the enemy's speed, so it does not add lag."),
    desc(sld("Smooth Delay", "cloneSmoothDelay", 0, 200, 10, function(v) return string.format("%d ms", math.floor(v + 0.5)) end), "How far behind the interpolation buffer renders. More = smoother."),

    {Type = "Section", Title = "Hitbox"},
    desc(tog("Hitbox", "hitbox", function(v)
        HitboxMod.sync()
        notify("Hitbox", v and "Hitbox ON" or "Hitbox OFF")
    end), "Invisible colliders on the other players (client side). Loads on start."),

    {Type = "Section", Title = "Hitbox Expander"},
    desc(tog("Hitbox Expander", "hbxOn", function(v)
        HitboxMod.sync()
        notify("Hitbox Expander", v and "Hitbox Expander ON" or "Hitbox Expander OFF")
    end), "Makes the other players' parts bigger on YOUR screen (client side). Off = everything goes back to how it was. It only works in games that check those parts on your side."),
    desc(sld("Size", "hbxSize", 2, 100, 1, function(v) return string.format("%d studs", math.floor(v + 0.5)) end), "Width and depth of the expanded parts."),
    desc(sld("Height", "hbxHeight", 2, 100, 1, function(v) return string.format("%d studs", math.floor(v + 0.5)) end), "Height of the expanded parts."),
    desc(sld("Transparency", "hbxTransparency", 0, 1, 0.05, function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end), "100% = invisible. Lower it to see the hitbox."),
    pick("Color", "hbxColor", {"White", "Red", "Green", "Blue", "Purple", "Yellow"}),
    pick("Material", "hbxMaterial", {"Plastic", "Neon", "ForceField"}),
    desc(pickMulti("Parts", "hbxParts", {"HumanoidRootPart", "Head", "Torso"}), "Which parts get expanded. HumanoidRootPart is the usual one; Head and Torso make the visible body bigger if Transparency is low."),
    desc(tog("Can Collide", "hbxCanCollide"), "Off = the big box doesn't push you or block you (recommended)."),
    desc(tog("Skip Teammates", "hbxTeamCheck"), "Players on your team keep their normal size."),
    desc(tog("Skip Dead", "hbxSkipDead"), "Dead players keep their normal size."),
    desc(sld("Max Distance", "hbxRange", 0, 1000, 10, function(v) return v < 5 and "Unlimited" or string.format("%d studs", math.floor(v + 0.5)) end), "Only players closer than this get expanded; the rest stay normal. 0 = unlimited."),
    desc(sld("Update Every", "hbxRate", 1, 10, 1, function(v) return v < 1.5 and "every frame" or string.format("every %d frames", math.floor(v + 0.5)) end), "How often it re-applies the size. Higher = lighter on the game, but a respawned player stays normal a bit longer."),
})

local tabVisuals = win:AddTab("Visuals", {Section = "Extras", Icon = "eye"})
tabVisuals:Build({
    {Type = "SubTab", Title = "Buttons"},
    {Type = "Section", Title = "Manual Pull"},
    tog("Manual Pull", "manualPullVisible", applyManualPullStyle),
    tog("Lock Pull Pos", "manualPullLocked", applyManualPullStyle),
    sld("Pull Size", "manualPullSize", 44, 110, 2, px, applyManualPullStyle),
    sld("Button Transparency", "buttonTransparency", 0, 0.9, 0.01, function(v) return pct(v / 0.9 * 100) end, applyManualPullStyle),
    sld("Roundness", "roundness", 0, 55, 1, px, applyManualPullStyle),

    {Type = "Section", Title = "Display"},
    tog("FPS Boost", "fpsBoost", function(v)
        setFpsBoost(v)
        notify("FPS Boost", v and "Simplifying graphics" or "Restoring graphics")
    end),
})

-- MASTERSTRAP V4: al pulsar "Load V4" copia las FFlags al portapapeles y carga el loader
local MSV4 = {
    URL = "https://raw.githubusercontent.com/justin30josue-design/M-sterstrapv4/refs/heads/main/v4.lua",
    FFLAGS = [=[{
  "FIntMaxCloudAssetDimension": "1",
  "RenderTextureTotalBudgetCount": 0
}]=],
    busy = false,
    loaded = false,
}

function MSV4.fetch()
    local ok, body = pcall(function() return game:HttpGet(MSV4.URL) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    local req = (syn and syn.request) or (fluxus and fluxus.request) or request or http_request or httpRequest
    if req then
        local ok2, res = pcall(req, {Url = MSV4.URL, Method = "GET"})
        if ok2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    return nil
end

function MSV4.load()
    if MSV4.busy then
        notify("Masterstrap V4", "Already loading...")
        return
    end

    -- 1) FFlags al portapapeles (siempre que se pulsa el boton)
    local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    local copied = clip and pcall(clip, MSV4.FFLAGS)

    if MSV4.loaded then
        notify("Masterstrap V4", copied and "Already loaded - FFlags copied" or "Already loaded (no clipboard here)")
        return
    end

    -- 2) Descargar y ejecutar el loader
    MSV4.busy = true
    notify("Masterstrap V4", copied and "FFlags copied - loading V4..." or "Loading V4 (no clipboard here)...")
    task.spawn(function()
        local body = MSV4.fetch()
        if not body then
            notify("Masterstrap V4", "Download failed - check your connection")
            MSV4.busy = false
            return
        end
        local compile = loadstring or load
        local fn, cerr
        if compile then fn, cerr = compile(body) end
        if not fn then
            notify("Masterstrap V4", "Could not compile: " .. tostring(cerr))
            MSV4.busy = false
            return
        end
        local okRun, rerr = pcall(fn)
        if okRun then
            MSV4.loaded = true
            notify("Masterstrap V4", "Loaded")
        else
            notify("Masterstrap V4", "Error running V4: " .. tostring(rerr))
        end
        MSV4.busy = false
    end)
end

tabVisuals:Build({
    {Type = "SubTab", Title = "Fonts"},
    {Type = "Section", Title = "Fonts"},
    tog("Enable Fonts", "fontsEnabled", function(v)
        if v then
            Fonts.status = "Loading fonts..."
            FontsMod.sync() -- descarga el modulo la primera vez; despues solo reaplica
        else
            Fonts.stop(true)
            Fonts.status = "Off. Turn on Enable Fonts to load them."
            if Fonts.statusLabel and Fonts.statusLabel.Parent then Fonts.statusLabel.Text = Fonts.status end
        end
        for _, fn in ipairs(Fonts.rowRefreshers) do fn() end
    end),
    {Type = "Slider", Title = "Font Size", Min = 50, Max = 150, Step = 5, Format = pct,
        Get = function() return S.fontSize end,
        Set = function(v)
            if v == S.fontSize then return end
            S.fontSize = v
            saveSettings()
            Fonts.rescan()
        end},
})

local visFonts = tabVisuals:SubTab("Fonts") -- las filas de fuentes que siguen van a esta sub-pestana

-- linea de estado del motor de fuentes (Fonts.statusLabel lo actualiza el motor)
visFonts:Custom(30, function(row, h)
    local l = h.text(row, Fonts.status, 11, "sub")
    l.Position, l.Size = UDim2.fromOffset(14, 0), UDim2.new(1, -28, 1, 0)
    Fonts.statusLabel = l
end)

visFonts:Build({
    {Type = "Button", Title = "Restart Font", Label = "RESTART", Callback = function()
        playSound("CLICK")
        task.spawn(function()
            local msg = Fonts.restart()
            for _, fn in ipairs(Fonts.rowRefreshers) do fn() end
            refreshAll()
            notify("Fonts", msg)
        end)
    end},
    {Type = "Button", Title = "Default Font", Label = "DEFAULT", Callback = function()
        Fonts.stop(true)
        S.fontsEnabled = false
        S.fontSelected = ""
        S.fontSize = 100
        saveSettings()
        refreshAll()
        playSound("OFF")
        notify("Fonts", "Default font restored")
    end},
})

-- lista de fuentes: filas dinamicas al final de la pagina (se reconstruyen cuando cambia la lista)
local fontRows = {}
local function fontRow(entry)
    local row = visFonts:Custom(46, function(row, h)
        local name = h.text(row, entry.name, 15, "fg")
        name.Position, name.Size = UDim2.fromOffset(14, 0), UDim2.new(1, -48, 1, 0)
        pcall(function() name.FontFace = entry.fontFace end)

        local dot = h.create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
            Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0,
        }, row)
        h.round(dot, 5)
        h.bind(dot, "BackgroundColor3", "accent")

        local function refresh()
            dot.Visible = (S.fontsEnabled and Fonts.active and Fonts.current == entry.id) and true or false
        end
        refresh()
        Fonts.rowRefreshers[#Fonts.rowRefreshers + 1] = refresh

        h.click(row, function()
            S.fontSelected = entry.id
            S.fontsEnabled = true
            Fonts.applyCurrent(true)
            saveSettings()
            refreshAll()
            playSound("CLICK")
        end)
    end)
    fontRows[#fontRows + 1] = row
end

Fonts.onChange = function()
    if not alive then return end
    for _, r in ipairs(fontRows) do pcall(function() r:Destroy() end) end
    fontRows = {}
    Fonts.rowRefreshers = {}
    for _, entry in ipairs(Fonts.list) do fontRow(entry) end
end

-- ---------------------------------------------------------------------
-- FUN: avatar (Headless / Korblox) + boton Dash Cancel
-- ---------------------------------------------------------------------
local tabFun = win:AddTab("Fun", {Section = "Extras", Icon = "gamecontroller"})
tabFun:Build({
    {Type = "Section", Title = "Avatar (client-side)"},
    tog("Headless", "headless", function() Cosmetics.sync() end),
    tog("Korblox", "korblox", function(v)
        Cosmetics.sync()
        if v then
            pcall(function()
                StarterGui:SetCore("SendNotification", {Title = "Korblox", Text = "Credit: ozashub / Boog X", Duration = 4})
            end)
        end
    end),

    {Type = "Section", Title = "Dash Cancel Button"},
    desc(tog("Dash Cancel Button", "dcButtonVisible", function() Move.applyFunStyle() end), "Floating button on screen. Tap it to cancel your dash. Drag it to move it."),
    desc(pick("Dash Cancel Mode", "dcMode", {"Normal", "Velocity 0", "Both"}),
        "Normal = stops the pull and kills the dash. Velocity 0 = sets your speed to 0 using the same Zero Velocity Mode as the pull (Horizontal / Vertical / Angular). Both = Normal + Velocity 0."),
    tog("Lock Dash Cancel Pos", "dcButtonLocked", function() Move.applyFunStyle() end),
    sld("Dash Cancel Size", "dcButtonSize", 44, 110, 2, px, function() Move.applyFunStyle() end),
    sld("Dash Cancel Roundness", "dcButtonRoundness", 0, 55, 1, px, function() Move.applyFunStyle() end),
    desc(sld("Dash Cancel Transparency", "dcButtonTransparency", 0, 0.9, 0.01, function(v) return pct(v / 0.9 * 100) end, function() Move.applyFunStyle() end),
        "Only the button background. The border stays the same."),
})

-- ---------------------------------------------------------------------
-- SETTINGS
-- ---------------------------------------------------------------------
-- =====================================================================================================================
-- SCRIPTS: cargador de scripts externos (Masterstrap V4, Ghost Hub...). Para anadir otro: una entrada mas en ScriptLoader.list.
--   {id = clave unica, name = nombre en los avisos, title = titulo del boton, desc = descripcion, url = enlace RAW del script,
--    confirm = true -> hay que pulsar LOAD dos veces en 5 s (para scripts que no se pueden revisar)}
-- Se descarga con game:HttpGet (o request / http_request), se compila con loadstring y se ejecuta en pcall: si falla, solo avisa.
-- =====================================================================================================================
local ScriptLoader = {
    state = {},
    list = {
        {
            id = "ghost", name = "Ghost Hub", title = "Load Ghost Hub", confirm = true,
            desc = "Loads the Ghost Hub script (key bypass). It is obfuscated, so its code can't be checked: press LOAD twice within 5 seconds to confirm.",
            url = "https://raw.githubusercontent.com/blabla6767yoo-cmyk/Scripts/refs/heads/main/Ghost%20Hub%20Key%20Bypass",
        },
    },
}

function ScriptLoader.fetch(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    local req = (syn and syn.request) or (fluxus and fluxus.request) or request or http_request or httpRequest
    if req then
        local ok2, res = pcall(req, {Url = url, Method = "GET"})
        if ok2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    return nil
end

function ScriptLoader.run(e)
    local st = ScriptLoader.state[e.id]
    if not st then st = {} ScriptLoader.state[e.id] = st end
    if st.busy then notify(e.name, "Already loading...") return end
    if st.loaded then notify(e.name, "Already loaded in this session") return end
    if e.confirm and (not st.armedAt or os.clock() - st.armedAt > 5) then
        st.armedAt = os.clock()
        notify(e.name, "Press the button again within 5 s to confirm")
        return
    end
    st.armedAt = nil
    st.busy = true
    notify(e.name, "Loading...")
    task.spawn(function()
        local body = ScriptLoader.fetch(e.url)
        if not body then
            notify(e.name, "Download failed - check your connection")
            st.busy = false
            return
        end
        local compile = loadstring or load
        local fn, cerr
        if compile then fn, cerr = compile(body) end
        if not fn then
            notify(e.name, "Could not compile: " .. tostring(cerr))
            st.busy = false
            return
        end
        local okRun, rerr = pcall(fn)
        if okRun then
            st.loaded = true
            notify(e.name, "Loaded")
        else
            notify(e.name, "Error running it: " .. tostring(rerr))
        end
        st.busy = false
    end)
end

local tabScripts = win:AddTab("Scripts", {Section = "Extras", Icon = "document"})
do
    local rows = {
        {Type = "Section", Title = "Script Loader"},
        {Type = "Info", Height = 92, Text = "Scripts here come from outside this hub and run with your executor's full permissions. <b>Masterstrap V4</b> is your own repo. <b>Ghost Hub</b> is obfuscated, so its code can't be inspected: only load it if you trust the source."},

        {Type = "Section", Title = "Masterstrap"},
        {Type = "Button", Title = "Load V4", Desc = "Copies the FFlags and loads the V4 loader.", Label = "LOAD", Callback = function() MSV4.load() end},

        {Type = "Section", Title = "Hubs"},
    }
    for _, e in ipairs(ScriptLoader.list) do
        rows[#rows + 1] = {Type = "Button", Title = e.title, Desc = e.desc, Label = "LOAD", Callback = function() ScriptLoader.run(e) end}
    end
    tabScripts:Build(rows)
end

local tabSettings = win:AddTab("Settings", {Section = "System", Icon = "gearshape"})
tabSettings:Build({
    {Type = "SubTab", Title = "General"},
    {Type = "Section", Title = "Language"},
    desc(pick("Language", "language", {"English", "Spanish"}, function()
        I18N.apply()
        win:Refresh() -- los textos de la interfaz se vuelven a escribir en el idioma elegido
        notify("Language", "Language changed")
    end), "Interface language."),

    {Type = "Section", Title = "Feedback"},
    pick("Sound", "audio", {"Cybernetic", "Vintage", "Silent"}),

    {Type = "Section", Title = "Pull"},
    desc(tog("Sync", "sync", function(v) notify("Sync", v and "Sync ON" or "Sync OFF") end),
        "Only matters with Braking ON. ON = the braking steps land on the same ticks as your dash (locked to the dash clock). OFF = the steps are counted from the start of the pull. Applies to every pull mode."),
    desc(pick("Detection Mode", "detectMode", {"Facing", "Raycast"}, function(v) Detect.reset() notify("Detection", v .. " detection") end),
        "When the pull starts after the dash. Facing = the box in front of you. Raycast = a ray along your dash: the pull starts only if it touches the enemy within Check Length (1.5 studs by default)."),
    desc(sld("Raycast Interval", "raycastInterval", 1, 30, 1, function(v) local n = math.floor(v + 0.5) return n == 1 and "1 frame" or (n .. " frames") end),
        "Raycast only. A ray is cast every this many frames. 2 = default, 1 = every frame (most precise, a little more cost)."),

    {Type = "SubTab", Title = "Noclip"},
    {Type = "Section", Title = "Noclip Parts"},
    desc(pick("Noclip Method", "noclipMethod", {"NoCollisionConstraint", "CanCollide"}),
        "NoCollisionConstraint: you only stop colliding with your target (floor and walls stay solid). CanCollide: the chosen parts go through everything while pulling (the old way)."),
    tog("All Parts", "noclipAll"),
    tog("Head", "noclipHead"),
    tog("Torso", "noclipTorso"),
    tog("Root (HRP)", "noclipRoot"),
    tog("Arms", "noclipArms"),
    tog("Legs", "noclipLegs"),
    tog("Accessories", "noclipAccessories"),

    {Type = "SubTab", Title = "Controls"},
    {Type = "Section", Title = "Open Button"},
    desc(sld("Open Button Size", "openBtnSize", 40, 100, 2, px, function() Move.applyFunStyle() end), "The image button that opens and closes this panel."),
    tog("Lock Open Button Pos", "openBtnLocked"),

    {Type = "Section", Title = "Keybinds"},
    keybind("Toggle Panel", "guiKey"),
    keybind("Master", "masterKey", "CTRL + "),
    keybind("Pull", "pullKey"),
    keybind("Cancel Dash", "cancelKey"),
    keybind("Lock-On", "lockKey"),

    {Type = "SubTab", Title = "Debug"},
    {Type = "Section", Title = "Debug"},
    {Type = "Toggle", Title = "Log parts on pull",
        Get = function() return Dbg.on end,
        Set = function(v)
            Dbg.setEnabled(v)
            if v then notify("Debug", "Do a pull, then tap Copy debug log") end
        end},
    {Type = "Button", Title = "Copy debug log", Label = "COPY", Callback = function()
        local text = Dbg.text()
        local clip = setclipboard or toclipboard
        local ok = clip and pcall(clip, text)
        print(text)
        notify("Debug", ok and (#Dbg.log .. " part(s) copied") or "No clipboard here - see the console")
    end},

    {Type = "Section", Title = "Script"},
    {Type = "Button", Title = "Unload Script", Label = "UNLOAD", Confirm = true, Callback = unload},
})

-- Theme / transparencia / blur / escala / isla / notificaciones (pestana integrada de la lib)
win:AddAppearanceTab("Appearance", {Section = "System", Icon = "paintpalette"})

-- ---------------------------------------------------------------------
-- ISLA: halo que late durante el pull + control rapido (presets e interruptores). Se ve al tocar la isla.
-- ---------------------------------------------------------------------
do
    local PRESET_NAMES = {"Suave", "Agresivo", "Legit"} -- claves guardadas: no cambiarlas
    local PRESET_LABELS = {Suave = "Soft", Agresivo = "Aggressive", Legit = "Legit"} -- texto visible (Lang.lua lo traduce)
    -- ajustes que guarda / aplica un preset (solo valores simples)
    local PRESET_KEYS = {
        "mode", "pullSpeed", "pullStrength", "pullDuration", "sync", "brake", "smoothEnd",
        "deceleration", "smooth", "smoothAmount", "flow", "natural", "naturalAmount", "magnetBlend", "magnetSmooth",
        "inertia", "inertiaAmount", "inertiaTime", "maxForceType", "maxForceMult", "instantStop",
        "detectMode", "raycastInterval",
        "strCurve", "strDistIntensity", "strMinSpeed", "strMaxSpeed", "strSpeedMode", "strVel", "strFar", "strNear", "pfGain", "physCurve", "physMaxSpeed", "physArc", "physStick", "physStickAt", "physStickTime", "physEnemyPct", "physCorrect", "physBreak",
    }
    -- de fabrica; si guardas uno (mantener pulsado el chip) se usa tu version
    local FACTORY = {
        Suave = {
            mode = "Strength V1", pullStrength = 35, pullDuration = 0.4, sync = true, brake = false, smoothEnd = true,
            deceleration = true, smooth = true, smoothAmount = 70, flow = 70, natural = true, naturalAmount = 60, magnetBlend = true, magnetSmooth = 45,
            inertia = true, inertiaAmount = 30, inertiaTime = 0.15, maxForceType = "Smooth", maxForceMult = 1, instantStop = true,
            detectMode = "Facing", raycastInterval = 2,
        },
        Agresivo = {
            mode = "Magnetic V1", pullSpeed = 220, pullDuration = 0.22, sync = true, brake = false, smoothEnd = true,
            deceleration = false, smooth = false, smoothAmount = 20, flow = 0, natural = false, naturalAmount = 20, magnetBlend = false, magnetSmooth = 60,
            inertia = false, inertiaAmount = 30, inertiaTime = 0.15, maxForceType = "Aggressive", maxForceMult = 1, instantStop = true,
            detectMode = "Raycast", raycastInterval = 1,
        },
        Legit = {
            mode = "Magnetic V2", pullSpeed = 141, pullDuration = 0.75, sync = true, brake = true, smoothEnd = true,
            deceleration = false, smooth = false, smoothAmount = 50, flow = 40, natural = false, naturalAmount = 40, magnetBlend = false, magnetSmooth = 60,
            inertia = false, inertiaAmount = 30, inertiaTime = 0.15, maxForceType = "Default", maxForceMult = 1, instantStop = true,
            detectMode = "Facing", raycastInterval = 2,
        },
    }
    if type(S.presets) ~= "table" then S.presets = {} end

    local function applyPreset(name)
        local data = (type(S.presets[name]) == "table" and next(S.presets[name]) ~= nil) and S.presets[name] or FACTORY[name]
        if not data then return end
        for _, k in ipairs(PRESET_KEYS) do
            local v = data[k]
            if v ~= nil and typeof(v) == typeof(S[k]) then S[k] = v end
        end
        S.preset = name
        saveSettings()
        refreshAll()
        notify("Preset", PRESET_LABELS[name] .. " applied", {Kind = "success", Duration = 1.6})
    end
    local function savePreset(name)
        local snap = {}
        for _, k in ipairs(PRESET_KEYS) do snap[k] = S[k] end
        S.presets[name] = snap
        S.preset = name
        saveSettings()
        notify("Preset", PRESET_LABELS[name] .. " saved with your current settings", {Kind = "success", Duration = 1.8})
    end

    local function quickToggle(label, key, after)
        return {
            Label = label,
            Get = function() return S[key] end,
            Set = function(v)
                S[key] = v
                playSound(v and "ON" or "OFF")
                if after then after(v) end
                saveSettings()
                refreshAll()
            end,
        }
    end

    if win.SetIslandQuick then -- EgoUI antigua (sin control rapido): la isla sigue abriendo el panel como antes
        local function enemy() return Move.island end -- lo actualiza Title en cada repintado
        local function part(name) local m = enemy() return m and m:FindFirstChild(name) end
        local function distance()
            local root, hrp = getRoot(), part("HumanoidRootPart")
            return root and hrp and (root.Position - hrp.Position).Magnitude or nil
        end
        win:SetIslandQuick({
            Title = function() -- el enemigo mas cercano (jugador o NPC), aunque este fuera de rango
                local m = findClosest(1e6)
                Move.island = m
                if not m then return "No enemy" end
                local plr = Players:GetPlayerFromCharacter(m)
                return plr and plr.DisplayName or m.Name
            end,
            Status = function()
                if not S.enabled then return "Pull: Off", false end
                return Move.pulling and "Pull: Active" or "Pull: Waiting", true
            end,
            Lines = {
                {"Status", function() return Move.pulling and "Pulling" or "Idle" end},
                {"Mode", function() return S.mode end},
            },
            Columns = {
                {Title = "TARGET", Rows = {
                    {"Distance", function() local d = distance() return d and string.format("%.1f", d) or "-" end},
                    {"Health", function()
                        local m = enemy()
                        local hum = m and m:FindFirstChildOfClass("Humanoid")
                        return hum and string.format("%d", math.floor(hum.Health + 0.5)) or "-"
                    end},
                    {"In Range", function() local d = distance() return d and (d <= S.range and "Yes" or "No") or "-" end},
                }},
                {Title = "PULL", Rows = {
                    {"Speed", function() return tostring(string.find(S.mode, "^Strength") and S.pullStrength or S.pullSpeed) end},
                    {"Range", function() return tostring(S.range) end},
                    {"Duration", function() return string.format("%.2fs", S.pullDuration) end},
                }},
            },
            Presets = PRESET_NAMES,
            Labels = PRESET_LABELS,
            Current = function() return S.preset end,
            OnPreset = applyPreset,
            OnPresetSave = savePreset,
            Toggles = {
                quickToggle("Pull", "enabled", function(v) if not v then stopCheck() stopPull(false) end end),
                quickToggle("Auto Block", "autoBlock", function() AutoBlock.sync() end),
                quickToggle("Auto Dash", "autoDash", function() AutoDash.sync() end),
                quickToggle("Impulse", "vImpulse"),
                quickToggle("Sync", "sync"),
                quickToggle("Land On Top", "landOnTop"),
            },
        })
    end
    if win.SetIslandPulse then
        Move.pulse = function(on)
            Move.pulling = on
            win:SetIslandPulse(on)
        end
    end
end

win:Finish() -- ya estan todas las pestanas: coloca las cajas y muestra la ventana
I18N.start()


-- =====================================================================
-- BACKGROUND NPC CACHE + INPUT: arrastre/click del circulo, keybinds
-- (el arrastre de la ventana y de los sliders ya lo maneja NeverloseUI)
-- =====================================================================
task.spawn(function()
    while alive do
        updateNpcCache()
        task.wait(1)
    end
end)

local function ctrlDown()
    return UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
end

track(UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if win:IsListening() then return end -- una fila de keybind esta esperando una tecla
    local name = input.KeyCode.Name

    if name == S.guiKey then
        win:Toggle()
        playSound("CLICK")
        return
    end

    if name == S.masterKey and ctrlDown() then
        S.enabled = not S.enabled
        S.dashCancel = S.enabled
        if not S.enabled then stopCheck() stopPull(false) end
        refreshAll()
        playSound(S.enabled and "ON" or "OFF")
        notify(S.enabled and "Modules Active" or "Modules Suspended", S.enabled and "All systems active" or "All systems on standby")
        return
    end

    if name == S.cancelKey and S.dashCancel then
        dashCancel()
        return
    end

    if name == S.lockKey then
        Move.toggleLock()
        return
    end

    if name == S.pullKey and S.enabled then
        pullAction()
    end
end))

track(player.CharacterAdded:Connect(function(char)
    bindCharacter(char) -- Cosmetics.lua se reaplica solo al reaparecer
end))

-- =====================================================================
-- BOOT
-- =====================================================================
bindCharacter(player.Character or player.CharacterAdded:Wait())
refreshAll()
Cosmetics.sync() -- solo descarga el modulo si Headless o Korblox estaban encendidos
notify("Prismatic Hub", "Loaded and ready", {Kind = "success"})

-- Fonts: auto-load on script start (applies saved/first font, syncs GitHub)
FontsMod.sync() -- solo descarga el modulo si Enable Fonts estaba encendido
Ghost.start()

-- Ping prediction: aplica los ajustes guardados y arranca el motor si está activado
PingPred.setCompFactor(0.7 * (S.pingCompAmount or 100) / 100)
if S.pingComp then PingPred.start() end

-- Auto Block: si estaba activado en la sesion anterior, arranca ahora
task.spawn(AutoBlock.sync)
task.spawn(AutoDash.sync)
task.spawn(AbsoluteSync.sync) -- Absolute Sync: carga al arrancar y avisa "Absolute Sync Loaded"
task.spawn(ClonesMod.sync)    -- Visual Clones: solo se descarga si estaba encendido
task.spawn(HitboxMod.sync)    -- Hitbox: carga al arrancar
task.spawn(Move.physMod.sync) -- Ego Physics: solo baja si es el modo guardado
