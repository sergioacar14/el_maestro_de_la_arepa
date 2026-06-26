-- 1. RECETAS Y CONFIGURACIÓN
local imagenesCarrito = {}
local imagenesFondoJuego = {}
local imagenesClientes = {}

local fondoMenu
local fondoOpciones
local fondoRanking
local fondoAyuda
local fondoSobreNosotros

-- Variables para botones de la interfaz en juego
local imgBotonRojo
local imgBotonVerde
local imgBotonBlanco

-- Variables para el sonido y la música
local sonidoHover
local hoverActual = nil
local hoverAnterior = nil

-- [NUEVO] Gestor de música dinámica
local musicaFondo 
local musicaNiveles = {}
local musicaActual = nil 

-- Tablas de caché para optimizar la memoria y evitar bajones de FPS
local cacheImagenes = {}
local cacheSonidos = {}

local recetas = {
    ["De Queso"] = {"arepa", "queso"},
    ["De Chorizo"] = {"arepa", "chorizo"},
    ["De Salchicha"] = {"arepa", "salchicha"},
    ["De Diablito"] = {"arepa", "diablito", "mayonesa"},
    ["Reina Pepiada"] = {"arepa", "pollo", "aguacate"},
    ["De Perico"] = {"arepa", "huevo", "tomate", "cebolla"},
    ["De Pabellon"] = {"arepa", "caraotas", "carne", "tajadas"}
}

local todosLosIngredientes = {
    "arepa", "queso", "chorizo", "salchicha", "diablito", "mayonesa", "pollo",
    "aguacate", "huevo", "tomate", "cebolla", "caraotas", "carne", "tajadas"
}

local nivelActual = 1
local metasPorNivel = { [1] = 150, [2] = 350, [3] = 600 } 

local niveles = {
    [1] = { 
        recetas = {{"De Queso", 10}, {"De Chorizo", 3}, {"De Salchicha", 3}}, 
        permitidos = {"arepa", "queso", "chorizo", "salchicha"}, 
        tiempoInicial = 60 
    },
    [2] = { 
        recetas = {{"De Queso", 2}, {"De Chorizo", 5}, {"De Salchicha", 5}, {"De Diablito", 8}, {"Reina Pepiada", 8}}, 
        permitidos = {"arepa", "queso", "diablito", "mayonesa", "chorizo", "pollo", "aguacate", "salchicha"}, 
        tiempoInicial = 50 
    },
    [3] = { 
        recetas = {
            {"De Queso", 1}, {"De Chorizo", 2}, {"De Salchicha", 2},
            {"De Diablito", 4}, {"Reina Pepiada", 6}, {"De Perico", 10}, {"De Pabellon", 12}
        }, 
        permitidos = {"arepa", "queso", "diablito", "mayonesa", "chorizo", "pollo", "aguacate", "salchicha", "huevo", "tomate", "cebolla","caraotas", "carne", "tajadas"}, 
        tiempoInicial = 40 
    }
}

-- 2. VARIABLES DEL MENÚ Y ESTADOS
local estadoActual = "menu" 
local opcionesMenu = {"", "", "", "", "", ""}
local configOpciones = { sonido = true }

local tablaRanking = {
    {nombre = "Arepero Master", puntos = 600},
    {nombre = "Reina Pepiada Pro", puntos = 350},
    {nombre = "Pabellonero", puntos = 200},
    {nombre = "Novato", puntos = 50}
}

local hitboxesMenu = {}
local hitboxesIngredientes = {}
local hitboxEntregar = {}
local hitboxBorrar = {}
local hitboxVolver = {}

-- 3. VARIABLES DE ESTADO DEL JUEGO
local pedidoActual = {}
local seleccionJugador = {}
local tiempoRestante = 0
local puntos = 0
local ultimoPuntaje = 0 
local vidas = 3
local juegoActivo = true
local mensajeFeedback = "¡Prepara la arepa!"
local mensajeTimer = 0
local colorMensaje = {1, 1, 0}
local tiempoAnimacionOro = 0 

local clienteActualID = 1
local clienteAnteriorID = 0
local tiempoEsperaCliente = 0
local clienteEstadoVisual = "feliz"
local clienteX = -300 
local tiempoMostrarEntrega = 0 

local racha = 0
local textoCombo = ""
local tiempoCombo = 0
local colorCombo = {1, 1, 1}
local tiempoExtraBonus = 0 

