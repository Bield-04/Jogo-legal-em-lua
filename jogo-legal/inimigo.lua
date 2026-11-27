local powerup = require("powerup")
local inimigoComum = require("inimigos.comum")
local inimigoAtirador = require("inimigos.atirador")
local inimigoKamikaze = require("inimigos.kamikaze")
local audio = require("audio")

local inimigo = {}

inimigo.lista = {}
inimigo.projetseisBoss = {}
inimigo.projetseisInimigos = {}
inimigo.tempoSpawn = 0
inimigo.intervaloSpawn = 2

inimigo.ondaAtual = 1
inimigo.inimigosDerrotadosNaOnda = 0
inimigo.metaInimigosOnda = 6
inimigo.tipoFase = "normal"

inimigo.chefeEstado = "atacando"
inimigo.tempoEstadoChefe = 0
inimigo.tempoTiroChefe = 0
inimigo.vidaChefe = 25
inimigo.vidaMaxChefe = 25

-- Sprites separados para cada tipo de inimigo
inimigo.spriteComum = nil
inimigo.spriteAtirador = nil
inimigo.spriteKamikaze = nil
inimigo.spriteBoss = nil

inimigo.escala = 0.15
inimigo.escalaBoss = 0.25 -- Você pode aumentar ou diminuir o tamanho do chefe mexendo aqui!
inimigo.larguraSprite = 0
inimigo.alturaSprite = 0

function inimigo.load()
    inimigo.spriteComum = love.graphics.newImage("assets/inimigo-comum.jpg")
    inimigo.spriteAtirador = love.graphics.newImage("assets/atirador.jpg")
    inimigo.spriteKamikaze = love.graphics.newImage("assets/kamikaze.jpeg")
    inimigo.spriteBoss = love.graphics.newImage("assets/Boos1.jpg")

    inimigo.larguraSprite = inimigo.spriteComum:getWidth() * inimigo.escala
    inimigo.alturaSprite = inimigo.spriteComum:getHeight() * inimigo.escala
end

