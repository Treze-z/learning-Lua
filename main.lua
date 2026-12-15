
-- love.load()
-- love.update(dt)
-- love.draw()
local utf8 = require("utf8")
local points_player1 = 0
local points_player2 = 0
local scorefont
local winner
local speedmultiplier = 1.05
local server = "player1"
local gameState = "menu"
local player1Name = ""
local player2Name = ""
local selectedPlayer = "player1"

function love.load() -- inicializa o jogo
    players = 
    {   
        player1 = {x = 30, y = 150, width = 15, height = 130, speed = 350},
        player2 = {x = 750, y = 150, width = 15, height = 130, speed = 350}
    }

    ball =
    {
        x = 400, y = 300, width = 15, height = 15, speedx = 200, speedy = 100
    } 
    titleFont = love.graphics.newFont(48) -- fontes do título e instrução de começar com a cor do background
    gameStartFont = love.graphics.newFont(20)
    scorefont = love.graphics.newFont(32)
    love.graphics.setBackgroundColor(0, 0, 0.502, 1)
    love.window.setTitle("Lua Pong") -- título da janela do LOVE
end

function love.keypressed(key) -- detecta quando uma tecla é pressionada, atualmente o esc para reiniciar e o Tab para alternar a seleção de player na hora de nomear
    if key == "escape" then
        points_player1 = 0
        points_player2 = 0
        winner = nil
        ball.x = 400
        ball.y = 300
        ball.speedx = 200
        ball.speedy = 100
        players.player1.y = 150
        players.player2.y = 150
        server = "player1"
        gameState = "playing"
    elseif key == "tab" and gameState == "menu" then
        if selectedPlayer == "player1" then
            selectedPlayer = "player2"
        else 
            selectedPlayer = "player1"
        end
    end
    if key == "backspace" and gameState == "menu" then
        if selectedPlayer == "player1" and player1Name ~= "" then
            local lastCPlayer1 = utf8.offset(player1Name, -1) -- encontra a posição de último caractere para apagar o nome
            local player1NewName = string.sub(player1Name, 1, lastCPlayer1 -1)
            player1Name = player1NewName
        elseif selectedPlayer == "player2" and player2Name ~= "" then
            local lastCPlayer2 = utf8.offset(player2Name, -1)
            local player2NewName = string.sub(player2Name, 1, lastCPlayer2 -1)
            player2Name = player2NewName
        end
    end
    if key == "p" and gameState == "playing" then
        gameState = "paused"
    elseif key == "p" and gameState == "paused" then
        gameState = "playing"
    end
end

function love.textinput(text) -- recebe os inputs dos usuários para nomes dos jogadores
    if selectedPlayer == "player1" and gameState == "menu" then
        player1Name = player1Name..text
    elseif selectedPlayer == "player2" and gameState == "menu" then
        player2Name = player2Name..text
    end
end

function love.draw() -- desenha os elementos na tela
    if gameState == "playing" or gameState == "paused" then
        love.graphics.setColor(1, 0.8196, 0.4) -- cor do player 1
        love.graphics.rectangle("fill", players.player1.x, players.player1.y, players.player1.width, players.player1.height) -- desenha um retângulo do player 1
        love.graphics.setColor(0.9569, 0.6353, 0.3804) -- cor do player 2
        love.graphics.rectangle("fill", players.player2.x, players.player2.y, players.player2.width, players.player2.height) -- desenha um retângulo do player 2
        love.graphics.setColor(1, 1, 1) -- cor da bola
        love.graphics.circle("fill", ball.x, ball.y, ball.width/2) -- desenha a bola
        love.graphics.setFont(scorefont) 
        local pointsP1Width = scorefont:getWidth(tostring(points_player1))
        local pointsP2Width = scorefont:getWidth(tostring(points_player2))
        local pointsP1Space = 300 - pointsP1Width / 2 -- adapta a pontuação a uma parte da tela, a divisão sempre acontece primeiro em Lua
        local pointsP2Space = 480 - pointsP2Width / 2
        local player1NameWidth = scorefont:getWidth(player1Name)
        local player2NameWidth = scorefont:getWidth(player2Name)
        local player1NPosition = 300 - player1NameWidth / 2
        local player2NPosition = 480 - player2NameWidth / 2
        love.graphics.print(player1Name, player1NPosition, 20) -- posição dos nomes
        love.graphics.print(player2Name, player2NPosition, 20)
        love.graphics.print(tostring(points_player1), pointsP1Space, 55) -- posição do placar
        love.graphics.print(tostring(points_player2), pointsP2Space, 55)
        if winner == "player1" then -- condição de mensagem de vitória
            love.graphics.print("Player 1 venceu!", 400, 300)
        elseif winner == "player2" then
            love.graphics.print("Player 2 venceu!", 400, 300)
        end
    elseif gameState == "menu" then
        love.graphics.setFont(scorefont)
        local player1Width = scorefont:getWidth("Player 1 Name: "..player1Name)
        local player1Space = (800 - player1Width) / 2
        love.graphics.print("Player 1 Name: "..player1Name, player1Space, 340)
        local player2Width = scorefont:getWidth("Player 2 Name: "..player2Name)
        local player2Space = (800 - player2Width) / 2
        love.graphics.print("Player 2 Name: "..player2Name, player2Space, 380)
        local playerIndicatorWidth = scorefont:getWidth(">")
        if selectedPlayer == "player1" then
            love.graphics.print(">", player1Space - playerIndicatorWidth, 340)
        else
            love.graphics.print(">", player2Space - playerIndicatorWidth, 380)
        end
        love.graphics.setFont(titleFont)
        local titleWidth = titleFont:getWidth("Lua Pong")
        local pongTitle = (800 - titleWidth) / 2 -- obtem a largura do texto para centralizar, o love.graphics.print tem o X como início da escrita
        love.graphics.print("Lua Pong", pongTitle, 240)
        love.graphics.setFont(gameStartFont)
        local startWidth = gameStartFont:getWidth("Press ESC to start the game!")
        local startGame = (800 - startWidth) / 2
        love.graphics.print("Press ESC to start the game!", startGame, 300)
    end
    if gameState == "paused" then
        love.graphics.setFont(titleFont)
        local pauseWidth = titleFont:getWidth("PAUSED")
        local pausePosition = (800 - pauseWidth) / 2
        love.graphics.print("PAUSED", pausePosition, 240)
        love.graphics.setFont(gameStartFont)
        local pressPWidth = gameStartFont:getWidth("Press P to resume.")
        local pressPResume = (800 - pressPWidth) / 2
        love.graphics.print("Press P to resume.", pressPResume, 300)
    end