-- 4. VARIABLES DE LA HISTORIA (CINEMÁTICAS Y FINAL)
local dialogosActuales = {}
local indiceDialogo = 1
local historiaPorNivel = {
    [1] = {
        {texto = {{1, 1, 0.5},"Caminando por las calles de San Juan de Los Morros, sin un bolívar en el bolsillo..."}, img = "historia_1_1.png"},
        {texto = {{1, 1, 0.5},"El hambre aprieta, pero la voluntad es fuerte. ¡Vas a montar tu propio puesto de arepas!"}, img = "historia_1_2.png"},
        {texto = {{1, 1, 0.5},"(Se te acerca un hombre con un delantal misterioso)"}, img = "historia_1_3.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," ¡Epa chamo! Te veo con ganas de salir adelante."}, img = "historia_1_4.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Escucha bien. El orden de los ingredientes tiene que ser EXACTO, si te equivocas el cliente no la querrá."}, img = "historia_1_5.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Para la 'De Queso', pon primero AREPA y luego QUESO."}, img = "historia_1_6.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Para la 'De Chorizo', pon AREPA y CHORIZO."}, img = "historia_1_7.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Para la 'De Salchicha', pon AREPA y SALCHICHA. ¡Échale pichón!"}, img = "historia_1_8.png"}
    },
    [2] = {
        {texto = {{1, 1, 0.5},"El negocio va prosperando, los clientes empiezan a llegar solos..."}, img = "historia_2_1.png"},
        {texto = {{1, 1, 0.5},"(El Maestro Arepero aparece de la nada probando una de tus arepas)"}, img = "historia_2_2.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," ¡Mmm! Nada mal. Pero esa cola da la vuelta a la cuadra, necesitas más variedad."}, img = "historia_2_3.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Te enseñaré dos clásicas. Recuerda, ¡el orden de los ingredientes es SAGRADO!"}, img = "historia_2_4.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Reina Pepiada: AREPA, luego POLLO y de último AGUACATE."}, img = "historia_2_5.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," De Diablito: AREPA, luego DIABLITO y cierras con MAYONESA."}, img = "historia_2_6.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," ¡No me alteres las recetas! Confío en ti."}, img = "historia_2_7.png"}
    },
    [3] = {
        {texto = {{1, 1, 0.5},"Tu puesto es el más famoso de la ciudad. No te das abasto con los pedidos."}, img = "historia_3_1.png"},
        {texto = {{1, 1, 0.5},"(El Maestro Arepero se quita unos lentes oscuros, muy serio)"}, img = "historia_3_2.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Ya eres casi una leyenda local. Es hora de las ligas mayores."}, img = "historia_3_3.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Concéntrate en el orden de estos dos monstruos culinarios."}, img = "historia_3_4.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," De Perico: AREPA, HUEVO, TOMATE y al final CEBOLLA."}, img = "historia_3_5.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," La todopoderosa De Pabellón: AREPA, CARAOTAS, CARNE y de tope TAJADAS."}, img = "historia_3_6.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," No me decepciones... ¡Que la arepa te acompañe!"}, img = "historia_3_7.png"}
    },
    [4] = {
        {texto = {{1, 1, 0.5},"La multitud aplaude. Tu carrito de comida brilla con luz propia. Has alcanzado la cima."}, img = "historia_4_1.png"},
        {texto = {{1, 1, 0.5},"(El Maestro Arepero se acerca con lágrimas en los ojos)"}, img = "historia_4_2.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Increíble... Has superado todas mis expectativas. Tus manos amasan como los dioses."}, img = "historia_4_3.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Ya no tienes nada más que aprender de mí. El alumno ha superado al maestro."}, img = "historia_4_4.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Por eso, hoy te otorgo el título máximo... ¡AREPERO MASTER!"}, img = "historia_4_5.png"},
        {texto = {{1, 1, 0.5},"(Te hace entrega de la mítica AREPA DE ORO. Su brillo ilumina la calle entera)"}, img = "historia_4_6.png"},
        {texto = {{0.4, 0.7, 1},"MAESTRO AREPERO:",{1, 1, 1}," Ahora eres tú quien llevará mi legado y estas recetas venezolanas al mundo entero."}, img = "historia_4_7.png"},
        {texto = {{1, 1, 0.5},"¡FELICIDADES! Has completado el juego y te has convertido en una leyenda."}, img = "historia_4_8.png"}
    }
}

