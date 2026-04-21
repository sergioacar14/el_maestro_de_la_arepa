-- 1. RECETAS Y CONFIGURACIÓN
local recetas = {
    ["De Queso"] = {"masa", "queso"},
    ["De Chorizo"] = {"masa", "chorizo"},
    ["De Salchicha"] = {"masa", "salchicha"},
    ["De Diablito"] = {"masa", "diablito", "mayonesa"},
    ["Reina Pepiada"] = {"masa", "pollo", "aguacate"},
    ["De Perico"] = {"masa", "huevo", "tomate", "cebolla"},
    ["De Pabellon"] = {"masa", "caraotas", "carne", "tajadas"}
}

-- Lista maestra con el orden fijo de la bandeja del carrito
local todosLosIngredientes = {
    "masa", "queso", "chorizo", "salchicha", "diablito", "mayonesa", "pollo",
    "aguacate", "huevo", "tomate", "cebolla", "caraotas", "carne", "tajadas"
}

local nivelActual = 1
local puntosParaSiguienteNivel = 50
local niveles = {
    [1] = { 
        recetas = {{"De Queso", 10}, {"De Chorizo", 3}, {"De Salchicha", 3}}, 
        permitidos = {"masa", "queso", "diablito", "mayonesa", "chorizo", "salchicha"}, 
        tiempoBase = 12 
    },
    [2] = { 
        recetas = {{"De Queso", 2}, {"De Chorizo", 5}, {"De Salchicha", 5}, {"De Diablito", 8}, {"Reina Pepiada", 8}}, 
        permitidos = {"masa", "queso", "diablito", "mayonesa", "chorizo", "pollo", "aguacate", "salchicha"}, 
        tiempoBase = 10 
    },
    [3] = { 
        recetas = {
            {"De Queso", 1}, {"De Chorizo", 2}, {"De Salchicha", 2},
            {"De Diablito", 4}, {"Reina Pepiada", 6}, {"De Perico", 10}, {"De Pabellon", 12}
        }, 
        permitidos = {"masa", "queso", "diablito", "mayonesa", "chorizo", "pollo", "aguacate", "salchicha", "huevo", "tomate", "cebolla","caraotas", "carne", "tajadas"}, 
        tiempoBase = 8 
    }
}

-- 2. VARIABLES DEL MENÚ Y ESTADOS
local estadoActual = "menu" 
local opcionesMenu = {"Iniciar Juego", "Opciones", "Ranking", "Ayuda", "Sobre Nosotros", "Salir"}
local configOpciones = { sonido = true }

local tablaRanking = {
    {nombre = "Arepero Master", puntos = 500},
    {nombre = "Reina Pepiada Pro", puntos = 350},
    {nombre = "Pabellonero", puntos = 200},
    {nombre = "Novato", puntos = 50}
}

-- Tablas para hitboxes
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
local juegoActivo = true
local mensajeFeedback = "¡Prepara la arepa!"
local mensajeTimer = 0
local colorMensaje = {1, 1, 0}
local tiempoAnimacionOro = 0 

-- Variables para Rachas y Penalizaciones
local racha = 0
local textoCombo = ""
local tiempoCombo = 0
local colorCombo = {1, 1, 1}

