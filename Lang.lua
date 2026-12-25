--[[
    Traduce EN VIVO todos los textos de la ventana. Los textos base estan en ingles; si falta una
    traduccion, ese texto se queda en ingles. Para anadir texto: M.ES["English text"] = "Texto en espanol".

    Uso:
        local i18n = Lang.new(screenGui, function() return S.language end, track)
        i18n.start()   -- vigila la ventana
        i18n.apply()   -- tras cambiar de idioma
]]
local M = {API = 1}


M.ES = {
    -- Background Style
    ["Background Style"] = "Estilo de fondo",
    ["Pattern on the glass: Dots, Grid, Diamonds, Stripes or None."] = "Patrón sobre el cristal: Puntos, Cuadrícula, Rombos, Rayas o Ninguno.",
    ["Pattern Strength"] = "Intensidad del patrón",
    ["How visible the pattern is."] = "Qué tan visible es el patrón.",
    ["Dots"] = "Puntos",
    ["Grid"] = "Cuadrícula",
    ["Diamonds"] = "Rombos",
    ["Stripes"] = "Rayas",
    ["None"] = "Ninguno",
    -- Visual Clones
    ["Visual Clones"] = "Clones visuales",
    ["Draws a <b>copy</b> of each nearby enemy at the position your <b>ping</b> predicts. The real player is never moved: it is only hidden on your screen while its clone exists. It uses the Ping Compensation engine (starts by itself)."] = "Dibuja una <b>copia</b> de cada enemigo cercano en la posición que predice tu <b>ping</b>. El jugador real nunca se mueve: solo se oculta en tu pantalla mientras exista su clon. Usa el motor de Ping Compensation (arranca solo).",
    ["Shows where each enemy will be when your action reaches the server. Off = they fade back to their real position."] = "Muestra dónde estará cada enemigo cuando tu acción llegue al servidor. Apagado = vuelven suavemente a su posición real.",
    ["Clone Range"] = "Rango del clon",
    ["Only players closer than this get a clone; the rest look normal (saves performance)."] = "Solo los jugadores más cerca de esto tienen clon; el resto se ve normal (ahorra rendimiento).",
    ["Max Clones"] = "Clones máximos",
    ["At most this many clones at once (the nearest players)."] = "Como máximo tantos clones a la vez (los jugadores más cercanos).",
    ["Enemies Only"] = "Solo enemigos",
    ["Players on your team keep their real look (no clone)."] = "Tus compañeros de equipo se ven normales (sin clon).",
    ["Clone Smooth"] = "Suavizado del clon",
    ["Interpolates each clone's path between snapshots so enemies move smoothly. The delay is compensated with the enemy's speed, so it does not add lag."] = "Interpola el recorrido de cada clon entre muestras para que los enemigos se muevan suave. El retraso se compensa con la velocidad del enemigo, así que no añade lag.",
    ["Smooth Delay"] = "Retraso del suavizado",
    ["How far behind the interpolation buffer renders. More = smoother."] = "Cuánto se retrasa el buffer de interpolación al dibujar. Más = más suave.",
    -- Barra lateral (secciones / pestanas / sub-pestanas)
    ["Gameplay"] = "Juego", ["Extras"] = "Extras", ["System"] = "Sistema",
    ["Combat"] = "Combate", ["Targeting"] = "Objetivo", ["Defense"] = "Defensa", ["Automation"] = "Automático",
    ["Visuals"] = "Visuales", ["Settings"] = "Ajustes", ["Appearance"] = "Apariencia",
    ["Pull"] = "Pull", ["Finish"] = "Final", ["Tuning"] = "Ajuste fino", ["Buttons"] = "Botones",
    ["General"] = "General", ["Noclip"] = "Noclip", ["Controls"] = "Controles", ["Debug"] = "Depuración",
    -- Dash Profile / Auto Dash / isla
    ["Auto Dash"] = "Auto Dash", ["Uppercut Dash"] = "Dash tras uppercut", ["Auto Jump"] = "Auto salto",
    ["When your <b>uppercut</b> animation plays, the dash remote fires by itself after the delay you choose."] = "Cuando suena tu animación de <b>uppercut</b>, el remoto del dash se dispara solo tras el delay que elijas.",
    ["Dashes for you right after an uppercut."] = "Hace dash por ti justo después de un uppercut.",
    ["Dash Delay"] = "Delay del dash", ["Wait after the uppercut is detected. 0 = instant."] = "Espera tras detectar el uppercut. 0 = instantáneo.",
    ["Auto Jump Power"] = "Poder del auto salto", ["How hard the auto jump launches you up. 50 = a normal Roblox jump."] = "Con qué fuerza te lanza hacia arriba el auto salto. 50 = un salto normal de Roblox.",
    ["Dash Cooldown"] = "Cooldown del dash", ["Wait this long before it can dash again. 0 to 7 s."] = "Espera este tiempo antes de poder volver a hacer dash. De 0 a 7 s.",
    ["Also jumps right after an uppercut."] = "También salta justo después de un uppercut.", ["Jump Delay"] = "Delay del salto",
    -- Vertical Impulse
    ["Vertical Impulse"] = "Impulso vertical", ["Impulse Strength"] = "Fuerza del impulso", ["Impulse Lift"] = "Elevación del impulso",
    ["Upward impulses every physics step keep you from sinking during the pull."] = "Impulsos hacia arriba en cada paso de física evitan que te hundas durante el pull.",
    ["How much of the fall each impulse cancels. 100% = you never sink."] = "Cuánta caída cancela cada impulso. 100% = nunca te hundes.",
    ["Holds a slow upward speed during the pull. 0 = just keeps your height."] = "Mantiene una velocidad lenta hacia arriba durante el pull. 0 = solo mantiene tu altura.",
    -- Pull Detection
    ["Pull Detection"] = "Detección del pull", ["Detection Mode"] = "Modo de detección", ["Hit Reach"] = "Alcance del golpe",
    ["Look Ahead"] = "Anticipación", ["Sweep Width"] = "Ancho del barrido", ["Facing mode only."] = "Solo en modo Facing.",
    ["<b>Trajectory</b> predicts the closest point between you and the target. <b>Sweep</b> casts a box along your dash so a fast dash can't skip over them. <b>Facing</b> is the old box in front of you."] = "<b>Trajectory</b> predice el punto más cercano entre tú y el objetivo. <b>Sweep</b> lanza una caja a lo largo de tu dash para que un dash rápido no se lo salte. <b>Facing</b> es la caja de antes delante de ti.",
    ["When the pull starts after the dash. Facing = old behavior."] = "Cuándo arranca el pull tras el dash. Facing = el comportamiento de antes.",
    ["How close the closest point must be to count as a hit."] = "Qué tan cerca debe estar el punto más cercano para contar como golpe.",
    ["Fires this much before the closest point to cover network delay. Also the sweep length."] = "Dispara este tiempo antes del punto más cercano para cubrir el retraso de red. También es el largo del barrido.",
    ["Width of the box cast along your dash."] = "Ancho de la caja lanzada a lo largo de tu dash.",
    -- Absolute Sync / Hitbox
    ["Absolute Sync"] = "Absolute Sync", ["Hitbox"] = "Hitbox",
    ["Scripts"] = "Scripts", ["Script Loader"] = "Cargador de scripts", ["Hubs"] = "Hubs",
    ["Scripts here come from outside this hub and run with your executor's full permissions. <b>Masterstrap V4</b> is your own repo. <b>Ghost Hub</b> is obfuscated, so its code can't be inspected: only load it if you trust the source."] = "Los scripts de aquí vienen de fuera del hub y se ejecutan con todos los permisos de tu executor. <b>Masterstrap V4</b> es tu propio repo. <b>Ghost Hub</b> está ofuscado, así que su código no se puede revisar: cárgalo solo si confías en la fuente.",
    ["Load Ghost Hub"] = "Cargar Ghost Hub", ["Loads the Ghost Hub script (key bypass). It is obfuscated, so its code can't be checked: press LOAD twice within 5 seconds to confirm."] = "Carga el script de Ghost Hub (key bypass). Está ofuscado, así que su código no se puede revisar: pulsa CARGAR dos veces en 5 segundos para confirmar.",
    ["Hitbox Expander"] = "Expansor de hitbox", ["Makes the other players' parts bigger on YOUR screen (client side). Off = everything goes back to how it was. It only works in games that check those parts on your side."] = "Agranda las partes de los demás jugadores EN TU PANTALLA (solo de tu lado). Apagado = todo vuelve a como estaba. Solo funciona en juegos que revisan esas partes de tu lado.",
    ["Size"] = "Tamaño", ["Width and depth of the expanded parts."] = "Ancho y fondo de las partes agrandadas.",
    ["Height"] = "Alto", ["Height of the expanded parts."] = "Alto de las partes agrandadas.",
    ["Transparency"] = "Transparencia", ["100% = invisible. Lower it to see the hitbox."] = "100% = invisible. Bájala para ver la hitbox.",
    ["Color"] = "Color", ["White"] = "Blanco", ["Red"] = "Rojo", ["Green"] = "Verde", ["Blue"] = "Azul", ["Purple"] = "Morado", ["Yellow"] = "Amarillo",
    ["Material"] = "Material", ["Plastic"] = "Plástico", ["Neon"] = "Neón", ["ForceField"] = "Campo de fuerza",
    ["Parts"] = "Partes", ["HumanoidRootPart"] = "HumanoidRootPart", ["Which parts get expanded. HumanoidRootPart is the usual one; Head and Torso make the visible body bigger if Transparency is low."] = "Qué partes se agrandan. HumanoidRootPart es la habitual; Cabeza y Torso agrandan el cuerpo visible si la transparencia es baja.",
    ["Can Collide"] = "Colisiona", ["Off = the big box doesn't push you or block you (recommended)."] = "Apagado = la caja grande no te empuja ni te bloquea (recomendado).",
    ["Skip Teammates"] = "Saltar compañeros", ["Players on your team keep their normal size."] = "Los jugadores de tu equipo conservan su tamaño normal.",
    ["Skip Dead"] = "Saltar muertos", ["Dead players keep their normal size."] = "Los jugadores muertos conservan su tamaño normal.",
    ["Max Distance"] = "Distancia máxima", ["Unlimited"] = "Sin límite", ["Only players closer than this get expanded; the rest stay normal. 0 = unlimited."] = "Solo se agranda a los jugadores más cerca que esto; el resto queda normal. 0 = sin límite.",
    ["Update Every"] = "Actualizar cada", ["every frame"] = "cada frame", ["How often it re-applies the size. Higher = lighter on the game, but a respawned player stays normal a bit longer."] = "Cada cuánto vuelve a aplicar el tamaño. Más alto = más ligero para el juego, pero un jugador que reaparece tarda un poco más en agrandarse.",
    ["Moves your character a little ahead of your real position based on your <b>ping</b> and your speed, and stops it at walls."] = "Mueve tu personaje un poco por delante de tu posición real según tu <b>ping</b> y tu velocidad, y lo frena en las paredes.",
    ["Loads on start. Turn it off to remove the lead completely."] = "Carga al iniciar. Apágalo para quitar el adelanto por completo.",
    ["Sync Horizontal"] = "Sync horizontal", ["How far ahead you are moved sideways. 1 = your ping."] = "Cuánto te adelanta hacia los lados. 1 = tu ping.",
    ["Sync Vertical"] = "Sync vertical", ["Same, for jumping and falling."] = "Igual, para saltos y caídas.",
    ["Sync Smoothness"] = "Suavizado del sync", ["Low = smoother, high = reacts faster."] = "Bajo = más suave, alto = reacciona más rápido.",
    ["Invisible colliders on the other players (client side). Loads on start."] = "Colliders invisibles en los demás jugadores (solo en tu cliente). Carga al iniciar.",
    ["Dash Profile"] = "Perfil de dash",
    ["Copies a real dash: instant launch, speed decays smoothly, short brake at the end. Peak = Pull Speed (141 in the capture), ends at Pull Duration (0.75 s = full dash). Replaces Deceleration, Smooth, Natural Pull and Magnet Blend while ON."] = "Copia un dash real: arranque instantáneo, la velocidad baja suave y un frenazo corto al final. Pico = Pull Speed (141 en la captura), termina en Pull Duration (0.75 s = dash completo). Reemplaza Deceleration, Smooth, Natural Pull y Magnet Blend mientras está ON.",
    ["Dash Launch"] = "Arranque del dash", ["Time to reach peak speed. The captured dash took ~40 ms."] = "Tiempo hasta la velocidad pico. El dash capturado tardó ~40 ms.",
    ["Dash Decay"] = "Caída del dash", ["How fast the speed falls after the peak. Higher = loses speed sooner. Captured dash: 3.06."] = "Qué tan rápido baja la velocidad tras el pico. Más alto = pierde velocidad antes. Dash capturado: 3.06.",
    ["Dash Start Speed"] = "Velocidad inicial del dash", ["Speed you launch with, as % of the peak. The captured dash already starts at 27-47%. 0 = from standstill."] = "Velocidad con la que arrancas, en % del pico. El dash capturado ya arranca al 27-47%. 0 = desde parado.",
    ["Dash Peak Hold"] = "Mantener pico del dash", ["How long it stays at peak speed before it starts to fall. Captured dash: ~10 ms."] = "Cuánto se queda en la velocidad pico antes de empezar a bajar. Dash capturado: ~10 ms.",
    ["Dash Stepped Decay"] = "Caída del dash en escalones", ["Speed falls in small steps, one per game tick, like the real dash (x0.95 every 1/60 s). Off = smooth fall."] = "La velocidad baja en escalones pequeños, uno por tick del juego, como el dash real (x0.95 cada 1/60 s). Apagado = caída suave.",
    ["Dash Tick Rate"] = "Ticks del dash", ["How many steps per second when Stepped Decay is on. The game uses 60."] = "Cuántos escalones por segundo con la caída en escalones. El juego usa 60.",
    ["Dash Brake Curve"] = "Curva del freno del dash", ["Shape of the final brake. 1 = straight line, 2 = like the real dash, 3 = long soft tail."] = "Forma del frenazo final. 1 = recta, 2 = como el dash real, 3 = cola larga y suave.",
    ["Dash Power"] = "Potencia del dash", ["Scales the whole curve. 100% = the peak is exactly Pull Speed."] = "Escala toda la curva. 100% = el pico es exactamente Pull Speed.",
    ["Captured Dash"] = "Dash capturado", ["Sets every Dash Profile slider to the values measured in the log (141 studs/s peak, 0.75 s)."] = "Pone todos los ajustes de Dash Profile en los valores medidos en el log (pico 141 studs/s, 0.75 s).", ["APPLY"] = "APLICAR",
    ["Dash Brake"] = "Freno del dash", ["Hard brake right at the end of the pull. 0 = off."] = "Frenazo justo al final del pull. 0 = apagado.",
    ["Presets"] = "Presets", ["Hold to save"] = "Mantén para guardar", ["Quick toggles"] = "Interruptores rápidos", ["Open panel"] = "Abrir panel",
    -- Fun (Headless / Korblox + boton Dash Cancel) y boton de abrir la UI
    ["Fun"] = "Diversión", ["Dash Cancel Button"] = "Botón de cancelar dash",
    ["Floating button on screen. Tap it to cancel your dash. Drag it to move it."] = "Botón flotante en pantalla. Tócalo para cancelar tu dash. Arrástralo para moverlo.",
    ["Dash Cancel Mode"] = "Modo de cancelar dash", ["Normal"] = "Normal", ["Velocity 0"] = "Velocidad 0", ["Both"] = "Ambos",
    ["Normal = stops the pull and kills the dash. Velocity 0 = sets your speed to 0 using the same Zero Velocity Mode as the pull (Horizontal / Vertical / Angular). Both = Normal + Velocity 0."] = "Normal = detiene el pull y mata el dash. Velocidad 0 = pone tu velocidad a 0 con el mismo Zero Velocity Mode del pull (Horizontal / Vertical / Angular). Ambos = Normal + Velocidad 0.",
    ["Lock Dash Cancel Pos"] = "Fijar posición de cancelar dash", ["Dash Cancel Size"] = "Tamaño de cancelar dash",
    ["Dash Cancel Roundness"] = "Redondez de cancelar dash", ["Dash Cancel Transparency"] = "Transparencia de cancelar dash",
    ["Only the button background. The border stays the same."] = "Solo el fondo del botón. El borde no cambia.",
    ["DASH\nCANCEL"] = "CANCELAR\nDASH",
    ["Open Button"] = "Botón de abrir", ["Open Button Size"] = "Tamaño del botón de abrir",
    ["The image button that opens and closes this panel."] = "El botón con imagen que abre y cierra este panel.",
    ["Lock Open Button Pos"] = "Fijar posición del botón de abrir",
    -- pestanas
    ["Main"] = "Principal", ["Visuals"] = "Visuales", ["Settings"] = "Ajustes", ["Appearance"] = "Apariencia",
    -- secciones
    ["Control"] = "Control", ["Aiming"] = "Puntería", ["Ping Compensation"] = "Compensación de ping",
    ["Motion"] = "Movimiento",
["Platform"] = "Plataforma", ["End of Pull"] = "Final del pull",
["Tuning"] = "Ajustes finos", ["Detection Window"] = "Ventana de detección",
    ["Manual Pull"] = "Pull manual", ["Display"] = "Pantalla", ["Avatar (client-side)"] = "Avatar (solo en tu cliente)",
    ["Fonts"] = "Fuentes", ["Feedback"] = "Sonido", ["Noclip Parts"] = "Partes del noclip", ["Noclip Method"] = "Método de noclip",
    ["NoCollisionConstraint: you only stop colliding with your target (floor and walls stay solid). CanCollide: the chosen parts go through everything while pulling (the old way)."] = "NoCollisionConstraint: solo dejas de chocar con tu objetivo (el suelo y las paredes siguen sólidos). CanCollide: las partes elegidas atraviesan todo mientras haces pull (la forma antigua).",
    ["Keybinds"] = "Atajos de teclado", ["Debug"] = "Depuración", ["Language"] = "Idioma",
    -- Magnetic V7 / Sync
    ["Sync"] = "Sync", ["Sync ON"] = "Sync ON", ["Sync OFF"] = "Sync OFF",
    ["Magnetic V7 only. ON = locked to the dash clock: your dash speed is read from the dash curve at the moment of the pull and the decay steps follow the dash ticks. OFF = uses the speed you have at the pull and counts its own steps from there."] = "Solo Magnetic V7. ON = atado al reloj del dash: la velocidad de tu dash se lee de la curva del dash en el instante del pull y los escalones siguen los ticks del dash. OFF = usa la velocidad que llevas en el pull y cuenta sus propios escalones desde ahí.",
    -- Main
    ["Dash Cancel"] = "Cancelar dash", ["Mode"] = "Modo",
    ["Magnetic V1"] = "Magnético V1", ["Magnetic V2"] = "Magnético V2", ["Magnetic V3"] = "Magnético V3", ["Magnetic V4"] = "Magnético V4", ["Magnetic V5"] = "Magnético V5", ["Magnetic V6"] = "Magnético V6", ["Magnetic V7"] = "Magnético V7",
    ["V1 = AssemblyLinearVelocity each frame (direct). V2 = LinearVelocity (firmer). V3 = VectorForce (a force instead of a fixed velocity: softer on the Humanoid). V4 = SpringConstraint (a spring drags you after an invisible anchor: weight and a little bounce). V5 = LineForce (a magnet-like force along a line: you can drift sideways). V6 = RopeConstraint (a winch reels you in on a rope tied to the target, like a hook). V7 = the dash's own curve: keeps your dash speed, points it at the target and adds Pull Speed on top, then brakes with the dash's stepped decay (no Dash Profile). See Settings > Sync."] = "V1 = AssemblyLinearVelocity en cada frame (directo). V2 = LinearVelocity (más firme). V3 = VectorForce (una fuerza en vez de velocidad fija: pisa menos al Humanoid). V4 = SpringConstraint (un resorte te arrastra tras un ancla invisible: peso y un poco de rebote). V5 = LineForce (fuerza tipo imán a lo largo de una línea: puedes derivar de lado). V6 = RopeConstraint (un cabrestante te iza por una cuerda atada al objetivo, como un gancho). V7 = la curva del propio dash: conserva la velocidad de tu dash, la apunta al objetivo y le suma Pull Speed, y frena con el stepped decay del dash (sin Dash Profile). Mira Ajustes > Sync.",
    ["V4 Stiffness"] = "Rigidez V4", ["Magnetic V4 only. How hard the spring pulls. Higher = follows the anchor tightly, lower = loose and lagging."] = "Solo Magnetic V4. Cuánto tira el resorte. Más alto = te pega al ancla, más bajo = flojo y con retraso.",
    ["V4 Damping"] = "Amortiguación V4", ["Magnetic V4 only. 100% = no bounce. Below that you overshoot a little and settle; above it the spring is slow and heavy."] = "Solo Magnetic V4. 100% = sin rebote. Por debajo te pasas un poco y te asientas; por encima el resorte es lento y pesado.",
    ["V5 Responsiveness"] = "Respuesta V5", ["Magnetic V5 only. How fast the line force matches the target speed. Higher = snappier, lower = softer."] = "Solo Magnetic V5. En cuánto tiempo la fuerza iguala la velocidad objetivo. Más alto = más seco, más bajo = más suave.",
    ["V5 Side Grip"] = "Agarre lateral V5", ["Magnetic V5 only. How much of your sideways drift the force cancels. 0% = pure magnet pull (you keep drifting), 100% = locked onto the line."] = "Solo Magnetic V5. Cuánto del desvío lateral corrige la fuerza. 0% = imán puro (sigues derivando), 100% = clavado a la línea.",
    ["V6 Winch Force"] = "Fuerza del cabrestante V6", ["Magnetic V6 only. Strongest pull the winch can give, as acceleration. Higher = the rope reels you in even through resistance."] = "Solo Magnetic V6. La mayor fuerza del cabrestante, como aceleración. Más alto = la cuerda te iza incluso con resistencia.",
    ["V6 Show Rope"] = "Mostrar cuerda V6", ["Magnetic V6 only. Draws the rope between you and the target (only you see it)."] = "Solo Magnetic V6. Dibuja la cuerda entre tú y el objetivo (solo la ves tú).",
    ["Natural Pull"] = "Pull natural", ["Speeds up and brakes smoothly, curving in instead of a straight dash. Off = raw pull."] = "Acelera y frena suave, entrando en curva en vez de un dash recto. Apagado = pull directo.",
    ["Natural Amount"] = "Intensidad natural", ["Softer start and landing. Higher = a bit slower pull."] = "Arranque y llegada más suaves. Más alto = pull un poco más lento.",
    ["Target"] = "Objetivo", ["Head"] = "Cabeza",
["Predict Target"] = "Predecir objetivo",
    ["Line of Sight"] = "Línea de visión", ["Ping Comp Amount"] = "Fuerza comp. de ping",
    ["Deceleration"] = "Deceleración", ["Smooth"] = "Suavizado", ["Smooth Intensity"] = "Intensidad del suavizado",
    ["Curve"] = "Curva", ["Linear"] = "Lineal",
    ["Shape of the launch and braking (needs Smooth ON)."] = "Forma del arranque y frenado (requiere Suavizado).",
    ["<b>Linear</b>: no smoothing, speed changes at a constant rate."] = "<b>Lineal</b>: sin suavizado, la velocidad cambia a ritmo constante.",
    ["<b>In</b>: slow start and early braking. Very gentle arrival, but a bit later."] = "<b>In</b>: arranque lento y frenado temprano. Llegas muy suave, pero un poco más tarde.",
    ["<b>Out</b>: sharp start and late braking. You arrive fast and brake almost at the end."] = "<b>Out</b>: arranque seco y frenado tardío. Llegas rápido y frenas casi al final.",
    ["<b>In-Out</b>: smooth leaving and arriving (the classic one, smoothstep)."] = "<b>In-Out</b>: suave al salir y al llegar (la de siempre, smoothstep).",
    ["<b>Expo</b>: explosive start and a hard stop at the end. The most aggressive."] = "<b>Expo</b>: arranque explosivo y frenazo seco al final. La más agresiva.",






["Platform -Y"] = "Plataforma -Y",
    ["Instant Stop"] = "Parada instantánea", ["Inertia"] = "Inercia", ["Inertia Strength"] = "Fuerza de inercia",
    ["Inertia Time"] = "Tiempo de inercia",



    ["Max Range"] = "Rango máximo", ["Pull Speed"] = "Velocidad del pull", ["Pull Duration"] = "Duración del pull",
    ["Noclip Extra Time"] = "Tiempo extra de noclip", ["Height Clearance"] = "Altura sobre el objetivo",
    ["Window Start"] = "Inicio de ventana", ["Window End"] = "Fin de ventana",
    ["Stick Distance"] = "Distancia de enganche", ["Check Length"] = "Largo de detección", ["Check Width"] = "Ancho de detección",
    -- Visuals
    ["Lock Pull Pos"] = "Fijar posición del pull", ["Pull Size"] = "Tamaño del pull",
    ["Button Transparency"] = "Transparencia del botón", ["Roundness"] = "Redondez", ["FPS Boost"] = "Más FPS",
    ["Load V4"] = "Cargar V4", ["Copies the FFlags and loads the V4 loader."] = "Copia las FFlags y carga el loader V4.",
    ["LOAD"] = "CARGAR", ["Headless"] = "Sin cabeza", ["Enable Fonts"] = "Activar fuentes",
    ["Font Size"] = "Tamaño de fuente", ["Restart Font"] = "Reiniciar fuente", ["RESTART"] = "REINICIAR",
    ["Default Font"] = "Fuente por defecto", ["DEFAULT"] = "DEFECTO",
    -- Settings
    ["Interface language."] = "Idioma de la interfaz.", ["Sound"] = "Sonido", ["Cybernetic"] = "Cibernético",
    ["Silent"] = "Silencio", ["All Parts"] = "Todo el cuerpo", ["Root (HRP)"] = "Raíz (HRP)", ["Arms"] = "Brazos",
    ["Legs"] = "Piernas", ["Accessories"] = "Accesorios", ["Toggle Panel"] = "Mostrar/ocultar panel",
    ["Master"] = "Interruptor general", ["Cancel Dash"] = "Cancelar dash",
    ["Log parts on pull"] = "Registrar partes al pull", ["Copy debug log"] = "Copiar registro", ["COPY"] = "COPIAR",
    ["Script"] = "Script", ["Unload Script"] = "Descargar script", ["UNLOAD"] = "DESCARGAR",
    -- estado / avisos
    ["ACTIVE"] = "ACTIVO", ["STANDBY"] = "EN ESPERA", ["READY"] = "LISTO", ["RUN"] = "EJECUTAR",
    ["CONFIRM?"] = "¿CONFIRMAR?", ["PRESS A KEY"] = "PULSA UNA TECLA",
    ["Loaded and ready"] = "Cargado y listo", ["Pull module active"] = "Módulo de pull activo",
    ["Pull module standby"] = "Módulo de pull en espera",
["Ping Comp"] = "Comp. de ping",
    ["Simplifying graphics"] = "Simplificando gráficos", ["Restoring graphics"] = "Restaurando gráficos",
    ["Already loading..."] = "Ya se está cargando...", ["Already loaded - FFlags copied"] = "Ya cargado - FFlags copiadas",
    ["Already loaded (no clipboard here)"] = "Ya cargado (sin portapapeles aquí)",
    ["FFlags copied - loading V4..."] = "FFlags copiadas - cargando V4...",
    ["Loading V4 (no clipboard here)..."] = "Cargando V4 (sin portapapeles aquí)...",
    ["Download failed - check your connection"] = "Falló la descarga - revisa tu conexión",
    ["Loaded"] = "Cargado", ["No fonts available yet"] = "Aún no hay fuentes disponibles",
    ["Default font restored"] = "Fuente por defecto restaurada",
    ["Do a pull, then tap Copy debug log"] = "Haz un pull y toca Copiar registro",
    ["No clipboard here - see the console"] = "Sin portapapeles aquí - mira la consola",
    ["Modules Active"] = "Módulos activos", ["Modules Suspended"] = "Módulos suspendidos",
    ["All systems active"] = "Todos los sistemas activos", ["All systems on standby"] = "Todos los sistemas en espera",
    ["Language changed"] = "Idioma cambiado",
    -- motor de fuentes
    ["Connecting to GitHub..."] = "Conectando con GitHub...", ["Loading fonts..."] = "Cargando fuentes...",
    ["Your executor has no file support"] = "Tu executor no soporta archivos",
    -- Apariencia (pestana integrada de la libreria)
    ["Look"] = "Aspecto", ["Theme"] = "Tema", ["Pick an accent and glass tint."] = "Elige el acento y el tinte del cristal.",
    ["Glass Transparency"] = "Transparencia del cristal", ["Background Blur"] = "Desenfoque de fondo",
    ["Frosts the world behind the window."] = "Empaña el mundo tras la ventana.", ["Blur Amount"] = "Cantidad de desenfoque",
    ["UI Scale"] = "Escala de la interfaz", ["Corner Roundness"] = "Redondez de esquinas", ["Animations"] = "Animaciones",
    ["Off = instant, no motion at all."] = "Apagado = instantáneo, sin movimiento.",
    ["Liquid Glass Motion"] = "Cristal líquido", ["Drifting light and a shimmering edge."] = "Luz a la deriva y borde brillante.",
    ["Notifications"] = "Notificaciones", ["Show notices for events."] = "Muestra avisos de eventos.",
    ["Dynamic Island"] = "Isla dinámica", ["Notices on a top pill. Off = bottom toasts."] = "Avisos en una píldora arriba.",
    ["Maintenance"] = "Mantenimiento", ["Reset Appearance"] = "Restablecer apariencia",
    ["Restores the look to default."] = "Devuelve el aspecto por defecto.", ["RESET"] = "RESTABLECER",
    ["Reset to defaults"] = "Valores restablecidos",
    -- Smooth / Blend Affects, Max Force, Cancel Distance









    -- Max Force / Zero Velocity On Snap
    ["Max Force"] = "Fuerza máxima", ["Max Force Multiplier"] = "Multiplicador de fuerza máxima",
    ["Smooth"] = "Suave", ["Default"] = "Por defecto", ["Aggressive"] = "Agresivo", ["Extreme"] = "Extremo", ["Infinite"] = "Infinito", ["Dash"] = "Dash",
    ["Force limit of the pull constraint on X, Y and Z (Magnetic V2 / V7). Smooth 1e5, Default 1e6, Aggressive 1e7, Extreme 1e8, Infinite = no limit, Dash = the game's own dash limit. Y holds your height and lets go while you rise (jumps)."] = "Límite de fuerza del constraint del pull en X, Y y Z (Magnetic V2 / V7). Suave 1e5, Por defecto 1e6, Agresivo 1e7, Extremo 1e8, Infinito = sin límite, Dash = el límite del propio dash del juego. La Y sostiene tu altura y se suelta mientras subes (saltos).",
    ["Y Debug Log"] = "Registro de Y", ["Records height, vertical speed and Humanoid state every frame of each pull (saved to PrismaticHub_Y_log.txt)."] = "Anota altura, velocidad vertical y estado del Humanoid en cada frame de cada pull (se guarda en PrismaticHub_Y_log.txt).",
    ["Copy Y Log"] = "Copiar registro de Y", ["Copies the log of the last pull to the clipboard."] = "Copia al portapapeles el registro del último pull.",
    ["Multiplies the Max Force type. Default x2 = 2e6. Infinite ignores it."] = "Multiplica el tipo de fuerza máxima. Por defecto x2 = 2e6. Infinito lo ignora.",
    ["Vertical"] = "Vertical",
    ["What the snap zeroes. Pick any: Horizontal = X/Z, Vertical = Y, Angular = spin."] = "Qué pone a 0 el snap. Elige varios: Horizontal = X/Z, Vertical = Y, Angular = giro.",
    ["Where you aim. Pick several to aim at their midpoint. Neck = where head meets torso."] = "Dónde apuntas. Elige varios para apuntar a su punto medio. Cuello = donde la cabeza se une al torso.",
    ["Zero Velocity On Snap"] = "Velocidad 0 al hacer snap", ["Snap in range: stop dead. Else: kill dash."] = "Snap en rango: frena todo. Si no: quita el dash.",
    ["Zero Velocity Mode"] = "Modo de velocidad 0", ["What the snap zeroes. All = linear + angular. Horizontal = X/Z only. Angular = spin only."] = "Qué pone a 0 el snap. All = lineal + angular. Horizontal = solo X/Z. Angular = solo giro.",
    ["All"] = "Todo", ["Horizontal"] = "Horizontal", ["Angular"] = "Angular",
    ["Off"] = "Apagado",
    ["Snap Range"] = "Rango del snap", ["Distance to the target where the snap (and zero velocity) kicks in."] = "Distancia al objetivo donde actúa el snap (y la velocidad 0).",
    -- Flow
    ["Flow Intensity"] = "Intensidad de fluidez", ["Natural curves + soft start. 0% = off."] = "Curvas naturales + arranque suave. 0% = apagado.",
    -- Auto Block
    ["Reads enemy attack animations and holds your block key (F) at the right moment.."] = "Lee las animaciones de ataque del enemigo y mantiene tu tecla de bloqueo (F) en el momento justo..",
    ["Blocks incoming attacks for you (key F)."] = "Bloquea los ataques por ti (tecla F).",
    ["What to Block"] = "Qué bloquear", ["Consecutive Punches"] = "Golpes consecutivos",
    ["Lethal Whirlwind Stream"] = "Torbellino letal", ["Binding Cloth"] = "Tela vinculante",
    ["Only Block If Facing Me"] = "Bloquear solo si me miran", ["Ignores attacks that can't reach you."] = "Ignora ataques que no pueden alcanzarte.",
    ["Auto M1 After Block"] = "M1 automático tras bloquear", ["Counter-attacks right after a block."] = "Contraataca justo tras bloquear.",
    ["Auto Rotate"] = "Auto rotación", ["Auto Rotate to Target"] = "Rotar hacia el objetivo", ["Turns you toward the attacker."] = "Te gira hacia el atacante.",
    ["Rotate Method"] = "Método de rotación", ["BodyGyro turns you. Camera turns the camera."] = "BodyGyro te gira. Camera gira la cámara.",
    ["Network"] = "Red", ["Network Flags"] = "Flags de red", ["Faster physics sending while Auto Block is on."] = "Envío de físicas más rápido con Auto Block activo.",
    ["Auto Block ON"] = "Auto Block activado", ["Auto Block OFF"] = "Auto Block desactivado",
    ["Could not load the Auto Block module"] = "No se pudo cargar el módulo de Auto Block",
    -- Frog Jump / Lock-On



    ["Jump again in mid-air right after a pull."] = "Salta de nuevo en el aire justo después del pull.",
    ["Jump Window"] = "Ventana de salto", ["How long after the pull you can frog jump."] = "Cuánto tiempo tras el pull puedes saltar.",
    ["Extra Jumps"] = "Saltos extra", ["Mid-air jumps allowed inside the window."] = "Saltos en el aire permitidos en la ventana.",
    ["Jump Power"] = "Fuerza del salto", ["Strength of each frog jump."] = "Fuerza de cada salto.",
    ["After-Dash Lock-On"] = "Lock-On tras el dash",
    ["Lock-on only turns your <b>character</b> to face the target. Your camera is never moved, rotated or changed."] = "El lock-on solo gira a tu <b>personaje</b> hacia el objetivo. Tu cámara nunca se mueve, rota ni cambia.",
    ["Lock On After Dash"] = "Lock tras el dash", ["Faces them once the pull finishes."] = "Los mira cuando termina el pull.",
    ["Activation Delay"] = "Retraso de activación", ["Wait this long after the pull ends."] = "Espera este tiempo tras terminar el pull.",
    ["Turn Speed"] = "Velocidad de giro", ["Higher snaps around faster. Max = instant."] = "Más = gira más rápido. Máx = instantáneo.",
    ["Break Range"] = "Rango de ruptura", ["Lock drops if they get farther than this."] = "El lock se suelta si se alejan más que esto.",
    ["Release On Move"] = "Soltar al moverte", ["Walking releases the lock early."] = "Caminar suelta el lock antes.",
    ["Lock Button"] = "Botón Lock", ["Floating button to lock / unlock."] = "Botón flotante para fijar / soltar el lock.",
    ["Lock Button Pos"] = "Fijar posición del botón Lock", ["Lock Button Size"] = "Tamaño del botón Lock",
    ["Lock released"] = "Lock soltado", ["No target in range"] = "Sin objetivo en rango",




    ["Instant"] = "Instantáneo",
    -- Target (Head / Neck / Torso) y Magnet Blend
    ["Neck"] = "Cuello", ["Torso"] = "Torso",
    ["Magnet"] = "Imán",
    -- presets de la isla
    ["Soft"] = "Suave", ["Aggressive"] = "Agresivo", ["Legit"] = "Legítimo",
    ["Where you aim. Neck = where head meets torso."] = "Dónde apuntas. Cuello = donde la cabeza se une al torso.",
    ["Magnet Blend"] = "Mezcla magnética",
    ["Eases your speed into the pull. Off = raw speed."] = "Suaviza tu velocidad hacia el pull. Apagado = directa.",
    ["Blend Strength"] = "Fuerza de mezcla",
    ["How fast your speed follows the pull."] = "Qué tan rápido tu velocidad sigue al pull.",
    ["Pull Damping"] = "Amortiguación del pull",
    ["Speed kept after blending. 100% = none."] = "Velocidad que se conserva. 100% = sin amortiguar.",

    -- Rebuild de pulls (beta33): Magnetic V1 / V2 / Strength V1, IK, Sync, Raycast
    ["Strength V1"] = "Fuerza V1", ["Pull Strength"] = "Fuerza del pull",
    ["Distance Intensity"] = "Intensidad por distancia", ["How much the distance changes the speed. 0% = constant (like Strength V1). 100% = from the slowest limit to double the Pull Strength. V2: faster when far. V3: faster when close."] = "Cuánto cambia la velocidad según la distancia. 0% = constante (como Strength V1). 100% = desde el límite más lento hasta el doble del Pull Strength. V2: más rápido si está lejos. V3: más rápido si está cerca.",
    ["Min Speed"] = "Velocidad mínima", ["Slowest the pull can go, so it never crawls."] = "Lo más lento que puede ir el pull, para que nunca se arrastre.",
    ["Max Speed"] = "Velocidad máxima", ["Fastest the pull can go, so it never gets too violent. V3 needs enough Pull Duration or Pull Strength to arrive."] = "Lo más rápido que puede ir el pull, para que nunca sea demasiado brusco. V3 necesita suficiente Pull Duration o Pull Strength para llegar.",
    ["<b>IK</b> solves, every frame and in closed form, the direction that lands you on the target's predicted position, turns it with slerp at a limited rate and never lets your speed go past the distance that is left. <b>Braking</b> (off by default) adds the dash's stepped decay: x0.95 every 1/60 s."] = "<b>IK</b> resuelve, en cada frame y en forma cerrada, la dirección que te deja sobre la posición predicha del objetivo, la gira con slerp a un ritmo limitado y nunca deja que tu velocidad pase de la distancia que queda. <b>Braking</b> (apagado por defecto) añade el stepped decay del dash: x0.95 cada 1/60 s.",
    ["<b>AssemblyLinearVelocity</b> written every frame, at <b>Pull Speed</b>. Direction by IK."] = "<b>AssemblyLinearVelocity</b> escrita en cada frame, a <b>Pull Speed</b>. Dirección por IK.",
    ["Speed of the pull in studs/s. Used by Magnetic V1 and V2."] = "Velocidad del pull en studs/s. La usan Magnetic V1 y V2.",
    ["A <b>LinearVelocity</b> constraint (firmer than V1), at <b>Pull Speed</b>. Direction by IK."] = "Un constraint <b>LinearVelocity</b> (más firme que V1), a <b>Pull Speed</b>. Dirección por IK.",
    ["<b>Ego Dash Hub</b> pull: its own speed, <b>Pull Strength</b>, written in AssemblyLinearVelocity (X/Z, Y stays free). Direction by IK."] = "Pull de <b>Ego Dash Hub</b>: velocidad propia, <b>Pull Strength</b>, escrita en AssemblyLinearVelocity (X/Z, la Y queda libre). Dirección por IK.",
    ["Smooth End"] = "Final suave", ["Strength modes only. Removes the shake at the end of the pull: the speed eases to zero over the last part of Pull Duration and softens within 1 stud of the target. Off = raw ending."] = "Solo modos Strength. Quita el temblor del final del pull: la velocidad baja suave hasta 0 en la última parte de Pull Duration y se suaviza a menos de 1 stud del objetivo. Apagado = final directo.",
    ["Land Height"] = "Altura de aterrizaje", ["Fine tune of the landing height. It is added to the target like Height Clearance, so detection, aim, snap and velocity 0 all use it, even with Land On Top off. Negative = lower, positive = higher. Default -1.0."] = "Ajuste fino de la altura de aterrizaje. Se suma al objetivo como Height Clearance, así que detección, aim, snap y velocidad 0 lo usan, incluso con Aterrizar encima apagado. Negativo = más bajo, positivo = más alto. Por defecto -1.0.",
    ["Smooth Velocity To 0"] = "Velocidad 0 suave", ["At the end of the pull your speed fades to 0 like Smooth End instead of dropping at once. A fast pull shortens the fade by itself so you don't slide past the target. Instant Stop and Inertia keep their own ending."] = "Al terminar el pull tu velocidad baja a 0 poco a poco, como Smooth End, en vez de caer de golpe. Un pull rápido acorta la bajada solo para que no te pases del objetivo. Instant Stop e Inertia conservan su propio final.",
    ["Smooth Zero Intensity"] = "Intensidad de la bajada", ["Longer fade and a little more slide allowed after the snap. 0% = very short, 100% = up to 0.3 s."] = "Bajada más larga y un poco más de deslizamiento permitido tras el snap. 0% = muy corta, 100% = hasta 0.3 s.",
    ["Pivot Editor 3D"] = "Editor de pivot 3D", ["Choose where the pivot puts you: body, grid and a circle you move in 3D."] = "Elige dónde te deja el pivot: cuerpo, cuadrícula y un círculo que mueves en 3D.",
    ["Fixed Goal"] = "Meta fija", ["Strength modes only. Ego Dash Hub style: the point you are pulled to is fixed when the pull starts (no chasing, no IK lead). Off = it follows the target. With no initial teleport, a moving target can end up far from the fixed point."] = "Solo modos Strength. Estilo Ego Dash Hub: el punto al que te tira se fija al empezar el pull (no persigue ni usa el adelanto del IK). Apagado = sigue al objetivo. Sin teleport inicial, un objetivo en movimiento puede acabar lejos del punto fijo.",
    ["Land On Top"] = "Aterrizar encima", ["The pull leaves you ON TOP of the target (Magnetic: 2.5 studs above the torso, Strength: standing on it like Ego Dash Hub) and climbs / drops there while you move in. Off = you end at torso height."] = "El pull te deja ENCIMA del objetivo (Magnetic: 2.5 studs sobre el torso, Strength: de pie sobre él como Ego Dash Hub) y sube / baja hasta ahí mientras avanzas. Apagado = terminas a la altura de su torso.",
    ["Braking"] = "Frenado", ["All three pulls. The dash's stepped decay: the speed drops x0.95 every 1/60 s and ends with the dash's stepped brake, finishing right at Pull Duration. Off = the speed is not braked this way (default). Sync is in Settings > General > Pull."] = "Los tres pulls. El stepped decay del dash: la velocidad baja x0.95 cada 1/60 s y termina con el frenazo escalonado del dash, justo al acabar Pull Duration. Apagado = la velocidad no se frena así (por defecto). Sync está en Ajustes > General > Pull.",
    ["Only matters with Braking ON. ON = the braking steps land on the same ticks as your dash (locked to the dash clock). OFF = the steps are counted from the start of the pull. Applies to every pull mode."] = "Solo importa con Braking ON. ON = los escalones del frenado caen en los mismos ticks que los de tu dash (atado al reloj del dash). OFF = los escalones se cuentan desde que empieza el pull. Vale para todos los modos de pull.",
    ["IK intercept: aims where the target will be when you arrive. Off = aims at where they are now."] = "Intercepción por IK: apunta a donde estará el objetivo cuando llegues. Apagado = apunta a donde está ahora.",
    ["Facing: how far in front of you the box reaches. Raycast: the ray only counts if it hits the enemy within this many studs (1.5 by default)."] = "Facing: hasta dónde llega la caja delante de ti. Raycast: el rayo solo cuenta si toca al enemigo a esta cantidad de studs o menos (1.5 por defecto).",
    ["Facing"] = "Facing", ["Raycast"] = "Raycast", ["Detection"] = "Detección",
    ["When the pull starts after the dash. Facing = the box in front of you. Raycast = a ray along your dash: the pull starts only if it touches the enemy within Check Length (1.5 studs by default)."] = "Cuándo arranca el pull tras el dash. Facing = la caja delante de ti. Raycast = un rayo a lo largo de tu dash: el pull solo arranca si toca al enemigo dentro de Check Length (1.5 studs por defecto).",
    ["Raycast Interval"] = "Intervalo del raycast",
    ["Raycast only. A ray is cast every this many frames. 2 = default, 1 = every frame (most precise, a little more cost)."] = "Solo Raycast. Se lanza un rayo cada tantos frames. 2 = por defecto, 1 = cada frame (más preciso, un poco más de coste).",
    ["Speed Mode"] = "Modo de velocidad",
    ["Intensity"] = "Intensidad",
    ["Near / Far"] = "Cerca / Lejos",
    ["Speed when the pull starts, far from the target. Only with Speed Mode = Near / Far."] = "Velocidad al empezar el pull, lejos del objetivo. Solo con Modo de velocidad = Cerca / Lejos.",
    ["Speed as you reach the target. Only with Speed Mode = Near / Far."] = "Velocidad al llegar al objetivo. Solo con Modo de velocidad = Cerca / Lejos.",
    ["Ego Physics"] = "Física de Ego",
    ["Own 3D physics: each frame covers the share of the <b>remaining</b> distance the curve asks for. Uses <b>Pull Duration</b>; ignores Deceleration, Smooth, Flow, Blend and Natural Pull."] = "Física 3D propia: en cada frame recorre la parte de lo que <b>falta</b> que pide la curva. Usa <b>Pull Duration</b>; ignora Deceleration, Smooth, Flow, Blend y Natural Pull.",
    ["Physics Curve"] = "Curva de la física",
    ["Constant"] = "Constante",
    ["Far Fast = fast start, soft arrival. Constant = same speed. Soft = eases in and out. Near Fast = slow start, hits fast."] = "Rápido lejos = arranque rápido, llegada suave. Constante = misma velocidad. Suave = arranca y frena suave. Rápido cerca = arranque lento, llega con fuerza.",
    ["Physics Max Speed"] = "Velocidad máxima de la física",
    ["Speed limit. If the curve needs more, the pull takes longer instead of being clipped."] = "Tope de velocidad. Si la curva pide más, el pull tarda más en lugar de recortarse.",
    ["Physics Report"] = "Reporte de física",
    ["After each pull: average and maximum error between the command and your real position, and the final distance."] = "Después de cada pull: error medio y máximo entre la orden y tu posición real, y la distancia final.",
    ["Arc Height"] = "Altura del arco",
    ["Jumps in an arc this high on the way. 0 = straight line."] = "Viaja en un arco de esta altura. 0 = línea recta.",
    ["Far Fast = fast start, soft arrival. Constant = same speed. Soft / Sine = ease in and out. Near Fast = slow start, hits fast. Expo = explosive start."] = "Rápido lejos = arranque rápido, llegada suave. Constante = misma velocidad. Suave / Sine = arranca y frena suave. Rápido cerca = arranque lento, llega con fuerza. Expo = arranque explosivo.",
    ["Stick Mode"] = "Modo pegado",
    ["Timed"] = "Por tiempo",
    ["Always"] = "Siempre",
    ["What happens on arrival. Off = the pull ends. Timed = stay with the enemy for Stick Time. Always = until you jump, dash, cancel or get past Break Distance."] = "Qué pasa al llegar. Off = termina el pull. Por tiempo = sigues al enemigo durante Stick Time. Siempre = hasta que saltes, hagas dash, canceles o pases la distancia de ruptura.",
    ["Stick At"] = "Pegarse a",
    ["Distance to the goal where sticking starts."] = "Distancia a la meta en la que empieza a pegarse.",
    ["Enemy Velocity"] = "Velocidad del enemigo",
    ["How much of the enemy's velocity is added to yours while stuck."] = "Cuánta velocidad del enemigo se suma a la tuya estando pegado.",
    ["Stick Correction"] = "Corrección al pegarse",
    ["Pull back toward the goal while stuck. 0% = only velocity is added."] = "Te regresa hacia la meta estando pegado. 0% = solo se suma velocidad.",
    ["Stick Time"] = "Tiempo pegado",
    ["Timed mode only."] = "Solo en modo Por tiempo.",
    ["Break Distance"] = "Distancia de ruptura",
    ["Sticking ends if the enemy gets this far."] = "Deja de pegarse si el enemigo se aleja esto.",
    -- beta44: Strength V1 con Speed Curve + Pivot Intensity
    ["V3 Responsiveness"] = "Respuesta V3", ["Magnetic V3 only. How fast the force matches the target speed. Higher = snappier, lower = softer."] = "Solo Magnetic V3. En cuánto tiempo la fuerza iguala la velocidad objetivo. Más alto = más seco, más bajo = más suave.",
    ["Ego Pivot"] = "Pivot de Ego",
    ["PivotTo onto the target; it always cancels the dash and zeroes your velocity. Pull + Pivot = your selected pull runs first and pivots inside Pivot Range. Pivot Only = no pull: it pivots as soon as Facing detects the target between Window Start and Window End."] = "PivotTo sobre el objetivo; siempre cancela el dash y pone tu velocidad a 0. Pull + Pivot = primero corre el pull que elegiste y hace el pivot dentro del Rango del pivot. Pivot Only = sin pull: hace el pivot en cuanto Facing detecta al objetivo entre Window Start y Window End.",
    ["Pivot Range"] = "Rango del pivot",
    ["Pull + Pivot only. Horizontal distance to the pull goal that triggers the pivot."] = "Solo Pull + Pivot. Distancia horizontal a la meta del pull que activa el pivot.",
    ["Pivot Intensity"] = "Intensidad del pivot",
    ["How much of the way to the pivot point the PivotTo moves you. 100% = exactly onto it."] = "Qué parte del camino hasta el punto del pivot te mueve el PivotTo. 100% = exacto en el punto.",
    ["Magnetic V1 = AssemblyLinearVelocity each frame (direct), at Pull Speed. Magnetic V2 = a LinearVelocity constraint (firmer), at Pull Speed. Strength V1 = Ego Dash Hub style: its own speed, Pull Strength (15-100), with Smooth End; Speed Curve sets how its speed changes with the distance. All aim with IK."] = "Magnetic V1 = AssemblyLinearVelocity cada frame (directo), a Pull Speed. Magnetic V2 = un constraint LinearVelocity (más firme), a Pull Speed. Strength V1 = estilo Ego Dash Hub: velocidad propia, Pull Strength (15-100), con Final suave; la Curva de velocidad define cómo cambia según la distancia. Todos apuntan con IK.",
    ["Force limit of the pull constraint on X, Y and Z (LinearVelocity: Magnetic V2, Pull Force, and Strength V1 if set to it). Smooth 1e5, Default 1e6, Aggressive 1e7, Extreme 1e8, Infinite = no limit, Dash = the game's own dash limit. Y holds your height and lets go while you rise (jumps)."] = "Límite de fuerza del constraint del pull en X, Y y Z (LinearVelocity: Magnetic V2, Pull Force y Strength V1 si lo eliges). Suave 1e5, Por defecto 1e6, Agresivo 1e7, Extremo 1e8, Infinito = sin límite, Dash = el límite del dash del juego. La Y sostiene tu altura y se suelta mientras subes (saltos).",
    ["Strength V1 pull speed in studs/s (15 to 100, steps of 1). Distance Intensity scales it with the distance."] = "Velocidad del pull de Strength V1 en studs/s (de 15 a 100, de 1 en 1). La Intensidad por distancia la escala según la distancia.",
    ["Speed Curve"] = "Curva de velocidad",
    ["Far Fast"] = "Rápido lejos",
    ["Near Fast"] = "Rápido cerca",
    ["Far Fast = fast when the target is far, slow when close. Near Fast = slow when far, fast when close. Only with Speed Mode = Intensity."] = "Rápido lejos = rápido cuando el objetivo está lejos y lento cerca. Rápido cerca = lento lejos y rápido cerca. Solo con Modo de velocidad = Intensidad.",
    ["Intensity = Pull Strength scaled by Distance Intensity, between Min and Max Speed. Near / Far = you set the far and near speed yourself."] = "Intensidad = Pull Strength escalado por la Intensidad por distancia, entre la velocidad mínima y máxima. Cerca / Lejos = tú eliges la velocidad lejos y cerca.",
    ["How much the distance changes the speed. 0% = constant speed, using Deceleration / Smooth."] = "Cuánto cambia la velocidad según la distancia. 0% = velocidad constante, con Deceleration / Smooth.",
    ["Fastest the pull can go, so it never gets too violent."] = "Lo más rápido que puede ir el pull, para que nunca sea demasiado brusco.",
    ["Far Speed"] = "Velocidad lejos",
    ["Near Speed"] = "Velocidad cerca",
    ["Strength Velocity"] = "Velocidad de Strength",
    ["AssemblyLinearVelocity = written every frame, Y stays free. LinearVelocity = constraint (firmer), uses Max Force and holds your height."] = "AssemblyLinearVelocity = se escribe cada frame, la Y queda libre. LinearVelocity = constraint (más firme), usa Max Force y sostiene tu altura.",
    ["Arrive Sharpness"] = "Firmeza al llegar",
    ["A <b>LinearVelocity</b> on X, Y and Z: it never lets go of your height. Uses <b>Pull Speed</b> and <b>Max Force</b>."] = "Un <b>LinearVelocity</b> en X, Y y Z: nunca suelta tu altura. Usa <b>Pull Speed</b> y <b>Max Force</b>.",
    ["Pull Force only. Higher = stays fast longer and brakes harder. Lower = softer arrival, may need more Pull Duration."] = "Solo Pull Force. Más alto = sigue rápido más tiempo y frena más seco. Más bajo = llegada más suave, puede necesitar más Pull Duration.",
    ["Pull: Off"] = "Pull: Apagado",
    ["Pull: Waiting"] = "Pull: Esperando",
    ["Pull: Active"] = "Pull: Activo",
    ["No enemy"] = "Sin enemigo",
    ["Status"] = "Estado",
    ["Idle"] = "Inactivo",
    ["Pulling"] = "Jalando",
    ["TARGET"] = "OBJETIVO",
    ["Distance"] = "Distancia",
    ["Health"] = "Vida",
    ["In Range"] = "En rango",
    ["Yes"] = "Sí",
    ["No"] = "No",
    ["Speed"] = "Velocidad",
    ["Range"] = "Rango",
    ["Duration"] = "Duración",
    ["Impulse"] = "Impulso",
    -- NeverloseUI
    ["OPEN"] = "ABRIR",
    ["DEFAULT"] = "POR DEFECTO",
    ["RESTART"] = "REINICIAR",
    ["UNLOAD"] = "QUITAR",
    ["Accent color of the menu."] = "Color de acento del menú.",
    ["Alphabetical"] = "Alfabético",
    ["Bin is empty"] = "La papelera está vacía",
    ["Clipboard is not available"] = "El portapapeles no está disponible",
    ["Config Created"] = "Configuración creada",
    ["Config Deleted"] = "Configuración eliminada",
    ["Config Duplicated"] = "Configuración duplicada",
    ["Config Loaded"] = "Configuración cargada",
    ["Config Renamed"] = "Configuración renombrada",
    ["Config Restored"] = "Configuración restaurada",
    ["Config Saved"] = "Configuración guardada",
    ["Created new config"] = "Se creó una configuración nueva",
    ["Delete"] = "Eliminar",
    ["Duplicate"] = "Duplicar",
    ["Enabled"] = "Activado",
    ["Hold a preset to save your settings into it"] = "Mantén pulsado para guardar tus ajustes",
    ["Newest First"] = "Más nuevas primero",
    ["No matching functions"] = "No hay funciones que coincidan",
    ["No presets found"] = "No se encontraron presets",
    ["Recently Modified"] = "Modificadas recientemente",
    ["Saved changes to %s"] = "Cambios guardados en %s",
    ["Search"] = "Buscar",
    ["Search functions..."] = "Buscar funciones...",
    ["Select"] = "Seleccionar",
    ["Share"] = "Compartir",
    ["The pill on top of the screen."] = "La píldora de la parte superior de la pantalla.",
    ["Unnamed"] = "Sin nombre",
}

