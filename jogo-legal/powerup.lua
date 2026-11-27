local powerup = {}

powerup.lista = {}

function powerup.spawn(x, y)
    local tipos = {"velocidadeTiro", "danoExtra", "escudo", "bomba"}
    local escolhido = tipos[math.random(1, #tipos)]

    table.insert(powerup.lista, {
        x = x,
        y = y,
        largura = 22,
        altura = 22,
        tipo = escolhido
    })
end

function powerup.update(dt, player, inimigoModulo)
    for i = #powerup.lista, 1, -1 do
        local p = powerup.lista[i]

        -- Colisão com o player
        if player.x < p.x + p.largura and
           player.x + player.larguraSprite > p.x and
           player.y < p.y + p.altura and
           player.y + player.alturaSprite > p.y then

            if p.tipo == "velocidadeTiro" then
                player.buffVelocidadeTiro = true
            elseif p.tipo == "danoExtra" then
                player.buffDano = true
            elseif p.tipo == "escudo" then
                player.temEscudo = true
            elseif p.tipo == "bomba" then
                if inimigoModulo and inimigoModulo.lista then
                    inimigoModulo.lista = {}
                    inimigoModulo.inimigosDerrotadosNaOnda = inimigoModulo.inimigosDerrotadosNaOnda + 3
                end
            end

            table.remove(powerup.lista, i)
        end
    end
end

function powerup.draw()
    for _, p in ipairs(powerup.lista) do
        if p.tipo == "velocidadeTiro" then
            love.graphics.setColor(0, 1, 1) -- Azul claro
        elseif p.tipo == "danoExtra" then
            love.graphics.setColor(1, 0.5, 0) -- Laranja
        elseif p.tipo == "escudo" then
            love.graphics.setColor(0.2, 1, 0.2) -- Verde
        else
            love.graphics.setColor(1, 0, 1) -- Roxo/Rosa choque (Bomba)
        end
        love.graphics.rectangle("fill", p.x, p.y, p.largura, p.altura, 4, 4)
    end
    love.graphics.setColor(1, 1, 1)
end

function powerup.reiniciar()
    powerup.lista = {}
end

return powerup