-- 4. VARIABLES DE LA HISTORIA (CINEMÁTICAS Y FINAL)
local dialogosActuales = {}
local indiceDialogo = 1
local historiaPorNivel = {
    [1] = {
        "Caminando por las calles de San Juan de Los Morros, sin un bolívar en el bolsillo...",
        "El hambre aprieta, pero la voluntad es fuerte. ¡Vas a montar tu propio puesto de arepas!",
        "(Se te acerca un hombre con un delantal misterioso)",
        "MAESTRO AREPERO: ¡Epa chamo! Te veo con ganas de salir adelante.",
        "MAESTRO AREPERO: Escucha bien. El orden de los ingredientes tiene que ser EXACTO, si te equivocas el cliente no la querrá.",
        "MAESTRO AREPERO: Para la 'De Queso', pon primero MASA y luego QUESO.",
        "MAESTRO AREPERO: Para la 'De Chorizo', pon MASA y CHORIZO.",
        "MAESTRO AREPERO: Para la 'De Salchicha', pon MASA y SALCHICHA. ¡Échale pichón!"
    },
    [2] = {
        "El negocio va prosperando, los clientes empiezan a llegar solos...",
        "(El Maestro Arepero aparece de la nada probando una de tus arepas)",
        "MAESTRO AREPERO: ¡Mmm! Nada mal. Pero esa cola da la vuelta a la cuadra, necesitas más variedad.",
        "MAESTRO AREPERO: Te enseñaré dos clásicas. Recuerda, ¡el orden de los ingredientes es SAGRADO!",
        "MAESTRO AREPERO: Reina Pepiada: MASA, luego POLLO y de último AGUACATE.",
        "MAESTRO AREPERO: De Diablito: MASA, luego DIABLITO y cierras con MAYONESA.",
        "MAESTRO AREPERO: ¡No me alteres las recetas! Confío en ti."
    },
    [3] = {
        "Tu puesto es el más famoso de la ciudad. No te das abasto con los pedidos.",
        "(El Maestro Arepero se quita unos lentes oscuros, muy serio)",
        "MAESTRO AREPERO: Ya eres casi una leyenda local. Es hora de las ligas mayores.",
        "MAESTRO AREPERO: Concéntrate en el orden de estos dos monstruos culinarios.",
        "MAESTRO AREPERO: De Perico: MASA, HUEVO, TOMATE y al final CEBOLLA.",
        "MAESTRO AREPERO: La todopoderosa De Pabellón: MASA, CARAOTAS, CARNE y de tope TAJADAS.",
        "MAESTRO AREPERO: No me decepciones... ¡Que la masa te acompañe!"
    },
    [4] = {
        "La multitud aplaude. Tu carrito de comida brilla con luz propia. Has alcanzado la cima.",
        "(El Maestro Arepero se acerca con lágrimas en los ojos)",
        "MAESTRO AREPERO: Increíble... Has superado todas mis expectativas. Tus manos amasan como los dioses.",
        "MAESTRO AREPERO: Ya no tienes nada más que aprender de mí. El alumno ha superado al maestro.",
        "MAESTRO AREPERO: Por eso, hoy te otorgo el título máximo... ¡AREPERO MASTER!",
        "(Te hace entrega de la mítica AREPA DE ORO. Su brillo ilumina la calle entera)",
        "MAESTRO AREPERO: Ahora eres tú quien llevará mi legado y estas recetas venezolanas al mundo entero.",
        "¡FELICIDADES! Has completado el juego y te has convertido en una leyenda."
    }
}

function love.load()
    love.window.setMode(1024, 768) 
end