-- textos con numeros o variables: [patron, reemplazo]
M.PATTERNS = {
    {"^(.+) applied$", function(v) return (M.ES[v] or v) .. " aplicado" end},
    {"^(.+) saved with your current settings$", function(v) return (M.ES[v] or v) .. " guardado con tus ajustes actuales" end},
    {"^Movement set to (.+)$", function(v) return "Movimiento: " .. (M.ES[v] or v) end},
    {"^Aiming at (.+)$", function(v) return "Apuntando a: " .. (M.ES[v] or v) end},
    {"^Locked on (.+)$", "Lock en: %1"},
    {"^(%d+) frames?$", "%1 frame(s)"},
    {"^Ping ~(%d+) ms | jitter ~(%d+) ms | lead ~(%d+) ms$", "Ping ~%1 ms | jitter ~%2 ms | adelanto ~%3 ms"},
    {"^Downloading (%d+)/(%d+): (.+)$", "Descargando %1/%2: %3"},
    {"^(%d+) font%(s%) synced %((%d+) failed%)$", "%1 fuente(s) sincronizada(s) (%2 fallida(s))"},
    {"^(%d+) font%(s%) synced$", "%1 fuente(s) sincronizada(s)"},
    {"^Sync failed: (.-) %- using saved fonts$", "Falló la sincronización: %1 - usando fuentes guardadas"},
    {"^Sync failed: (.*)$", "Falló la sincronización: %1"},
    {"^(%d+) part%(s%) copied$", "%1 parte(s) copiada(s)"},
    {"^Could not compile: (.*)$", "No se pudo compilar: %1"},
    {"^Error running V4: (.*)$", "Error al ejecutar V4: %1"},
    {"^(%a+) detection$", function(v) return "Detección " .. v end},
}

