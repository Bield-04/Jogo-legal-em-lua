local audio = require("audio")
local player = {}

player.x = 100
player.y = 100
player.velocidade = 200
player.escala = 0.15
player.vidas = 3
player.sprite = nil
player.larguraSprite = 0
player.alturaSprite = 0

player.danoBase = 1
player.velocidadeTiroBase = 500
player.buffVelocidadeTiro = false
player.buffDano = false
player.temEscudo = false

player.dashCooldown = 0
player.duracaoDash = 0
player.isDashing = false
player.dashVx = 0
player.dashVy = 0

player.rastro = {}

player.municaoMax = 100
player.municaoAtual = 100
player.recarregando = false
player.tempoRecarga = 0

function player.load()
    player.sprite = love.graphics.newImage("assets/player.jpeg")
    player.larguraSprite = player.sprite:getWidth() * player.escala
    player.alturaSprite = player.sprite:getHeight() * player.escala
end

function player.update(dt)
    if player.recarregando then
        player.tempoRecarga = player.tempoRecarga - dt
        if player.tempoRecarga <= 0 then
            player.municaoAtual = player.municaoMax
            player.recarregando = false
        end
    end

    if love.keyboard.isDown("r") and not player.recarregando and player.municaoAtual < player.municaoMax then
        player.recarregando = true
        player.tempoRecarga = 3.0
    end

    if player.dashCooldown > 0 then
        player.dashCooldown = player.dashCooldown - dt
    end

    if player.isDashing then
        player.duracaoDash = player.duracaoDash - dt
        player.x = player.x + player.dashVx * dt
        player.y = player.y + player.dashVy * dt

        table.insert(player.rastro, {x = player.x, y = player.y, alpha = 0.6})

        if player.duracaoDash <= 0 then
            player.isDashing = false
        end
    else
        local dx, dy = 0, 0
        if love.keyboard.isDown("d") or love.keyboard.isDown("right") then dx = 1 end
        if love.keyboard.isDown("a") or love.keyboard.isDown("left") then dx = -1 end
        if love.keyboard.isDown("s") or love.keyboard.isDown("down") then dy = 1 end
        if love.keyboard.isDown("w") or love.keyboard.isDown("up") then dy = -1 end

        if love.keyboard.isDown("space") and player.dashCooldown <= 0 and (dx ~= 0 or dy ~= 0) then
            audio.tocarDash()
            player.isDashing = true
            player.duracaoDash = 0.20
            player.dashCooldown = 0.8
            local tamanho = math.sqrt(dx*dx + dy*dy)
            player.dashVx = (dx / tamanho) * 900
            player.dashVy = (dy / tamanho) * 900
        else
            player.x = player.x + dx * player.velocidade * dt
            player.y = player.y + dy * player.velocidade * dt
        end
    end

    for i = #player.rastro, 1, -1 do
        local r = player.rastro[i]
        r.alpha = r.alpha - dt * 4
        if r.alpha <= 0 then
            table.remove(player.rastro, i)
        end
    end

    if player.x < 0 then player.x = 0 end
    if player.x > 800 - player.larguraSprite then player.x = 800 - player.larguraSprite end
    if player.y < 0 then player.y = 0 end
    if player.y > 600 - player.alturaSprite then player.y = 600 - player.alturaSprite end
end

function player.draw()
    for _, r in ipairs(player.rastro) do
        love.graphics.setColor(0.5, 0.8, 1, r.alpha)
        love.graphics.draw(player.sprite, r.x, r.y, 0, player.escala, player.escala)
    end

    if player.isDashing then
        love.graphics.setColor(0.5, 0.8, 1, 0.6)
    else
        love.graphics.setColor(1, 1, 1)
    end
    love.graphics.draw(player.sprite, player.x, player.y, 0, player.escala, player.escala)

    -- Desenha o escudo ao redor do player se ele estiver ativo
    if player.temEscudo then
        love.graphics.setColor(0, 1, 0, 0.6)
        love.graphics.circle("line", player.x + player.larguraSprite/2, player.y + player.alturaSprite/2, 35)
    end

    love.graphics.setColor(1, 1, 1)
end

function player.reiniciar()
    player.x = 100
    player.y = 100
    player.vidas = 3
    player.velocidade = 200
    player.danoBase = 1
    player.velocidadeTiroBase = 500
    player.buffVelocidadeTiro = false
    player.buffDano = false
    player.temEscudo = false
    player.dashCooldown = 0
    player.isDashing = false
    player.rastro = {}
    player.municaoAtual = 30
    player.recarregando = false
    player.tempoRecarga = 0
end

return player
