local missoes = {}

missoes.concluidas = {
    false, -- Missão 1: Sobreviver até a Onda 5 no Difícil sem usar Bomba
    false, -- Missão 2: Derrotar 20 inimigos no Difícil
    false, -- Missão 3: Chegar na Onda 8 no Difícil usando Escudo pelo menos 1 vez
    false, -- Missão 4: Derrotar o Chefe (Wave 5) no Difícil
    false  -- Missão 5: Alcançar a Onda 10 no Difícil
}

missoes.desumanoLiberado = false

function missoes.load()
    if love.filesystem.getInfo("missoes.txt") then
        local conteudo = love.filesystem.read("missoes.txt")
        local i = 1
        for linha in conteudo:gmatch("[^\r\n]+") do
            if linha == "true" then
                missoes.concluidas[i] = true
            end
            i = i + 1
        end
    end
    missoes.atualizarDesumano()
end

function missoes.salvar()
    local dados = ""
    for i = 1, 5 do
        dados = dados .. tostring(missoes.concluidas[i]) .. "\n"
    end
    love.filesystem.write("missoes.txt", dados)
    missoes.atualizarDesumano()
end

function missoes.atualizarDesumano()
    local todas = true
    for i = 1, 5 do
        if not missoes.concluidas[i] then
            todas = false
            break
        end
    end
    missoes.desumanoLiberado = todas
end

function missoes.verificarProgresso(dificuldadeAtual, ondaAtual, inimigosDerrotadosTotal, usouBombaNessaPartida, usouEscudoNessaPartida, chefeDerrotado)
    if dificuldadeAtual ~= "Dificil" then return end

    -- Missão 1: Chegar na Onda 5 no Difícil sem usar Bomba
    not missoes.concluidas[1] and ondaAtual >= 5 and not usouBombaNessaPartida
    if not missoes.concluidas[1] and ondaAtual >= 5 and not usouBombaNessaPartida then
        missoes.concluidas[1] = true
        missoes.salvar()
    end

    -- Missão 2: Derrotar 20 inimigos no Difícil (acumulado na partida)
    if not missoes.concluidas[2] and inimigosDerrotadosTotal >= 20 then
        missoes.concluidas[2] = true
        missoes.salvar()
    end

    -- Missão 3: Chegar na Onda 8 usando Escudo
    if not missoes.concluidas[3] and ondaAtual >= 8 and usouEscudoNessaPartida then
        missoes.concluidas[3] = true
        missoes.salvar()
    end

    -- Missão 4: Derrotar o Chefe no Difícil
    if not missoes.concluidas[4] and chefeDerrotado then
        missoes.concluidas[4] = true
        missoes.salvar()
    end

    -- Missão 5: Alcançar a Onda 10 no Difícil
    if not missoes.concluidas[5] and ondaAtual >= 10 then
        missoes.concluidas[5] = true
        missoes.salvar()
    end
end

function missoes.reiniciarProgressoPartida()
    return false, false, 0
end

return missoes