-- se traducen aunque el idioma sea English (para que el selector diga siempre "English / Español")
M.ALWAYS = {["Spanish"] = "Español"}

function M.new(gui, getLanguage, track, islandGui)
    local I18N = {}

    -- La libreria escribe los titulos de seccion en MAYUSCULAS: version en mayusculas del diccionario
    -- (string.upper solo cambia ASCII, por eso las vocales con tilde se suben a mano)
    local UPPER_ES = {["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü"}
    local function upperES(s)
        s = string.upper(s)
        for k, v in pairs(UPPER_ES) do s = string.gsub(s, k, v) end
        return s
    end
    I18N.ESU = {}
    for k, v in pairs(M.ES) do I18N.ESU[string.upper(k)] = upperES(v) end

    function I18N.translate(s)
        local always = M.ALWAYS[s]
        if always then return always end
        if getLanguage() ~= "Spanish" then return s end
        local v = M.ES[s] or I18N.ESU[s]
        if v then return v end
        for _, p in ipairs(M.PATTERNS) do
            local r, n = string.gsub(s, p[1], p[2])
            if n > 0 then return r end
        end
        return s
    end

    -- cada TextLabel / TextButton recuerda su texto original (en ingles) y se re-traduce cuando cambia
    local i18nOrig = setmetatable({}, {__mode = "k"})
    local i18nShown = setmetatable({}, {__mode = "k"})
    local i18nWatched = setmetatable({}, {__mode = "k"})

    local function i18nSync(inst)
        local cur = inst.Text
        if cur == "" then return end
        local o = i18nOrig[inst]
        if o == nil or i18nShown[inst] ~= cur then -- primera vez, o la libreria escribio un texto nuevo
            o = cur
            i18nOrig[inst] = o
        end
        local want = I18N.translate(o)
        i18nShown[inst] = want
        if want ~= cur then inst.Text = want end
    end

    local function i18nWatch(inst)
        if i18nWatched[inst] then return end
        if inst:IsA("TextLabel") or inst:IsA("TextButton") then
            i18nWatched[inst] = true
            track(inst:GetPropertyChangedSignal("Text"):Connect(function() i18nSync(inst) end))
            i18nSync(inst)
        end
    end

    -- repasa toda la ventana (al cambiar de idioma)
    function I18N.apply()
        for _, root in ipairs({gui, islandGui}) do
            for _, d in ipairs(root:GetDescendants()) do
                if i18nWatched[d] then
                    i18nSync(d)
                else
                    i18nWatch(d)
                end
            end
        end
    end

    -- arranque: vigila todo lo existente y todo lo que se cree despues (avisos, filas de fuentes...)
    function I18N.start()
        I18N.apply()
        for _, root in ipairs({gui, islandGui}) do
            track(root.DescendantAdded:Connect(i18nWatch))
        end
    end

    return I18N
end

return M