-- FUNCIONES DE CACHÉ OPTIMIZADO
local function cargarImagenSegura(ruta)
    if not ruta then return nil end
    if cacheImagenes[ruta] then return cacheImagenes[ruta] end 
    
    local status, img = pcall(love.graphics.newImage, ruta)
    if status then 
        cacheImagenes[ruta] = img 
        return img 
    else 
        return nil 
    end
end

local function cargarSonidoSeguro(ruta, tipo)
    if not ruta then return nil end
    local clave = ruta .. "_" .. tostring(tipo)
    if cacheSonidos[clave] then return cacheSonidos[clave] end
    
    local status, snd = pcall(love.audio.newSource, ruta, tipo)
    if status then 
        cacheSonidos[clave] = snd
        return snd 
    else 
        return nil 
    end
end

-- [NUEVO] Función centralizada para controlar cambios de música
local function cambiarMusica(nuevaPista)
    if musicaActual == nuevaPista then return end -- No hacer nada si ya es la correcta
    
    if musicaActual then 
        musicaActual:stop() 
    end
    
    musicaActual = nuevaPista
    
    if musicaActual and configOpciones.sonido then
        musicaActual:play()
    end
end

function love.load()
    love.window.setMode(1024, 768) 
    
    sonidoHover = cargarSonidoSeguro("hover.wav", "static") 
    
    -- Cargar todas las músicas
    musicaFondo = cargarSonidoSeguro("musica_fondo.wav", "stream") 
    if musicaFondo then musicaFondo:setLooping(true) end
    
    for i = 1, 3 do
        musicaNiveles[i] = cargarSonidoSeguro("musica_nivel" .. i .. ".wav", "stream")
        if musicaNiveles[i] then musicaNiveles[i]:setLooping(true) end
    end
    
    -- Iniciar música base del menú
    cambiarMusica(musicaFondo)
    
    -- Carga de recursos
    imagenesCarrito[1] = cargarImagenSegura("carrito1.png")
    imagenesCarrito[2] = cargarImagenSegura("carrito2.png")
    imagenesCarrito[3] = cargarImagenSegura("carrito3.png")
    
    imagenesFondoJuego[1] = cargarImagenSegura("fondo_juego1.png")
    imagenesFondoJuego[2] = cargarImagenSegura("fondo_juego2.png")
    imagenesFondoJuego[3] = cargarImagenSegura("fondo_juego3.png")
    
    fondoMenu = cargarImagenSegura("fondo_menu.png")
    fondoOpciones = cargarImagenSegura("fondo_opciones.png")
    fondoRanking = cargarImagenSegura("fondo_ranking.png")
    fondoAyuda = cargarImagenSegura("fondo_ayuda.png")
    fondoSobreNosotros = cargarImagenSegura("fondo_sobre_nosotros.png")

    imgBotonRojo = cargarImagenSegura("boton_rojo.png")
    imgBotonVerde = cargarImagenSegura("boton_verde.png")
    imgBotonBlanco = cargarImagenSegura("boton_blanco1.png")
    
    for i = 1, 5 do
        imagenesClientes[i] = {
            feliz = cargarImagenSegura("cliente" .. i .. "_feliz.png"),
            serio = cargarImagenSegura("cliente" .. i .. "_serio.png"),
            molesto = cargarImagenSegura("cliente" .. i .. "_molesto.png"),
            entregado = cargarImagenSegura("cliente" .. i .. "_entregado.png")
        }
    end
end

function puntoEnRectangulo(px, py, rx, ry, rw, rh)
    if not rx or not ry or not rw or not rh then 
        return false 
    end
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

function iniciarCinematica(nivel)
    dialogosActuales = historiaPorNivel[nivel]
    indiceDialogo = 1
    estadoActual = "cinematica"
    tiempoAnimacionOro = 0
    vidas = 3 
    
    cambiarMusica(musicaFondo) -- En la historia siempre suena la música general
    
    if niveles[nivel] then
        tiempoRestante = niveles[nivel].tiempoInicial + tiempoExtraBonus
    end
end

function finalizarJuego()
    ultimoPuntaje = puntos 
    table.insert(tablaRanking, {nombre = "Jugador", puntos = puntos})
    table.sort(tablaRanking, function(a, b) return a.puntos > b.puntos end)
    while #tablaRanking > 4 do table.remove(tablaRanking) end 
    
    estadoActual = "ranking"
    cambiarMusica(musicaFondo) -- Volver a la música general
    
    nivelActual = 1
    puntos = 0
    vidas = 3
    racha = 0
    tiempoExtraBonus = 0