function inimigo.update(dt, player, tiros)
    if inimigo.tipoFase == "boss" then
        inimigo.tempoEstadoChefe = inimigo.tempoEstadoChefe + dt

        if inimigo.chefeEstado == "atacando" then
            inimigo.tempoTiroChefe = inimigo.tempoTiroChefe + dt
            if inimigo.tempoTiroChefe >= 1.0 then
                inimigo.tempoTiroChefe = 0
                audio.tocarChef()
                local angulo = math.atan2(player.y - 120, player.x - 360)
                table.insert(inimigo.projetseisBoss, {
                    x = 380, y = 140, raio = 12,
                    vx = math.cos(angulo) * 320, vy = math.sin(angulo) * 320
                })
            end

            if inimigo.tempoEstadoChefe >= 5 then
                inimigo.chefeEstado = "cansado"
                inimigo.tempoEstadoChefe = 0
            end
        elseif inimigo.chefeEstado == "cansado" then
            if inimigo.tempoEstadoChefe >= 4 then
                inimigo.chefeEstado = "atacando"
                inimigo.tempoEstadoChefe = 0
                inimigo.tempoTiroChefe = 0
            end
        end

        for i = #inimigo.projetseisBoss, 1, -1 do
            local p = inimigo.projetseisBoss[i]
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt

            if player.x < p.x + p.raio and player.x + player.larguraSprite > p.x - p.raio and
               player.y < p.y + p.raio and player.y + player.alturaSprite > p.y - p.raio then
                table.remove(inimigo.projetseisBoss, i)
                return "perdeu_vida"
            end

            if p.x < -50 or p.x > 850 or p.y < -50 or p.y > 650 then
                table.remove(inimigo.projetseisBoss, i)
            end
        end

        -- Posição fixa do chefe na tela
        local bossX = 330
        local bossY = 100
        local bossLargura = inimigo.spriteBoss:getWidth() * inimigo.escalaBoss
        local bossAltura = inimigo.spriteBoss:getHeight() * inimigo.escalaBoss

        -- Colisão dos tiros do player com o chefe
        for j = #tiros, 1, -1 do
            local tiro = tiros[j]
            if tiro.x < bossX + bossLargura and tiro.x + tiro.largura > bossX and
               tiro.y < bossY + bossAltura and tiro.y + tiro.altura > bossY then
                table.remove(tiros, j)
                if inimigo.chefeEstado == "cansado" then
                    inimigo.vidaChefe = inimigo.vidaChefe - tiro.dano
                    if inimigo.vidaChefe <= 0 then
                        inimigo.ondaAtual = inimigo.ondaAtual + 1
                        inimigo.tipoFase = "normal"
                        inimigo.projetseisBoss = {}
                        inimigo.vidaMaxChefe = inimigo.vidaMaxChefe + 15
                        inimigo.vidaChefe = inimigo.vidaMaxChefe
                        return "chefe_derrotado"
                    end
                end
                break
            end
        end
        return "continuar"
    end

    inimigo.tempoSpawn = inimigo.tempoSpawn + dt
    if inimigo.tempoSpawn >= inimigo.intervaloSpawn then
        inimigo.tempoSpawn = 0
        local lado = math.random(1, 4)
        local ex, ey = 0, 0
        if lado == 1 then ex = math.random(0, 800); ey = -30
        elseif lado == 2 then ex = math.random(0, 800); ey = 630
        elseif lado == 3 then ex = -30; ey = math.random(0, 600)
        else ex = 830; ey = math.random(0, 600) end

        local sorteio = math.random(1, 3)
        local novoInimigo
        if sorteio == 1 then
            novoInimigo = inimigoComum.new(ex, ey, inimigo.spriteComum, inimigo.escala)
        elseif sorteio == 2 then
            novoInimigo = inimigoAtirador.new(ex, ey, inimigo.spriteAtirador, inimigo.escala)
        else
            novoInimigo = inimigoKamikaze.new(ex, ey, inimigo.spriteKamikaze, inimigo.escala)
        end

        table.insert(inimigo.lista, novoInimigo)
    end

    for i = #inimigo.projetseisInimigos, 1, -1 do
        local p = inimigo.projetseisInimigos[i]
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt

        if player.x < p.x + 8 and player.x + player.larguraSprite > p.x - 8 and
           player.y < p.y + 8 and player.y + player.alturaSprite > p.y - 8 then
            table.remove(inimigo.projetseisInimigos, i)
            return "perdeu_vida"
        end

        if p.x < -50 or p.x > 850 or p.y < -50 or p.y > 650 then
            table.remove(inimigo.projetseisInimigos, i)
        end
    end

    for i = #inimigo.lista, 1, -1 do
        local inim = inimigo.lista[i]

        if inim then
            if inim.tipo == "atirador" then
                inimigoAtirador.update(inim, player, dt, inimigo.projetseisInimigos)
            elseif inim.tipo == "kamikaze" then
                inimigoKamikaze.update(inim, player, dt)
            else
                inimigoComum.update(inim, player, dt)
            end

            if player.x < inim.x + inim.largura and player.x + player.larguraSprite > inim.x and
               player.y < inim.y + inim.altura and player.y + player.alturaSprite > inim.y then
                table.remove(inimigo.lista, i)
                return "perdeu_vida"
            end

            for j = #tiros, 1, -1 do
                local tiro = tiros[j]
                if tiro and tiro.x < inim.x + inim.largura and tiro.x + tiro.largura > inim.x and
                   tiro.y < inim.y + inim.altura and tiro.y + tiro.altura > inim.y then

                    table.remove(tiros, j)
                    inim.vida = inim.vida - tiro.dano

                    if inim.vida <= 0 then
                        table.remove(inimigo.lista, i)

                        if math.random() < 0.3 then
                            powerup.spawn(inim.x, inim.y)
                        end

                        inimigo.inimigosDerrotadosNaOnda = inimigo.inimigosDerrotadosNaOnda + 1

                        if inimigo.inimigosDerrotadosNaOnda >= inimigo.metaInimigosOnda then
                            inimigo.inimigosDerrotadosNaOnda = 0
                            if inimigo.ondaAtual % 5 == 0 then
                                inimigo.lista = {}
                                inimigo.tipoFase = "boss"
                                inimigo.chefeEstado = "atacando"
                                inimigo.tempoEstadoChefe = 0
                            else
                                inimigo.ondaAtual = inimigo.ondaAtual + 1
                            end
                        end
                    end
                    break
                end
            end
        end
    end

    return "continuar"
