local audio = {}

audio.musicaFundo = nil
audio.somTiro = nil
audio.somDash = nil
audio.somDano = nil
audio.somChef = nil

function audio.load()
    audio.somTiro = love.audio.newSource("musicas-e-efeitos-sonoros/tiro-player.wav", "static")
    audio.somTiro:setVolume(0.3) -- Diminui o volume do tiro (1.0 é o máximo, 0.0 é mudo)

    audio.somDash = love.audio.newSource("musicas-e-efeitos-sonoros/dash.wav", "static")
    audio.somDano = love.audio.newSource("musicas-e-efeitos-sonoros/dano.mp3", "static")
    audio.somChef = love.audio.newSource("musicas-e-efeitos-sonoros/energchef.wav", "static")

    audio.musicaFundo = love.audio.newSource("musicas-e-efeitos-sonoros/maneirex.mp3", "stream")
    audio.musicaFundo:setLooping(true)
    audio.musicaFundo:setVolume(0.5)

    love.audio.play(audio.musicaFundo)
end

function audio.tocarTiro()
    audio.somTiro:stop()
    audio.somTiro:play()
end

function audio.tocarDash()
    audio.somDash:stop()
    audio.somDash:play()
end

function audio.tocarDano()
    audio.somDano:stop()
    audio.somDano:play()
end

function audio.tocarChef()
    audio.somChef:stop()
    audio.somChef:play()
end

return audio
