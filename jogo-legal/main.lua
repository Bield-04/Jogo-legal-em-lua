local player = require("player")
local inimigo = require("inimigo")
local stats = require("stats")
local powerup = require("powerup")
local audio = require("audio")

local estadoAtual = "menu"
local tiros = {}
local highscore = 0

local tiroSprite = nil
local tiroEscala = 0.05
local tiroLargura = 0
local tiroAltura = 0

local screenShakeTempo = 0

function love.load()
    love.window.setTitle("Meu Roguelike em LÖVE2D")

    -- Janela redimensionável com limites seguros
    love.window.setMode(800, 600, {
        resizable = true,
        minwidth = 400,
        minheight = 300
    })

    love.mouse.setVisible(false)

    audio.load()
    player.load()
    inimigo.load()

    tiroSprite = love.graphics.newImage("assets/tiro.jpg")
    tiroLargura = tiroSprite:getWidth() * tiroEscala
    tiroAltura = tiroSprite:getHeight() * tiroEscala

    if love.filesystem.getInfo("highscore.txt") then
        local arquivo = love.filesystem.read("highscore.txt")
        highscore = tonumber(arquivo) or 0
    end
end

function reiniciarJogo()
    player.reiniciar()
    inimigo.reiniciar()
    stats.reiniciar()
    powerup.reiniciar()
    tiros = {}
end

function verificarHighscore()
    local pontuacaoTotal = inimigo.ondaAtual * 10
    if pontuacaoTotal > highscore then
        highscore = pontuacaoTotal
        love.filesystem.write("highscore.txt", tostring(highscore))
    end
end

function love.keypressed(key)
    if estadoAtual == "menu" then
        if key == "1" then
            stats.definirDificuldade("Facil")
            reiniciarJogo()
            stats.aplicarDificuldadeInicial(player)
            estadoAtual = "jogando"
        elseif key == "2" then
            stats.definirDificuldade("Normal")
            reiniciarJogo()
            stats.aplicarDificuldadeInicial(player)
            estadoAtual = "jogando"
        elseif key == "3" then
            stats.definirDificuldade("Dificil")
            reiniciarJogo()
            stats.aplicarDificuldadeInicial(player)
            estadoAtual = "jogando"
        elseif key == "escape" then
            love.event.quit()
        end
    elseif estadoAtual == "jogando" then
        if key == "escape" then
            estadoAtual = "pausado"
        end
    elseif estadoAtual == "pausado" then
        if key == "escape" then
            estadoAtual = "jogando"
        elseif key == "s" then
            estadoAtual = "estatisticas"
        end
    elseif estadoAtual == "estatisticas" then
        if key == "m" then
            stats.colocarTudoMaximo(player)
        elseif key == "escape" then
            estadoAtual = "pausado"
        end
    elseif estadoAtual == "gameover" then
        if key == "r" then
            reiniciarJogo()
            estadoAtual = "jogando"
        elseif key == "m" then
            estadoAtual = "menu"
        end
    elseif estadoAtual == "melhoria" then
        if key == "1" then stats.melhorar("velocidade", player)
        elseif key == "2" then stats.melhorar("vidaExtra", player)
        elseif key == "3" then stats.melhorar("velocidadeTiro", player)
        elseif key == "4" then stats.melhorar("danoTiro", player) end

        if stats.pontosDisponiveis <= 0 then
            estadoAtual = "jogando"
        end
    end
end

function love.mousepressed(mx, my, button)
    if estadoAtual == "jogando" and button == 1 then
        local larguraJanela = love.graphics.getWidth()
        local alturaJanela = love.graphics.getHeight()
        local escalaX = larguraJanela / 800
        local escalaY = alturaJanela / 600

        local jogoMouseX = mx / escalaX
        local jogoMouseY = my / escalaY

        if not player.recarregando and player.municaoAtual > 0 then
            audio.tocarTiro()
            local origemX = player.x + (player.larguraSprite / 2)
            local origemY = player.y + (player.alturaSprite / 2)
            local angulo = math.atan2(jogoMouseY - origemY, jogoMouseX - origemX)

            local velFinal = player.velocidadeTiroBase * (player.buffVelocidadeTiro and 1.5 or 1)
            local danoFinal = player.danoBase * (player.buffDano and 2 or 1)

            table.insert(tiros, {
                x = origemX, y = origemY,
                largura = tiroLargura, altura = tiroAltura,
                vx = math.cos(angulo) * velFinal,
                vy = math.sin(angulo) * velFinal,
                dano = danoFinal
            })

            player.municaoAtual = player.municaoAtual - 1

            if player.municaoAtual <= 0 then
                player.recarregando = true
                player.tempoRecarga = 3.0
            end
        end
    end