end

function inimigo.draw()
    if inimigo.tipoFase == "boss" then
        if inimigo.chefeEstado == "atacando" then
            love.graphics.setColor(1, 0.3, 0.3)
            love.graphics.printf("CHEFE ATACANDO! DESVIE DA ENERGIA!", 0, 40, 800, "center")
        else
            love.graphics.setColor(0.3, 1, 0.3)
            love.graphics.printf("CHEFE CANSADO! ATIRE AGORA!", 0, 40, 800, "center")
        end

        -- Desenha o chefe centralizado usando a escala nova
        love.graphics.draw(inimigo.spriteBoss, 330, 100, 0, inimigo.escalaBoss, inimigo.escalaBoss)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Vida do Chefe: " .. inimigo.vidaChefe .. "/" .. inimigo.vidaMaxChefe, 0, 70, 800, "center")

        love.graphics.setColor(0.3, 0.3, 0.3)
        love.graphics.rectangle("fill", 250, 25, 300, 12)
        love.graphics.setColor(1, 0, 0)
        local larguraBarraBoss = (inimigo.vidaChefe / inimigo.vidaMaxChefe) * 300
        love.graphics.rectangle("fill", 250, 25, larguraBarraBoss, 12)
        love.graphics.setColor(1, 1, 1)

        love.graphics.setColor(1, 0, 1)
        for _, p in ipairs(inimigo.projetseisBoss) do
            love.graphics.circle("fill", p.x, p.y, p.raio)
        end
        love.graphics.setColor(1, 1, 1)
    else
        for _, inim in ipairs(inimigo.lista) do
            if inim then
                love.graphics.setColor(1, 1, 1)
                if inim.tipo == "kamikaze" then
                    love.graphics.draw(inimigo.spriteKamikaze, inim.x, inim.y, 0, inimigo.escala, inimigo.escala)
                elseif inim.tipo == "atirador" then
                    love.graphics.draw(inimigo.spriteAtirador, inim.x, inim.y, 0, inimigo.escala, inimigo.escala)
                else
                    love.graphics.draw(inimigo.spriteComum, inim.x, inim.y, 0, inimigo.escala, inimigo.escala)
                end

                local larguraBarra = inim.largura
                local alturaBarra = 4
                local porcentagemVida = inim.vida / inim.vidaMax

                love.graphics.setColor(0, 0, 0, 0.7)
                love.graphics.rectangle("fill", inim.x, inim.y - 8, larguraBarra, alturaBarra)
                love.graphics.setColor(0, 1, 0)
                love.graphics.rectangle("fill", inim.x, inim.y - 8, larguraBarra * porcentagemVida, alturaBarra)
            end
        end
        love.graphics.setColor(1, 1, 1)

        love.graphics.setColor(0, 1, 1)
        for _, p in ipairs(inimigo.projetseisInimigos) do
            love.graphics.circle("fill", p.x, p.y, 6)
        end
        love.graphics.setColor(1, 1, 1)
    end
end

function inimigo.reiniciar()
    inimigo.lista = {}
    inimigo.projetseisBoss = {}
    inimigo.projetseisInimigos = {}
    inimigo.ondaAtual = 1
    inimigo.inimigosDerrotadosNaOnda = 0
    inimigo.tipoFase = "normal"
    inimigo.vidaMaxChefe = 25
    inimigo.vidaChefe = 25
    inimigo.chefeEstado = "atacando"
end

return inimigo