function puntoEnRectangulo(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

function iniciarCinematica(nivel)
    dialogosActuales = historiaPorNivel[nivel]
    indiceDialogo = 1
    estadoActual = "cinematica"
    tiempoAnimacionOro = 0
end

function generarNuevoPedido()
    local config = niveles[nivelActual]
    if not config then return end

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
    tiempoRestante = config.tiempoBase
end

function verificarEntrega()
    local esCorrecto = true
    
    if #seleccionJugador ~= #pedidoActual.ingredientes then
        esCorrecto = false
    else
        -- Cambio sutil pero importante: Como se requiere orden estricto, 
        -- comprobamos índice por índice que sean exactamente iguales en el mismo lugar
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
        colorMensaje = {0, 1, 0}
        
        if puntos >= 510 and nivelActual == 3 then
            nivelActual = 4
            iniciarCinematica(nivelActual)
        elseif puntos >= puntosParaSiguienteNivel and nivelActual < 3 then
            nivelActual = nivelActual + 1
            puntosParaSiguienteNivel = puntosParaSiguienteNivel + 100
            iniciarCinematica(nivelActual)
        else
            mensajeFeedback = "¡Perfecto! +" .. puntosGanados .. " puntos"
            mensajeTimer = 2
            generarNuevoPedido()
        end
    else
        racha = 0 
        mensajeFeedback = "¡Orden equivocado o receta falsa! Se vació la arepa."
        colorMensaje = {1, 0, 0}
        mensajeTimer = 2
        seleccionJugador = {} 
    end
end

function love.update(dt)
    if tiempoCombo > 0 then
        tiempoCombo = tiempoCombo - dt
    end

    if estadoActual == "juego" and juegoActivo then
        tiempoRestante = tiempoRestante - dt
        
        if mensajeTimer > 0 then
            mensajeTimer = mensajeTimer - dt
            if mensajeTimer <= 0 then
                mensajeFeedback = "¡Cliente esperando: " .. pedidoActual.nombre .. "!"
                colorMensaje = {1, 1, 0}
            end
        end

        if tiempoRestante <= 0 then
            puntos = puntos - 5
            racha = 0
            textoCombo = "-5"
            colorCombo = {1, 0, 0}
            tiempoCombo = 1
            
            mensajeFeedback = "¡Tiempo agotado! El cliente se fue."
            colorMensaje = {1, 0, 0}
            mensajeTimer = 2
            generarNuevoPedido()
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
    
    if hover then love.graphics.setColor(colorHover) else love.graphics.setColor(1, 1, 1) end
    love.graphics.rectangle("line", x, y, w, h)
    love.graphics.printf(texto, x, y + (h/2) - 8, w, "center")
    
    return hover
end

function dibujarMenu()
    love.graphics.setColor(1, 1, 0)
    love.graphics.push()
    love.graphics.scale(2)
    love.graphics.printf("EL MAESTRO DE LAS AREPAS", 0, 50, 512, "center")
    love.graphics.pop()
    
    hitboxesMenu = {}
    local startY = 200
    for i, opcion in ipairs(opcionesMenu) do
        local bx, by, bw, bh = 362, startY + (i * 60), 300, 45
        dibujarBoton(opcion, bx, by, bw, bh, {0, 1, 0})
        table.insert(hitboxesMenu, {x=bx, y=by, w=bw, h=bh, id=i})
    end
end

function dibujarOpciones()
    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("CONFIGURACIÓN", 0, 50, 512, "center") love.graphics.pop()
    
    local textoSonido = configOpciones.sonido and "SONIDO: ENCENDIDO" or "SONIDO: APAGADO"
    dibujarBoton(textoSonido, 362, 300, 300, 45, {1, 0.8, 0})
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarRanking()
    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("MEJORES AREPEROS", 0, 50, 512, "center") love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    for i, registro in ipairs(tablaRanking) do
        local linea = i .. ". " .. registro.nombre .. " - " .. registro.puntos .. " pts"
        love.graphics.printf(linea, 0, 250 + (i * 40), 1024, "center")
    end
    
    love.graphics.setColor(0, 1, 0)
    love.graphics.printf("Tu puntaje actual en sesión: " .. puntos, 0, 500, 1024, "center")
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarAyuda()
    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("REGLAS DEL JUEGO", 0, 40, 512, "center") love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    local reglas = {
        "1. EL PEDIDO: Observa atentamente qué arepa quiere el cliente en la parte superior.",
        "2. INGREDIENTES: Haz clic en tu estación para rellenar la arepa.",
        "3. EL ORDEN ES VITAL: Debes poner los ingredientes exactamente en el orden de la receta (ej. masa primero).",
        "4. ENTREGAR: Si el orden y los ingredientes son correctos, ganas 10 puntos.",
        "5. FALLOS: Si te equivocas de receta u orden, se vacía tu arepa y pierdes tu racha.",
        "6. EL TIEMPO: Si el contador llega a 0, pierdes 5 puntos y tu racha.",
        "7. RACHAS: ¡Entrega 3 arepas correctas seguidas y ganarás 15 puntos por cada entrega!",
        "8. LA META: Alcanza 510 puntos para ganar."
    }
    
    for i, regla in ipairs(reglas) do
        love.graphics.printf(regla, 150, 140 + (i * 55), 724, "left")
    end
    
    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarSobreNosotros()
    love.graphics.setColor(1, 1, 0)
    love.graphics.push() love.graphics.scale(2) love.graphics.printf("SOBRE NOSOTROS", 0, 40, 512, "center") love.graphics.pop()
    
    local startY = 160
    local boxWidth = 600
    local boxHeight = 100
    local centroX = (1024 - boxWidth) / 2
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("El Desarrollador:", centroX, startY - 25)
    love.graphics.rectangle("line", centroX, startY, boxWidth, boxHeight)
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.printf("inserte texto aqui", centroX, startY + (boxHeight/2) - 8, boxWidth, "center")
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Agradecimientos / Inspiración:", centroX, startY + 160 - 25)
    love.graphics.rectangle("line", centroX, startY + 160, boxWidth, boxHeight)
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.printf("inserte texto aqui", centroX, startY + 160 + (boxHeight/2) - 8, boxWidth, "center")
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Versión del Juego:", centroX, startY + 320 - 25)
    love.graphics.rectangle("line", centroX, startY + 320, boxWidth, boxHeight)
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.printf("inserte texto aqui", centroX, startY + 320 + (boxHeight/2) - 8, boxWidth, "center")

    hitboxVolver = {x=362, y=650, w=300, h=45}
    dibujarBoton("VOLVER AL MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {1, 0, 0})
end

function dibujarCinematica()
    love.graphics.setColor(1, 1, 1)
    -- Dibujamos el recuadro general de la historia
    love.graphics.rectangle("line", 100, 100, 824, 500)
    
    love.graphics.setColor(1, 1, 0)
    local titulo = nivelActual == 4 and "EL GRAN FINAL" or "HISTORIA - NIVEL " .. nivelActual
    love.graphics.push() love.graphics.scale(1.5)
    love.graphics.printf(titulo, 0, 80, 1024/1.5, "center")
    love.graphics.pop()
    
    love.graphics.setColor(1, 1, 1)
    local texto = dialogosActuales[indiceDialogo]
    if texto then 
        love.graphics.push() 
        love.graphics.scale(1.2)
        -- APLICADO PADDING: Se redujo el ancho límite (-100 px escalados) 
        -- y se empujó el inicio a la derecha (150) para que no rebase los bordes
        love.graphics.printf(texto, 150/1.2, 250/1.2, (824 - 100)/1.2, "center") 
        love.graphics.pop()
    end
    
    if nivelActual == 4 and indiceDialogo >= 6 then
        local centroX, centroY = 512, 400
        local radioHalo = 70 + math.sin(tiempoAnimacionOro) * 15
        love.graphics.setColor(1, 0.8, 0, 0.3)
        love.graphics.circle("fill", centroX, centroY, radioHalo)
        
        love.graphics.setColor(1, 0.85, 0) 
        love.graphics.circle("fill", centroX, centroY, 50)
        
        love.graphics.setColor(1, 1, 0)
        love.graphics.circle("line", centroX, centroY, 50)
        love.graphics.setColor(0.8, 0.6, 0)
        love.graphics.arc("line", "open", centroX, centroY, 40, 0, math.pi)
        love.graphics.arc("line", "open", centroX - 10, centroY - 10, 15, 0, math.pi)
    end
    
    love.graphics.setColor(0.5, 1, 0.5)
    love.graphics.printf("HAZ CLIC PARA CONTINUAR", 0, 550, 1024, "center")
end

function dibujarJuego()
    if not pedidoActual or not pedidoActual.nombre then return end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("NIVEL: " .. nivelActual, 30, 20)
    love.graphics.print("PUNTOS: " .. puntos .. " / 510 (META FINAL)", 30, 40)
    
    if tiempoCombo > 0 then
        love.graphics.setColor(colorCombo)
        love.graphics.print(textoCombo, 250, 40)
    end
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("CLIENTE QUIERE: " .. pedidoActual.nombre, 0, 50, 1024, "center")
    
    if tiempoRestante < 5 then love.graphics.setColor(1, 0, 0) end
    love.graphics.printf("TIEMPO: " .. math.ceil(tiempoRestante), 0, 80, 1024, "center")
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("TU AREPA TIENE:", 0, 130, 1024, "center")
    
    local textoArepa = ""
    for i, ing in ipairs(seleccionJugador) do textoArepa = textoArepa .. "[" .. ing:upper() .. "] " end
    love.graphics.setColor(0, 1, 1)
    love.graphics.printf(textoArepa ~= "" and textoArepa or "[Vacía]", 0, 160, 1024, "center")

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("ESTACIÓN DE INGREDIENTES:", 0, 260, 1024, "center")
    hitboxesIngredientes = {}
    
    local permitidosActuales = niveles[nivelActual].permitidos
    local columnas = 7
    local anchoBoton = 120
    local altoBoton = 50
    local margenX = 15
    local margenY = 15
    local anchoTotalGrid = columnas * anchoBoton + (columnas - 1) * margenX
    local startX = (1024 - anchoTotalGrid) / 2
    local startY = 300
    
    for i, ing in ipairs(todosLosIngredientes) do
        local fila = math.floor((i - 1) / columnas)
        local col = (i - 1) % columnas
        local bx = startX + col * (anchoBoton + margenX)
        local by = startY + fila * (altoBoton + margenY)
        
        local esPermitido = false
        for _, p in ipairs(permitidosActuales) do
            if p == ing then esPermitido = true break end
        end
        
        if esPermitido then
            dibujarBoton(ing:upper(), bx, by, anchoBoton, altoBoton, {1, 0.8, 0})
            table.insert(hitboxesIngredientes, {x=bx, y=by, w=anchoBoton, h=altoBoton, nombre=ing})
        else
            love.graphics.setColor(0.15, 0.15, 0.15)
            love.graphics.rectangle("fill", bx, by, anchoBoton, altoBoton)
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.rectangle("line", bx, by, anchoBoton, altoBoton)
            love.graphics.setColor(0.4, 0.4, 0.4)
            love.graphics.printf("???", bx, by + (altoBoton/2) - 8, anchoBoton, "center")
        end
    end
    
    hitboxEntregar = {x = 350, y = 500, w = 150, h = 40}
    dibujarBoton("ENTREGAR", hitboxEntregar.x, hitboxEntregar.y, hitboxEntregar.w, hitboxEntregar.h, {0, 1, 0})

    hitboxBorrar = {x = 520, y = 500, w = 150, h = 40}
    dibujarBoton("BORRAR", hitboxBorrar.x, hitboxBorrar.y, hitboxBorrar.w, hitboxBorrar.h, {1, 0, 0})
    
    hitboxVolver = {x = 30, y = 700, w = 120, h = 30}
    dibujarBoton("SALIR/MENÚ", hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h, {0.5, 0.5, 0.5})
    
    love.graphics.setColor(colorMensaje)
    love.graphics.printf(mensajeFeedback, 0, 600, 1024, "center")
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
                    puntosParaSiguienteNivel = 50
                    racha = 0
                    tiempoCombo = 0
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
        end
        if puntoEnRectangulo(x, y, hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h) then 
            estadoActual = "menu" 
        end

    elseif estadoActual == "cinematica" then
        indiceDialogo = indiceDialogo + 1
        if indiceDialogo > #dialogosActuales then
            if nivelActual == 4 then
                estadoActual = "menu"
            else
                estadoActual = "juego"
                generarNuevoPedido()
                mensajeFeedback = "¡A trabajar!"
                colorMensaje = {1, 1, 0}
                mensajeTimer = 2
            end
        end

    elseif estadoActual == "juego" and juegoActivo then
        for _, btn in ipairs(hitboxesIngredientes) do
            if puntoEnRectangulo(x, y, btn.x, btn.y, btn.w, btn.h) then
                if #seleccionJugador < 10 then table.insert(seleccionJugador, btn.nombre) end
                return
            end
        end

        if puntoEnRectangulo(x, y, hitboxEntregar.x, hitboxEntregar.y, hitboxEntregar.w, hitboxEntregar.h) then verificarEntrega() end
        if puntoEnRectangulo(x, y, hitboxBorrar.x, hitboxBorrar.y, hitboxBorrar.w, hitboxBorrar.h) then table.remove(seleccionJugador) end
        if puntoEnRectangulo(x, y, hitboxVolver.x, hitboxVolver.y, hitboxVolver.w, hitboxVolver.h) then estadoActual = "menu" end
    end
end

function love.keypressed(key)
    if key == "escape" then
        if estadoActual == "juego" or estadoActual == "opciones" or estadoActual == "ranking" or estadoActual == "ayuda" or estadoActual == "sobre_nosotros" then
            estadoActual = "menu"
        end
    end
end