end

function love.update(dt)
    if estadoAtual ~= "jogando" then return end

    if screenShakeTempo > 0 then
        screenShakeTempo = screenShakeTempo - dt
    end

    player.update(dt)
    powerup.update(dt, player, inimigo)

    local status = inimigo.update(dt, player, tiros)

    if status == "perdeu_vida" then
        if not player.isDashing then
            if player.temEscudo then
                player.temEscudo = false
                audio.tocarDano()
                screenShakeTempo = 0.2
            else
                audio.tocarDano()
                player.vidas = player.vidas - 1
                screenShakeTempo = 0.2
                if player.vidas <= 0 then
                    verificarHighscore()
                    estadoAtual = "gameover"
                end
            end
        end
    elseif status == "chefe_derrotado" then
        stats.ganharRecompensaBoss()
        estadoAtual = "melhoria"
    end

    for i = #tiros, 1, -1 do
        local tiro = tiros[i]
        tiro.x = tiro.x + tiro.vx * dt
        tiro.y = tiro.y + tiro.vy * dt

        if tiro.x < 0 or tiro.x > 800 or tiro.y < 0 or tiro.y > 600 then
            table.remove(tiros, i)
        end
    end
end

function love.draw()
    local larguraJanela = love.graphics.getWidth()
    local alturaJanela = love.graphics.getHeight()
    local escalaX = larguraJanela / 800
    local escalaY = alturaJanela / 600

    local offsetX, offsetY = 0, 0
    if screenShakeTempo > 0 then
        offsetX = math.random(-5, 5)
        offsetY = math.random(-5, 5)
    end

    love.graphics.push()
    love.graphics.translate(offsetX, offsetY)
    love.graphics.scale(escalaX, escalaY)

    if estadoAtual == "menu" then
        love.graphics.pop()
        love.graphics.push()
        love.graphics.scale(escalaX, escalaY)
        love.graphics.printf("MEU ROGUELIKE EM LOVE2D", 0, 140, 800, "center")
        love.graphics.printf("Highscore: " .. highscore, 0, 180, 800, "center")
        love.graphics.printf("Escolha a Dificuldade para Jogar:", 0, 230, 800, "center")
        love.graphics.printf("[1] Fácil (5 Vidas)", 0, 270, 800, "center")
        love.graphics.printf("[2] Normal (3 Vidas)", 0, 300, 800, "center")
        love.graphics.printf("[3] Difícil (1 Vida)", 0, 330, 800, "center")
        love.graphics.printf("Pressione ESC para Sair", 0, 390, 800, "center")
        love.graphics.pop()
        return
    elseif estadoAtual == "pausado" then
        love.graphics.pop()
        love.graphics.push()
        love.graphics.scale(escalaX, escalaY)
        love.graphics.printf("JOGO PAUSADO", 0, 200, 800, "center")
        love.graphics.printf("Pressione ESC para voltar ao jogo", 0, 250, 800, "center")
        love.graphics.printf("Pressione S para ver Estatísticas e Power-ups", 0, 290, 800, "center")
        love.graphics.pop()
        return
    elseif estadoAtual == "estatisticas" then
        love.graphics.pop()
        love.graphics.push()
        love.graphics.scale(escalaX, escalaY)
        love.graphics.printf("--- SUAS ESTATÍSTICAS E POWER-UPS ---", 0, 100, 800, "center")
        love.graphics.printf("Velocidade (Nível: " .. stats.niveis.velocidade .. "/50)", 0, 160, 800, "center")
        love.graphics.printf("Vida Extra (Nível: " .. stats.niveis.vidaExtra .. "/50)", 0, 200, 800, "center")
        love.graphics.printf("Velocidade do Tiro (Nível: " .. stats.niveis.velocidadeTiro .. "/50)", 0, 240, 800, "center")
        love.graphics.printf("Dano do Tiro (Nível: " .. stats.niveis.danoTiro .. "/50)", 0, 280, 800, "center")

        love.graphics.printf("Status do Escudo: " .. (player.temEscudo and "ATIVO" or "INATIVO"), 0, 340, 800, "center")
        love.graphics.printf("Buff de Velocidade de Tiro: " .. (player.buffVelocidadeTiro and "ATIVO" or "INATIVO"), 0, 370, 800, "center")
        love.graphics.printf("Buff de Dano Extra: " .. (player.buffDano and "ATIVO" or "INATIVO"), 0, 400, 800, "center")

        love.graphics.setColor(1, 1, 0)
        love.graphics.printf("[M] Pressionar para colocar TUDO NO MÁXIMO (50)", 0, 460, 800, "center")
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Pressione ESC para voltar ao Pause", 0, 500, 800, "center")
        love.graphics.pop()
        return
    elseif estadoAtual == "gameover" then
        love.graphics.pop()
        love.graphics.push()
        love.graphics.scale(escalaX, escalaY)
        love.graphics.printf("GAME OVER", 0, 180, 800, "center")
        love.graphics.printf("Onda alcançada: " .. inimigo.ondaAtual, 0, 220, 800, "center")
        love.graphics.printf("Highscore: " .. highscore, 0, 250, 800, "center")
        love.graphics.printf("Pressione R para recomeçar", 0, 300, 800, "center")
        love.graphics.printf("Pressione M para voltar ao Menu", 0, 330, 800, "center")
        love.graphics.pop()
        return
    elseif estadoAtual == "melhoria" then
        love.graphics.pop()
        love.graphics.push()
        love.graphics.scale(escalaX, escalaY)
        love.graphics.printf("CHEFE DERROTADO! ESCOLHA SUAS MELHORIAS", 0, 130, 800, "center")
        love.graphics.printf("Pontos disponíveis: " .. stats.pontosDisponiveis, 0, 180, 800, "center")
        love.graphics.printf("[1] Aumentar Velocidade (Nível: " .. stats.niveis.velocidade .. "/50)", 0, 240, 800, "center")
        love.graphics.printf("[2] Ganhar Vida Extra (Nível: " .. stats.niveis.vidaExtra .. "/50)", 0, 280, 800, "center")
        love.graphics.printf("[3] Velocidade do Tiro (Nível: " .. stats.niveis.velocidadeTiro .. "/50)", 0, 320, 800, "center")
        love.graphics.printf("[4] Dano do Tiro (Nível: " .. stats.niveis.danoTiro .. "/50)", 0, 360, 800, "center")
        love.graphics.pop()
        return
    end

    player.draw()
    inimigo.draw()
    powerup.draw()

    for _, tiro in ipairs(tiros) do
        love.graphics.draw(tiroSprite, tiro.x, tiro.y, 0, tiroEscala, tiroEscala)
    end

    love.graphics.pop()

    -- HUD e elementos da interface
    love.graphics.push()
    love.graphics.scale(escalaX, escalaY)

    love.graphics.print("Vida:", 20, 20)
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", 60, 20, 150, 16, 4, 4)
    love.graphics.setColor(1, 0, 0)
    local larguraVidaAtual = math.max(0, (player.vidas / player.vidasMax) * 150)
    love.graphics.rectangle("fill", 60, 20, larguraVidaAtual, 16, 4, 4)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(player.vidas .. "/" .. player.vidasMax, 65, 20)

    love.graphics.print("Onda: " .. inimigo.ondaAtual, 20, 45)

    if player.temEscudo then
        love.graphics.setColor(0.2, 1, 0.2)
        love.graphics.print("STATUS: ESCUDO ATIVO", 20, 65)
        love.graphics.setColor(1, 1, 1)
    end

    if inimigo.tipoFase == "normal" then
        love.graphics.print("Inimigos restantes: " .. (inimigo.metaInimigosOnda - inimigo.inimigosDerrotadosNaOnda), 20, 85)
    end

    if player.recarregando then
        love.graphics.setColor(1, 0.3, 0.3)
        love.graphics.print("RECARREGANDO... (" .. string.format("%.1f", player.tempoRecarga) .. "s)", 20, 105)
    else
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("Munição: " .. player.municaoAtual .. "/" .. player.municaoMax .. " (R para recarregar)", 20, 105)
    end

    if player.dashCooldown <= 0 then
        love.graphics.setColor(0, 1, 0)
        love.graphics.print("Dash (ESPAÇO): PRONTO", 20, 125)
    else
        love.graphics.setColor(0.5, 0.5, 0.5)
        love.graphics.print("Dash Recarregando...", 20, 125)
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.pop()

    -- Mira do mouse perfeitamente calibrada com a escala da janela
    love.graphics.push()
    love.graphics.scale(escalaX, escalaY)
    local mx, my = love.mouse.getPosition()
    local jogoMouseX = mx / escalaX
    local jogoMouseY = my / escalaY

    love.graphics.setColor(0, 1, 0)
    love.graphics.circle("line", jogoMouseX, jogoMouseY, 10)
    love.graphics.line(jogoMouseX - 15, jogoMouseY, jogoMouseX + 15, jogoMouseY)
    love.graphics.line(jogoMouseX, jogoMouseY - 15, jogoMouseX, jogoMouseY + 15)
    love.graphics.setColor(1, 1, 1)
    love.graphics.pop()
end