end

function generarNuevoPedido()
    local config = niveles[nivelActual]
    if not config then return end

    local nuevoClienteID = love.math.random(1, 5)
    while nuevoClienteID == clienteAnteriorID do
        nuevoClienteID = love.math.random(1, 5)
    end
    clienteActualID = nuevoClienteID
    clienteAnteriorID = clienteActualID
    clienteEstadoVisual = "feliz"
    tiempoEsperaCliente = 0
    clienteX = -300 

    local sumaPesos = 0
    for _, recetaInfo in ipairs(config.recetas) do sumaPesos = sumaPesos + recetaInfo[2] end

    local numeroAzar = love.math.random(1, sumaPesos)
    local nombreReceta = ""
    local acumulado = 0
    for _, recetaInfo in ipairs(config.recetas) do
        acumulado = acumulado + recetaInfo[2]
        if numeroAzar <= acumulado then
            nombreReceta = recetaInfo[1]
            break
        end
    end

    pedidoActual = { nombre = nombreReceta, ingredientes = recetas[nombreReceta] }
    seleccionJugador = {} 
end

function verificarEntrega()
    local esCorrecto = true
    
    if #seleccionJugador ~= #pedidoActual.ingredientes then
        esCorrecto = false
    else
        for i, ingReceta in ipairs(pedidoActual.ingredientes) do
            if seleccionJugador[i] ~= ingReceta then
                esCorrecto = false
                break
            end
        end
    end

    if esCorrecto then
        racha = racha + 1
        local puntosGanados = 10
        
        if racha >= 3 then
            puntosGanados = 15
            textoCombo = "¡RACHA x" .. racha .. "!"
            colorCombo = {1, 0.8, 0}
            tiempoCombo = 1
        end
        
        puntos = puntos + puntosGanados
        tiempoRestante = tiempoRestante + 1 
        colorMensaje = {0, 1, 0}

        local metaActual = metasPorNivel[nivelActual] or 600

        if puntos >= metaActual then
            if nivelActual < 3 then
                tiempoExtraBonus = math.floor(tiempoRestante / 3) 
                nivelActual = nivelActual + 1
                iniciarCinematica(nivelActual)
            else
                tiempoExtraBonus = 0
                nivelActual = 4
                iniciarCinematica(nivelActual)
            end
            return 
        end
        
        mensajeFeedback = "¡Perfecto! +" .. puntosGanados .. " pts | +1 Segundo"
        mensajeTimer = 2
        
        clienteEstadoVisual = "entregado"
        tiempoMostrarEntrega = 1.0 
    else
        puntos = puntos - 5 
        if puntos < 0 then puntos = 0 end 
        
        vidas = vidas - 1
        tiempoRestante = tiempoRestante - 10 
        racha = 0 
        textoCombo = "-1 Vida | -10 Segundos"
        colorCombo = {1, 0, 0}
        tiempoCombo = 1
        
        if vidas <= 0 then
            finalizarJuego()
            return
        end
        
        mensajeFeedback = "¡Equivocado! Pierdes 1 Vida, 5 pts y 10s."
        colorMensaje = {1, 0, 0}
        mensajeTimer = 2
        seleccionJugador = {} 
    end
end

function love.update(dt)
    if hoverActual ~= hoverAnterior then
        if hoverActual ~= nil and configOpciones.sonido and sonidoHover then
            sonidoHover:stop()
            sonidoHover:play()
        end
        hoverAnterior = hoverActual
    end
    hoverActual = nil 

    if tiempoCombo > 0 then
        tiempoCombo = tiempoCombo - dt
    end

    if estadoActual == "juego" and juegoActivo then
        if tiempoMostrarEntrega > 0 then
            tiempoMostrarEntrega = tiempoMostrarEntrega - dt
            if tiempoMostrarEntrega <= 0 then
                generarNuevoPedido()
            end
        else
            tiempoRestante = tiempoRestante - dt
            
            if mensajeTimer > 0 then
                mensajeTimer = mensajeTimer - dt
                if mensajeTimer <= 0 then
                    mensajeFeedback = "¡Cliente esperando: " .. pedidoActual.nombre .. "!"
                    colorMensaje = {1, 1, 0}
                end
            end
            
            tiempoEsperaCliente = tiempoEsperaCliente + dt
            
            if clienteEstadoVisual ~= "entregado" then
                if tiempoEsperaCliente >= 10 then
                    clienteEstadoVisual = "molesto"
                elseif tiempoEsperaCliente >= 5 then
                    clienteEstadoVisual = "serio"
                else
                    clienteEstadoVisual = "feliz"
                end
            end
            
            local centroX = -150 
            if clienteX < centroX then
                clienteX = clienteX + 800 * dt 
                if clienteX > centroX then clienteX = centroX end
            end

            if tiempoRestante <= 0 then
                local metaActual = metasPorNivel[nivelActual] or 600
                
                if puntos >= metaActual then
                    if nivelActual < 3 then
                        tiempoExtraBonus = 0
                        nivelActual = nivelActual + 1
                        iniciarCinematica(nivelActual)
                    else
                        nivelActual = 4
                        iniciarCinematica(nivelActual)
                    end
                else
                    finalizarJuego()
                end
            end
        end
    end
    
    if estadoActual == "cinematica" and nivelActual == 4 then
        tiempoAnimacionOro = tiempoAnimacionOro + dt * 2
    end
