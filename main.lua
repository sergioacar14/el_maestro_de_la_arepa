local recetas = {
    ["Queso"] = {"masa", "queso"},
    ["Reina Pepiada"] = {"masa", "pollo", "aguacate"},
    ["Pabellon"] = {"masa", "caraotas", "carne", "tajadas"}
}

local ingredientesDisponibles = {"masa", "queso", "pollo", "aguacate", "caraotas", "carne", "tajadas"}

local pedidoActual = {}
local seleccionJugador = {}
local tiempoRestante = 10
local puntos = 0
local juegoActivo = true

function love.load()
    generarNuevoPedido()
end

function generarNuevoPedido()
    -- Elegimos una receta al azar
    local nombres = {"Queso", "Reina Pepiada", "Pabellon"}
    local nombreReceta = nombres[love.math.random(#nombres)]
    
    pedidoActual = {
        nombre = nombreReceta,
        ingredientes = recetas[nombreReceta]
    }
    
    seleccionJugador = {} -- Limpiamos la arepa del jugador
    tiempoRestante = 15    -- Reset del temporizador
end

function love.update(dt)
    if juegoActivo then
        tiempoRestante = tiempoRestante - dt
        
        if tiempoRestante <= 0 then
            print("¡Tiempo agotado! Cliente molesto.")
            generarNuevoPedido() -- El cliente se va y llega otro
        end
    end
end

function love.draw()
    -- Mostrar pedido del cliente
    love.graphics.print("CLIENTE QUIERE: " .. pedidoActual.nombre, 300, 50)
    love.graphics.print("TIEMPO: " .. math.ceil(tiempoRestante), 300, 80)

    -- Mostrar lo que el jugador ha seleccionado
    love.graphics.print("TU AREPA TIENE:", 50, 200)
    for i, ing in ipairs(seleccionJugador) do
        love.graphics.print("- " .. ing, 50, 210 + (i * 20))
    end

    -- "Botones" de ingredientes (Instrucciones)
    love.graphics.print("PRESIONA EL NUMERO PARA AGREGAR:", 400, 200)
    for i, ing in ipairs(ingredientesDisponibles) do
        love.graphics.print(i .. ". " .. ing, 400, 210 + (i * 20))
    end
    
    love.graphics.print("ENTER para ENTREGAR", 400, 450)
end

function love.keypressed(key)
    -- Seleccionar ingredientes con números 1, 2, 3...
    local indice = tonumber(key)
    if indice and ingredientesDisponibles[indice] then
        table.insert(seleccionJugador, ingredientesDisponibles[indice])
    end

    -- Entregar arepa con ENTER
    if key == "return" then
        verificarEntrega()
    end
end

function verificarEntrega()
    -- Comparamos si la selección tiene la misma cantidad y elementos que la receta
    local aciertos = 0
    if #seleccionJugador == #pedidoActual.ingredientes then
        for i, ing in ipairs(pedidoActual.ingredientes) do
            if seleccionJugador[i] == ing then
                aciertos = aciertos + 1
            end
        end
    end

    if aciertos == #pedidoActual.ingredientes then
        print("¡Perfecto! Arepa entregada.")
        puntos = puntos + 10
        generarNuevoPedido()
    else
        print("Receta incorrecta...")
        seleccionJugador = {} -- El jugador debe empezar la arepa de nuevo
    end
end