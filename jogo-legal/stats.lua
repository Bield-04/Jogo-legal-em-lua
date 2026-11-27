local stats = {}

stats.dificuldade = "Normal"
stats.pontosDisponiveis = 0
stats.niveis = {
    velocidade = 0,
    vidaExtra = 0,
    velocidadeTiro = 0,
    danoTiro = 0
}

function stats.definirDificuldade(nivel)
    stats.dificuldade = nivel
end

function stats.aplicarDificuldadeInicial(player)
    if stats.dificuldade == "Facil" then
        player.vidas = 5
        player.vidasMax = 5
    elseif stats.dificuldade == "Normal" then
        player.vidas = 3
        player.vidasMax = 3
    elseif stats.dificuldade == "Dificil" then
        player.vidas = 1
        player.vidasMax = 1
    end
end

function stats.melhorar(tipo, player)
    if stats.pontosDisponiveis > 0 then
        if tipo == "velocidade" and stats.niveis.velocidade < 50 then
            stats.niveis.velocidade = stats.niveis.velocidade + 1
            player.velocidade = player.velocidade + 10
            stats.pontosDisponiveis = stats.pontosDisponiveis - 1
        elseif tipo == "vidaExtra" and stats.niveis.vidaExtra < 50 then
            stats.niveis.vidaExtra = stats.niveis.vidaExtra + 1
            player.vidas = player.vidas + 1
            player.vidasMax = player.vidasMax + 1
            stats.pontosDisponiveis = stats.pontosDisponiveis - 1
        elseif tipo == "velocidadeTiro" and stats.niveis.velocidadeTiro < 50 then
            stats.niveis.velocidadeTiro = stats.niveis.velocidadeTiro + 1
            player.buffVelocidadeTiro = true
            stats.pontosDisponiveis = stats.pontosDisponiveis - 1
        elseif tipo == "danoTiro" and stats.niveis.danoTiro < 50 then
            stats.niveis.danoTiro = stats.niveis.danoTiro + 1
            player.buffDano = true
            stats.pontosDisponiveis = stats.pontosDisponiveis - 1
        end
    end
end

-- Função para colocar tudo no máximo (Nível 50) de uma vez só!
function stats.colocarTudoMaximo(player)
    local quantoFaltaVel = 50 - stats.niveis.velocidade
    player.velocidade = player.velocidade + (quantoFaltaVel * 10)
    stats.niveis.velocidade = 50

    local quantoFaltaVida = 50 - stats.niveis.vidaExtra
    player.vidas = player.vidas + quantoFaltaVida
    player.vidasMax = player.vidasMax + quantoFaltaVida
    stats.niveis.vidaExtra = 50

    stats.niveis.velocidadeTiro = 50
    player.buffVelocidadeTiro = true

    stats.niveis.danoTiro = 50
    player.buffDano = true

    stats.pontosDisponiveis = 0
end

function stats.ganharRecompensaBoss()
    stats.pontosDisponiveis = stats.pontosDisponiveis + 2
end

function stats.reiniciar()
    stats.pontosDisponiveis = 0
    stats.niveis = { velocidade = 0, vidaExtra = 0, velocidadeTiro = 0, danoTiro = 0 }
end

return stats
