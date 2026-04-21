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
local estadoActual = "menu" -- Estados posibles: "menu", "juego", "opciones", "ranking"
local opcionesMenu = {"Iniciar Juego", "Opciones", "Ranking", "Salir"}
local seleccionMenu = 1

local configOpciones = { sonido = true }

local tablaRanking = {
    {nombre = "Arepero Master", puntos = 500},
    {nombre = "Reina Pepiada Pro", puntos = 350},
    {nombre = "Pabellonero", puntos = 200},
    {nombre = "Novato", puntos = 50}
}

-- 3. VARIABLES DE ESTADO DEL JUEGO
local pedidoActual = {}
local seleccionJugador = {}
local tiempoRestante = 0
local puntos = 0
local juegoActivo = true
local mensajeFeedback = "¡Prepara la arepa!"
local mensajeTimer = 0
local colorMensaje = {1, 1, 0}

function love.load()
    generarNuevoPedido()
end

function generarNuevoPedido()
    local config = niveles[nivelActual]
    if not config then return end

    local sumaPesos = 0
    for _, recetaInfo in ipairs(config.recetas) do
        sumaPesos = sumaPesos + recetaInfo[2]
    end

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

    pedidoActual = {
        nombre = nombreReceta,
        ingredientes = recetas[nombreReceta]
    }
    
    seleccionJugador = {} 
    tiempoRestante = config.tiempoBase
end

function love.update(dt)
    -- Solo actualizamos la lógica del juego si estamos en la pantalla de juego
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
            mensajeFeedback = "¡Tiempo agotado! El cliente se fue."
            colorMensaje = {1, 0, 0}
            mensajeTimer = 2
            -- Guardamos el puntaje si se acaba el tiempo (Opcional)
            generarNuevoPedido()
        end
    end
end

function love.draw()
    if estadoActual == "menu" then
        dibujarMenu()
    elseif estadoActual == "opciones" then
        dibujarOpciones()
    elseif estadoActual == "ranking" then
        dibujarRanking()
    elseif estadoActual == "juego" then
        dibujarJuego()
    end
end

-- ==========================================
-- FUNCIONES DE DIBUJO (INTERFAZ)
-- ==========================================

function dibujarMenu()
    love.graphics.setColor(1, 1, 0)
    love.graphics.printf("EL MAESTRO DE LAS AREPAS", -505, 150, 1024, "center", 0, 2, 2)
    
    love.graphics.setColor(1, 1, 1)
    for i, opcion in ipairs(opcionesMenu) do
        if i == seleccionMenu then
            love.graphics.setColor(0, 1, 0) -- Resaltar en verde la opción seleccionada
            love.graphics.printf("> " .. opcion .. " <", -250, 300 + (i * 50), 1024, "center", 0, 1.5, 1.5)
        else
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(opcion, -250, 300 + (i * 50), 1024, "center", 0, 1.5, 1.5)
        end
    end
    
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.printf("Usa las Flechas para moverte y ENTER para seleccionar", 0, 650, 1024, "center")
end

function dibujarOpciones()
    love.graphics.setColor(1, 1, 0)
    love.graphics.printf("CONFIGURACIÓN", -505, 150, 1024, "center", 0, 2, 2)
    
    love.graphics.setColor(1, 1, 1)
    local textoSonido = configOpciones.sonido and "ENCENDIDO" or "APAGADO"
    love.graphics.printf("Sonido: " .. textoSonido, -250, 350, 1024, "center", 0, 1.5, 1.5)
    
    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.printf("Presiona ENTER para cambiar | ESCAPE para volver", 0, 650, 1024, "center")
end

function dibujarRanking()
    love.graphics.setColor(1, 1, 0)
    love.graphics.printf("MEJORES AREPEROS", -505, 150, 1024, "center", 0, 2, 2)
    
    love.graphics.setColor(1, 1, 1)
    for i, registro in ipairs(tablaRanking) do
        local linea = i .. ". " .. registro.nombre .. " - " .. registro.puntos .. " pts"
        love.graphics.printf(linea, -250, 250 + (i * 40), 1024, "center", 0, 1.2, 1.2)
    end
    
    -- Mostrar puntaje actual del jugador
    love.graphics.setColor(0, 1, 0)
    love.graphics.printf("Tu puntaje actual en sesión: " .. puntos, 0, 500, 1024, "center", 0, 1.2, 1.2)
    
    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.printf("Presiona ESCAPE para volver", 0, 650, 1024, "center")
end