end

-- ==========================================
-- DIBUJO Y MANEJO DE INTERFAZ
-- ==========================================
function love.draw()
    if estadoActual == "menu" then dibujarMenu()
    elseif estadoActual == "opciones" then dibujarOpciones()
    elseif estadoActual == "ranking" then dibujarRanking()
    elseif estadoActual == "ayuda" then dibujarAyuda()
    elseif estadoActual == "sobre_nosotros" then dibujarSobreNosotros()
    elseif estadoActual == "cinematica" then dibujarCinematica()
    elseif estadoActual == "juego" then dibujarJuego()
    end
end

function dibujarBoton(texto, x, y, w, h, colorHover)
    local mx, my = love.mouse.getPosition()
    local hover = puntoEnRectangulo(mx, my, x, y, w, h)
    
    if hover then 
        hoverActual = texto
        love.graphics.setColor(colorHover) 
    else 
        love.graphics.setColor(0, 0, 0, 0) 
    end
    
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(1, 1, 1) 
    love.graphics.printf(texto, x, y + (h/2) - 8, w, "center")
    
    return hover
end

function dibujarMenu()
    if fondoMenu then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(fondoMenu, -256, 0, 0, 0.5, 0.5)
    end

    love.graphics.setColor(1, 1, 0)
    love.graphics.push()
    love.graphics.scale(2)
    love.graphics.pop()
    
    hitboxesMenu = {}
    local startY = 263
    for i, opcion in ipairs(opcionesMenu) do
        local bx, by, bw, bh = 362, startY + (i * 50), 260, 48
        local angulo = 0.035

        love.graphics.push()
        love.graphics.translate(bx + bw/2, by + bh/2) 
        love.graphics.rotate(angulo) 
        
        local mx, my = love.mouse.getPosition()
        local hover = puntoEnRectangulo(mx, my, bx, by, bw, bh)

        if hover then
            hoverActual = "menu_" .. i 
            love.graphics.setColor(1, 1, 1, 0.15)
            love.graphics.rectangle("fill", -bw/2, -bh/2, bw, bh)
        end
        
        love.graphics.pop() 

        table.insert(hitboxesMenu, {x=bx, y=by, w=bw, h=bh, id=i, r=angulo})
    end
end

