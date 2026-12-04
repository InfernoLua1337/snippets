local VIDEO_URL = "https://github.com/InfernoLua1337/snippets/raw/refs/heads/main/bird.mp4"
local AUDIO_URL = "https://github.com/InfernoLua1337/snippets/raw/refs/heads/main/3c5ade68c2c241a.mp3"

local html, snd, timestart, step

local function switchStep(f)
    timestart = CurTime()
    step = f
end

local function getTimeGoing()
    return CurTime() - timestart
end

local function cleanup()
    if IsValid(html) then
        html:Remove()
        html = nil
    end
    if IsValid(snd) then
        snd:Stop()
        snd = nil
    end
    hook.Remove("DrawOverlay", "stepbystepiwillbecomeachampion")
end

local function fadeOut()
    local tg = getTimeGoing()

    if tg < 2 then
        surface.SetDrawColor(0, 0, 0, (1 - tg / 2) * 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    else
        switchStep()
        cleanup()
    end
end

local function main()
    -- Ждём окончания видео (вызов gmod.onVideoEnded из JS)
end

local function fadeIn()
    local tg = getTimeGoing()

    if tg < 2 then
        surface.SetDrawColor(0, 0, 0, (tg / 2) * 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    else
        if IsValid(snd) then
            snd:Play()
        end
        if IsValid(html) then
            html:SetVisible(true)
            html:RunJavascript([[
                var v = document.getElementById('vid');
                if (v) { v.play(); }
            ]])
        end
        switchStep(main)
    end
end

-- Создаём CEF-панель на весь экран
html = vgui.Create("DHTML")
html:SetSize(ScrW(), ScrH())
html:SetPos(0, 0)
html:SetVisible(false)
html:SetMouseInputEnabled(false)
html:SetKeyboardInputEnabled(false)

-- Вызывается из JS, когда видео закончится
html:AddFunction("gmod", "onVideoEnded", function()
    if IsValid(snd) then
        snd:Stop()
    end
    if IsValid(html) then
        html:SetVisible(false)
    end
    switchStep(fadeOut)
end)

html:SetHTML(string.format([[
<!DOCTYPE html>
<html>
<head>
<style>
    html, body {
        margin: 0;
        padding: 0;
        width: 100%%;
        height: 100%%;
        background: #000;
        overflow: hidden;
    }
    video {
        width: 100%%;
        height: 100%%;
        object-fit: cover;
    }
</style>
</head>
<body>
    <video id="vid" muted preload="auto" playsinline onended="gmod.onVideoEnded()">
        <source src="%s" type="video/mp4">
    </video>
</body>
</html>
]], VIDEO_URL))

-- Загружаем и зацикливаем звук, затем запускаем fadeIn
sound.PlayURL(AUDIO_URL, "noplay noblock", function(channel, errId, errName)
    if IsValid(channel) then
        channel:SetVolume(2)
        channel:EnableLooping(true)
        snd = channel
    end
    switchStep(fadeIn)
end)

hook.Add("DrawOverlay", "stepbystepiwillbecomeachampion", function()
    if step then step() end
end)