end

function love.update(dt)
    -- condição de verificação do ganhador

    if winner ~= nil or gameState ~= "playing" then
        return -- encerra o update de love.update
    end

    -- controle dos jogadores

    if love.keyboard.isDown("w") then
        players.player1.y = players.player1.y - players.player1.speed * dt
    elseif love.keyboard.isDown("s") then
        players.player1.y = players.player1.y + players.player1.speed * dt
    end
    -- nesse código aqui, caso os dois botões forem pressionado, o que acontece? testar em seguida
    -- testado, o que acontece é que ao pressionar os dois ao mesmo tempo ele sempre responde ao primeiro if, no caso sempre sobe, problema para ser resolvido depois

    if love.keyboard.isDown("up") then
        players.player2.y = players.player2.y - players.player2.speed * dt
    elseif love.keyboard.isDown("down") then
        players.player2.y = players.player2.y + players.player2.speed * dt
    end

    -- limitação das barras para não sairem da tela

    love.graphics.getHeight() -- pega a altura da tela
    
    players.player1.y = math.max(players.player1.y, 0) -- limita a posição da barra do player 1 para não sair da tela
    players.player1.y = math.min(players.player1.y, love.graphics.getHeight() - players.player1.height) -- limita a posição da barra do player 1 para não sair da tela

    players.player2.y = math.max(players.player2.y, 0)
    players.player2.y = math.min(players.player2.y, love.graphics.getHeight() - players.player2.height)

    -- movimentação da bola
    -- atualmente ela está caindo para a direita e para baixo 
    -- negativei a speed x dela e agora está indo para a esquerda
    -- diminui a speed y dela e agora está indo mais para cima

    ball.x = ball.x + ball.speedx * dt
    ball.y = ball.y + ball.speedy * dt

    -- colisão da bola com as paredes

    if ball.y >= 592.5 then
        ball.speedy = -ball.speedy
    elseif ball.y <= 7.5 then
        ball.speedy = -ball.speedy
    end

    -- colisão da bola com as barras

    if ball.x - ball.width/2 <= players.player1.x + players.player1.width and ball.x + ball.width/2 >= players.player1.x -- condição horizontal da barra do player 1
    and ball.y + ball.height/2 >= players.player1.y and ball.y - ball.height/2 <= players.player1.y + players.player1.height -- condição vertical da barra do player 1
    and ball.speedx < 0
        then 
        ball.speedx = -ball.speedx -- inverte a direção da bola
        ball.speedx = ball.speedx * speedmultiplier -- aumenta a velocidade em 5% por colisão
        ball.speedy = ball.speedy * speedmultiplier
    end

    if ball.x - ball.width/2 <= players.player2.x + players.player2.width and ball.x + ball.width/2 >= players.player2.x -- condição horizontal da barra do player 2
    and ball.y + ball.height/2 >= players.player2.y and ball.y - ball.height/2 <= players.player2.y + players.player2.height -- condição vertical da barra do player 2
    and ball.speedx > 0
        then 
        ball.speedx = -ball.speedx
        ball.speedx = ball.speedx * speedmultiplier
        ball.speedy = ball.speedy * speedmultiplier
    end

    -- sistema de pontuação e win con do tênis de mesa

    if ball.x + ball.width/2 <= 0 -- bola ultrapassa o lado esquerdo
        then
        points_player2 = points_player2 + 1
            if (points_player1 + points_player2) % 2 == 0 or points_player1 + points_player2 >= 20 then -- sistema de saque do tênis de mesa / dois pra cada começando com o player 1 e ao chegar no 10 a 10 é um pra cada
                if server == "player1" then
                    server = "player2"
                else
                     server = "player1"
                end
            end
        if (server == "player1") then -- alternânica de saque
            ball.speedx = 200
            ball.speedy = -10
        else 
            ball.speedx = -200
            ball.speedy = 20
        end
        if points_player2 >= 11 and points_player2 >= points_player1 + 2
        then
            winner = "player2"
        else
            ball.x = 400
            ball.y = 300
        end
    end

    if ball.x - ball.width/2 >= 800 -- bola ultrapassa o lado direito
        then
        points_player1 = points_player1 + 1
            if (points_player1 + points_player2) % 2 == 0 or points_player1 + points_player2 >= 20 then
                if server == "player1" then
                    server = "player2"
                else
                     server = "player1"
                end
            end
        if (server == "player1") then
            ball.speedx = 200
            ball.speedy = -10
        else 
            ball.speedx = -200
            ball.speedy = 20
        end
        if points_player1 >= 11 and points_player1 >= points_player2 + 2
        then
            winner = "player1"
        else
            ball.x = 400
            ball.y = 300
        end
    end
end