function dibujarOpciones()
    if fondoOpciones then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(fondoOpciones, -20, 0, 0, 1.2)
    end

    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 646, 305, 48, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 300, 305, 48, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 90, 305, 48, 15)

    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("CONFIGURACIÓN", 0, 50, 512, "center") love.graphics.pop()
    
    local textoSonido = configOpciones.sonido and "SONIDO: ENCENDIDO" or "SONIDO: APAGADO"
    dibujarBoton(textoSonido, 362, 300, 300, 45, {1, 0.8, 0})
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarRanking()

    if fondoRanking then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(fondoRanking, 0, 0)
    end

     love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 646, 305, 48, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 260, 305, 300, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 90, 305, 48, 15)

    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("MEJORES AREPEROS", 0, 50, 512, "center") love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    for i, registro in ipairs(tablaRanking) do
        local linea = i .. ". " .. registro.nombre .. " - " .. registro.puntos .. " pts"
        love.graphics.printf(linea, 0, 250 + (i * 40), 1024, "center")
    end
    
    love.graphics.setColor(0, 1, 0)
    local puntosMostrar = puntos > 0 and puntos or ultimoPuntaje
    love.graphics.printf("Tu puntaje actual/último: " .. puntosMostrar, 0, 500, 1024, "center")
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarAyuda()
    if fondoAyuda then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(fondoAyuda, 0, 0, 0, 0.65)
    end

    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 646, 305, 48, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 105, 180, 800, 400, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 70, 305, 48, 15)

    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("REGLAS DEL JUEGO", 0, 40, 512, "center") love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    local reglas = {
        "1. EL PEDIDO: Rellena la arepa en el orden exacto de la receta.",
        "2. VIDAS: Tienes 3 Vidas. Un fallo resta 1 Vida, 5 Puntos y 10 SEGUNDOS.",
        "3. VICTORIA TEMPRANA: Si alcanzas la meta de puntos antes de que el tiempo llegue a 0, completas el nivel inmediatamente.",
        "4. BONIFICACIÓN: ¡El tiempo que te sobre al ganar se dividirá entre 3 y se sumará como bonificación para el siguiente nivel!",
        "5. TIEMPO EXTRA: Entregar una arepa correcta te da solo +1 Segundo al reloj.",
        "6. RACHAS: ¡Entrega 3 arepas correctas seguidas y ganarás 15 puntos por cada entrega!",
        "7. LAS METAS: Nivel 1 (150 pts), Nivel 2 (350 pts), Nivel 3 (600 pts)."
    }
    
    for i, regla in ipairs(reglas) do
        love.graphics.printf(regla, 150, 160 + (i * 50), 724, "left")
    end
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarSobreNosotros()
    if fondoSobreNosotros then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(fondoSobreNosotros, -300, 0, 0, 0.43)
    end

    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 646, 305, 48, 15)
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", 360, 70, 305, 48, 15)

    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("SOBRE NOSOTROS", 0, 40, 512, "center") love.graphics.pop()
    
    local startY = 160
    local boxWidth = 600
    local boxHeight = 100
    local centroX = (1024 - boxWidth) / 2
    
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", centroX, startY, boxWidth, boxHeight, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Desarrolladores:\n\nSergio Carvajal: 32.327.684   //   Maria Morillo: 32.459.906\n\nGabriela Ascanio: 31.719.600   //   Naomi Linares: 31.376.393", centroX, startY-30 + (boxHeight/2) - 8, boxWidth, "center")

    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", centroX, startY + 160, boxWidth, boxHeight, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Inspiración:\n\nNos inspiramos en la cultura venezolana, tanto en la comida como en nuestra música y tradiciones.", centroX, startY + 130 + (boxHeight/2) - 8, boxWidth, "center")
    
    love.graphics.setColor(0, 0, 0, 0.8) 
    love.graphics.rectangle("fill", centroX, startY + 320, boxWidth, boxHeight, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Versión del Juego:\n\n1.0.0", centroX, startY + 300 + (boxHeight/2) - 8, boxWidth, "center")

    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarCinematica()
    love.graphics.setColor(1, 1, 1)
    
    local datoDialogo = dialogosActuales[indiceDialogo]
    if datoDialogo then 
        local imgDialogo = cargarImagenSegura(datoDialogo.img)
        if imgDialogo then
            love.graphics.draw(imgDialogo, -200, 0, 0, 0.5, 0.5)
        end
    end

    love.graphics.setColor(0, 0, 0, 0.6) 
    love.graphics.rectangle("fill", 100, 600, 824, 150)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", 100, 600, 824, 150)
    
    love.graphics.setColor(1, 1, 0)
    local titulo = nivelActual == 4 and "EL GRAN FINAL" or "HISTORIA - NIVEL " .. nivelActual
    love.graphics.push() love.graphics.scale(1.2)
    love.graphics.printf(titulo, 0, 610/1.2, 1024/1.2, "center")
    love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    if datoDialogo then 
        love.graphics.push() 
        love.graphics.scale(1.2)
        love.graphics.printf(datoDialogo.texto, 150/1.2, 650/1.2, (824 - 100)/1.2, "center") 
        love.graphics.pop()
    end
    
    love.graphics.setColor(0.5, 1, 0.5)
    love.graphics.printf("HAZ CLIC PARA CONTINUAR", 0, 725, 1024, "center")
end

function dibujarJuego()
    if not pedidoActual or not pedidoActual.nombre then return end

    local imgFondoGeneral = imagenesFondoJuego[nivelActual]
    if imgFondoGeneral then
        love.graphics.setColor(1, 1, 1, 0.8) 
        love.graphics.draw(imgFondoGeneral, -100, 100, 0, 0.4, 0.4)
    end

    local imgCliente = imagenesClientes[clienteActualID] and imagenesClientes[clienteActualID][clienteEstadoVisual]
    if imgCliente then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(imgCliente, clienteX, -20, 0, 0.4, 0.4)
    else
        love.graphics.setColor(1, 0.5, 0.5, 0.8)
        love.graphics.rectangle("fill", clienteX, 100, 200, 200)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Cliente " .. clienteActualID .. "\n(" .. clienteEstadoVisual .. ")", clienteX, 180, 200, "center")
    end

    local imgFondo = imagenesCarrito[nivelActual]
    if imgFondo then
        love.graphics.setColor(1, 1, 1, 1) 
        love.graphics.draw(imgFondo, 0, 0)
    end

    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 10, 10, 190, 55, 15)
    love.graphics.setColor(0.4, 0.4, 1)
    love.graphics.print("NIVEL: " .. nivelActual, 30, 20)
    love.graphics.setColor(0.2, 1, 0.2)
    love.graphics.print("PUNTOS: " .. puntos .. " / " .. (metasPorNivel[nivelActual] or 600) .. " (META)", 30, 40)
    
    if tiempoCombo > 0 then
        love.graphics.setColor(colorCombo)
        love.graphics.print(textoCombo, 100, 22)
    end
    
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 413, 415, 200, 82, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("CLIENTE QUIERE: " .. pedidoActual.nombre, 0, 422, 1024, "center")
    
    if tiempoRestante < 10 then love.graphics.setColor(1, 0, 0) end
    love.graphics.printf("TIEMPO RESTANTE: " .. math.ceil(tiempoRestante) .. "s", 0, 448, 1024, "center")
    
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 310, 12, 400, 80, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("TU AREPA TIENE:", 0, 30, 1024, "center")
    
    local textoArepa = ""
    for i, ing in ipairs(seleccionJugador) do textoArepa = textoArepa .. "[" .. ing:upper() .. "] " end
    love.graphics.setColor(0, 1, 1)
    love.graphics.printf(textoArepa ~= "" and textoArepa or "[Vacía]", 0, 60, 1024, "center")

    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 411, 734.7, 200, 25, 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("ESTACIÓN DE INGREDIENTES:", 0, 740, 1024, "center")

    hitboxesIngredientes = {}
    
    local permitidosActuales = niveles[nivelActual].permitidos
    local columnas = 7
    local anchoBoton = 90
    local altoBoton = 90
    local margenX = 40
    local margenY = 20
    local anchoTotalGrid = columnas * anchoBoton + (columnas - 1) * margenX
    local startX = (980 - anchoTotalGrid) / 2
    local startY = 520
    
    for i, ing in ipairs(todosLosIngredientes) do
        local fila = math.floor((i - 1) / columnas)
        local col = (i - 1) % columnas
        local bx = startX + col * (anchoBoton + margenX)
        local by = startY + fila * (altoBoton + margenY)
        
        local esPermitido = false
        for _, p in ipairs(permitidosActuales) do
            if p == ing then esPermitido = true break end
        end
        
        local mx, my = love.mouse.getPosition()
        local hover = puntoEnRectangulo(mx, my, bx, by, anchoBoton, altoBoton)
        
        if esPermitido then
            if hover then
                hoverActual = "ing_" .. ing 
                dibujarBoton(ing:upper(), bx, by, anchoBoton, altoBoton, {1, 1, 1, 0.5})
            end
            table.insert(hitboxesIngredientes, {x=bx, y=by, w=anchoBoton, h=altoBoton, nombre=ing})
        end
    end

    if imgBotonRojo then
        love.graphics.setColor(1, 1, 1, 1) 
        love.graphics.draw(imgBotonRojo, 640, 388, 0, 0.16, 0.18)
    end

    if imgBotonVerde then
        love.graphics.setColor(1, 1, 1, 1) 
        love.graphics.draw(imgBotonVerde, 242, 430, 0, 0.12, 0.12)
    end

    if imgBotonBlanco then
        love.graphics.setColor(1, 1, 1, 0.8) 
        love.graphics.draw(imgBotonBlanco, 835, 288, 0, 0.10, 0.10)
    end
    
    hitboxEntregar = {x = 250, y = 450, w = 140, h = 40}
    dibujarBoton("ENTREGAR", hitboxEntregar.x, hitboxEntregar.y, hitboxEntregar.w, hitboxEntregar.h, {0, 1, 0, 0.3})

    hitboxBorrar = {x = 650, y = 450, w = 140, h = 40}
    dibujarBoton("BORRAR", hitboxBorrar.x, hitboxBorrar.y, hitboxBorrar.w, hitboxBorrar.h, {1, 0, 0, 0.3})
    
    hitboxVolver = {x = 830, y = 300, w = 140, h = 40}
    dibujarBoton("SALIR/MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {0.5, 0.5, 0.5, 0.3})

    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 915, 120, 70, 170, 15)

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("VIDAS", 900, 130, 100, "center")
    local rojas = 3 - vidas
    for i = 1, 3 do
        local cx, cy = 950, 130 + (i * 45)
        
        if i <= rojas then
            love.graphics.setColor(1, 0, 0) 
            love.graphics.circle("fill", cx, cy, 15)
        end
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("line", cx, cy, 15) 
    end
    
    love.graphics.setColor(colorMensaje)
    love.graphics.printf(mensajeFeedback, 0, 470, 1024, "center")