function dibujarJuego()
    if not pedidoActual or not pedidoActual.nombre then return end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("NIVEL: " .. nivelActual, 30, 20)
    love.graphics.print("PUNTOS: " .. puntos .. " / " .. puntosParaSiguienteNivel, 30, 40)
    
    love.graphics.printf("CLIENTE QUIERE: " .. pedidoActual.nombre, 0, 50, 1024, "center")
    
    if tiempoRestante < 5 then love.graphics.setColor(1, 0, 0) end
    love.graphics.printf("TIEMPO: " .. math.ceil(tiempoRestante), 0, 80, 1024, "center")
    love.graphics.setColor(1, 1, 1)

    love.graphics.print("TU AREPA TIENE:", 50, 180)
    for i, ing in ipairs(seleccionJugador) do
        love.graphics.print("> " .. ing, 60, 190 + (i * 25))
    end

    love.graphics.print("DISPENSER (Presiona el número):", 775, 80)
    local listaPermitidos = niveles[nivelActual].permitidos
    for i, ing in ipairs(listaPermitidos) do
        love.graphics.print(i .. ". " .. ing:upper(), 775, 110 + (i * 25))
    end
    
    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.print("BACKSPACE: Borrar | ENTER: Entregar | ESC: Pausa/Menú", 350, 720)
    
    love.graphics.setColor(colorMensaje)
    love.graphics.printf(mensajeFeedback, -110, 650, 1024, "center", 0, 1.2, 1.2)
end

-- ==========================================
-- LÓGICA DE TECLADO SEGÚN EL ESTADO
-- ==========================================

function love.keypressed(key)
    if estadoActual == "menu" then
        if key == "up" then
            seleccionMenu = seleccionMenu - 1
            if seleccionMenu < 1 then seleccionMenu = #opcionesMenu end
        elseif key == "down" then
            seleccionMenu = seleccionMenu + 1
            if seleccionMenu > #opcionesMenu then seleccionMenu = 1 end
        elseif key == "return" then
            if seleccionMenu == 1 then
                estadoActual = "juego"
            elseif seleccionMenu == 2 then
                estadoActual = "opciones"
            elseif seleccionMenu == 3 then
                estadoActual = "ranking"
            elseif seleccionMenu == 4 then
                love.event.quit()
            end
        end

    elseif estadoActual == "opciones" then
        if key == "return" then
            configOpciones.sonido = not configOpciones.sonido -- Alternar sonido
            -- Aquí podrías pausar/reproducir música si la tuvieras
        elseif key == "escape" then
            estadoActual = "menu"
        end

    elseif estadoActual == "ranking" then
        if key == "escape" then
            estadoActual = "menu"
        end

    elseif estadoActual == "juego" then
        if key == "escape" then
            estadoActual = "menu" -- Funciona como pausa/volver
            return
        end

        if not juegoActivo then return end

        local indice = tonumber(key)
        local listaPermitidos = niveles[nivelActual].permitidos
        if indice and listaPermitidos[indice] then
            -- Solo agregamos si hay un máximo lógico (opcional, evita desbordar la pantalla)
            if #seleccionJugador < 10 then 
                table.insert(seleccionJugador, listaPermitidos[indice])
            end
        end

        if key == "backspace" then
            table.remove(seleccionJugador)
        end

        if key == "return" then
            verificarEntrega()
        end
    end
end

function verificarEntrega()
    local esCorrecto = true
    
    if #seleccionJugador ~= #pedidoActual.ingredientes then
        esCorrecto = false
    else
        local copiaReceta = {}
        for _, v in ipairs(pedidoActual.ingredientes) do table.insert(copiaReceta, v) end
        
        for _, ingJugador in ipairs(seleccionJugador) do
            local encontrado = false
            for i, ingReceta in ipairs(copiaReceta) do
                if ingJugador == ingReceta then
                    table.remove(copiaReceta, i)
                    encontrado = true
                    break
                end
            end
            if not encontrado then
                esCorrecto = false
                break
            end
        end
    end

    if esCorrecto then
        puntos = puntos + 10
        mensajeFeedback = "¡Perfecto! +10 puntos"
        colorMensaje = {0, 1, 0}
        mensajeTimer = 2
        
        if puntos >= puntosParaSiguienteNivel and nivelActual < #niveles then
            nivelActual = nivelActual + 1
            puntosParaSiguienteNivel = puntosParaSiguienteNivel + 100
            mensajeFeedback = "¡SUBISTE AL NIVEL " .. nivelActual .. "!"
        end
        
        generarNuevoPedido()
    else
        mensajeFeedback = "¡Esa no es la receta! Se vació la arepa."
        colorMensaje = {1, 0, 0}
        mensajeTimer = 2
        seleccionJugador = {} 
    end
end