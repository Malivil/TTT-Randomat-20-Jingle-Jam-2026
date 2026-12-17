
local EVENT = {}
EVENT.id = "yogscare"

local matCache = {}
function EVENT:Begin()
    local pictureName
    local pictureWidth
    local pictureHeight
    net.Receive("RdmtYogscareScare", function()
        local name = net.ReadString()
        local index = net.ReadUInt(2)
        pictureWidth = net.ReadUInt(10)
        pictureHeight = net.ReadUInt(10)
        local displayTime = net.ReadUInt(4)

        pictureName = "yogscare/" .. name .. ".png"
        if not matCache[pictureName] then
            matCache[pictureName] = Material(pictureName)
        end

        if index == 1 then
            index = ""
        end
        local soundName = "yogscare/" .. name .. index .. ".mp3"
        surface.PlaySound(soundName)

        timer.Create("RdmtYogscare", displayTime, 1, function()
            pictureName = nil
            pictureWidth = nil
            pictureHeight = nil
        end)
    end)

    self:AddHook("HUDPaint", function()
        if not pictureName then return end
        if not matCache[pictureName] then return end

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matCache[pictureName])

        local x = (ScrW() / 2) - (pictureWidth / 2)
        local y = (ScrH() / 2) - (pictureHeight / 2)
        surface.DrawTexturedRect(x, y, pictureWidth, pictureHeight)
    end)
end

function EVENT:End()
    timer.Remove("RdmtYogscare")
end

Randomat:register(EVENT)