end

-- ==========================================
-- CONTROLES (RATÓN Y TECLADO)
-- ==========================================
function love.mousepressed(x, y, button, istouch, presses)
    if button ~= 1 then return end

    if estadoActual == "menu" then
        for _, btn in ipairs(hitboxesMenu) do
            if puntoEnRectangulo(x, y, btn.x, btn.y, btn.w, btn.h) then
                if btn.id == 1 then
                    nivelActual = 1
                    puntos = 0
                    vidas = 3
                    racha = 0
                    tiempoCombo = 0
                    tiempoExtraBonus = 0 
                    iniciarCinematica(nivelActual)
                elseif btn.id == 2 then estadoActual = "opciones"
                elseif btn.id == 3 then estadoActual = "ranking"
                elseif btn.id == 4 then estadoActual = "ayuda"
                elseif btn.id == 5 then estadoActual = "sobre_nosotros"
                elseif btn.id == 6 then love.event.quit()
                end
            end
        end

    elseif estadoActual == "opciones" or estadoActual == "ranking" or estadoActual == "ayuda" or estadoActual == "sobre_nosotros" then
        if estadoActual == "opciones" and puntoEnRectangulo(x, y, 362, 300, 300, 45) then 
            configOpciones.sonido = not configOpciones.sonido 
            if musicaActual then
                if configOpciones.sonido then
                    musicaActual:play()
                else
                    musicaActual:pause()
                end
            end
        end
        if puntoEnRectangulo(x, y, hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h) then 
            estadoActual = "menu"
            cambiarMusica(musicaFondo)
        end

    elseif estadoActual == "cinematica" then
        indiceDialogo = indiceDialogo + 1
        if indiceDialogo > #dialogosActuales then
            if nivelActual == 4 then
                finalizarJuego()
            else
                estadoActual = "juego"
                cambiarMusica(musicaNiveles[nivelActual])
                generarNuevoPedido()
                mensajeFeedback = "¡A trabajar!"
                colorMensaje = {1, 1, 0}
                mensajeTimer = 2
            end
        end

    elseif estadoActual == "juego" and juegoActivo then
        if tiempoMostrarEntrega > 0 then return end
        
        for _, btn in ipairs(hitboxesIngredientes) do
            if puntoEnRectangulo(x, y, btn.x, btn.y, btn.w, btn.h) then
                if #seleccionJugador < 10 then table.insert(seleccionJugador, btn.nombre) end
                return
            end
        end

        if puntoEnRectangulo(x, y, hitboxEntregar.x, hitboxEntregar.y, hitboxEntregar.w, hitboxEntregar.h) then verificarEntrega() end
        if puntoEnRectangulo(x, y, hitboxBorrar.x, hitboxBorrar.y, hitboxBorrar.w, hitboxBorrar.h) then table.remove(seleccionJugador) end
        if puntoEnRectangulo(x, y, hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h) then 
            estadoActual = "menu"
            cambiarMusica(musicaFondo)
        end
    end
end

function love.keypressed(key)
    if key == "f5" then
        love.event.quit("restart")
    end

    if key == "escape" then
        if estadoActual == "juego" or estadoActual == "opciones" or estadoActual == "ranking" or estadoActual == "ayuda" or estadoActual == "sobre_nosotros" then
            estadoActual = "menu"
            cambiarMusica(musicaFondo)
        end
    end
end