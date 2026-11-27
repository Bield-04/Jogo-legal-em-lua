local kamikaze = {}
function kamikaze.new(x, y, sprite, escala)
    return { x = x, y = y, largura = sprite:getWidth() * escala, altura = sprite:getHeight() * escala, velocidade = 180, vida = 1, vidaMax = 1, tipo = "kamikaze" }
end
function kamikaze.update(inim, player, dt)
    local angulo = math.atan2((player.y + player.alturaSprite/2) - (inim.y + inim.altura/2), (player.x + player.larguraSprite/2) - (inim.x + inim.largura/2))
    inim.x = inim.x + math.cos(angulo) * inim.velocidade * dt
    inim.y = inim.y + math.sin(angulo) * inim.velocidade * dt
end
return kamikaze
