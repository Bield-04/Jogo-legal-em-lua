local atirador = {}
function atirador.new(x, y, sprite, escala)
    return { x = x, y = y, largura = sprite:getWidth() * escala, altura = sprite:getHeight() * escala, velocidade = 60, vida = 3, vidaMax = 3, tipo = "atirador", tempoTiro = 0 }
end
function atirador.update(inim, player, dt, listaProjeteisInimigos)
    local distancia = math.sqrt((player.x - inim.x)^2 + (player.y - inim.y)^2)
    if distancia > 250 then
        local angulo = math.atan2(player.y - inim.y, player.x - inim.x)
        inim.x = inim.x + math.cos(angulo) * inim.velocidade * dt
        inim.y = inim.y + math.sin(angulo) * inim.velocidade * dt
    else
        inim.tempoTiro = inim.tempoTiro + dt
        if inim.tempoTiro >= 2.0 then
            inim.tempoTiro = 0
            local angulo = math.atan2(player.y - inim.y, player.x - inim.x)
            table.insert(listaProjeteisInimigos, { x = inim.x, y = inim.y, vx = math.cos(angulo) * 200, vy = math.sin(angulo) * 200 })
        end
    end
end
return atirador
