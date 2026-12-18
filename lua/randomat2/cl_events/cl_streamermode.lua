local EVENT = {}
EVENT.id = "streamermode"

local portraitFrame
local chatFrame
local function CloseFrames()
    if IsValid(portraitFrame) then
        portraitFrame:Close()
        portraitFrame = nil
    end
    if IsValid(chatFrame) then
        chatFrame:Close()
        chatFrame = nil
    end
end

function EVENT:Begin()
    local client = LocalPlayer()
    if not IsValid(client) then return end
    if not client:Alive() or client:IsSpec() then return end

    portraitFrame = vgui.Create("DFrame")
    portraitFrame:SetPos(10, 10)
    portraitFrame:SetSize(250, 250)
    portraitFrame:SetTitle("Cam")
    portraitFrame:SetDraggable(true)
    portraitFrame:ShowCloseButton(false)
    portraitFrame:SetVisible(true)
    portraitFrame:SetDeleteOnClose(true)

    local model = vgui.Create("DModelPanel", portraitFrame)
    model:Dock(FILL)
    model:SetModel(client:GetModel())
     -- Disable default rotation
    model.LayoutEntity = function(ent) return end
    model.Entity.GetPlayerColor = function() return client:GetPlayerColor() end

    local head = model.Entity:LookupBone("ValveBiped.Bip01_Head1")
    -- If this model has a head, zoom in to it
    if head then
        local headpos = model.Entity:GetBonePosition(head)
        model:SetLookAt(headpos)
        -- But move the camera out a little so we can see the face
        model:SetCamPos(headpos - Vector(-15, 0, 0))
    end

    net.Receive("RdmtStreamerModeDeath", CloseFrames)

    chatFrame = vgui.Create("DFrame")
    chatFrame:SetPos(ScrW() - 500 - 10, ScrH() - 250 - 10)
    chatFrame:SetSize(500, 250)
    chatFrame:SetTitle("Chat")
    chatFrame:SetDraggable(true)
    chatFrame:ShowCloseButton(false)
    chatFrame:SetVisible(true)
    chatFrame:SetDeleteOnClose(true)

    local chatPanel = vgui.Create("DScrollPanel", chatFrame)
    chatPanel:Dock(FILL)

    net.Receive("RdmtStreamerModeChat", function()
        if not IsValid(client) then return end
        if not IsValid(chatPanel) then return end
        if not client:Alive() or client:IsSpec() then return end

        local name = net.ReadString()
        local color = net.ReadColor()
        local text = net.ReadString()

        local messagePanel = chatPanel:Add("DPanel")
        messagePanel:SetBackgroundColor(COLOR_GRAY)
        messagePanel:Dock(TOP)
        messagePanel:DockMargin(0, 0, 0, 2)

        local nameLabel = vgui.Create("DLabel", messagePanel)
        nameLabel:SetColor(color)
        nameLabel:SetText(name)
        nameLabel:SizeToContents()
        messagePanel:Add(nameLabel)
        nameLabel:Dock(LEFT)
        nameLabel:DockMargin(2, 0, 0, 0)

        local messageLabel = vgui.Create("DLabel", messagePanel)
        messageLabel:SetColor(COLOR_BLACK)
        messageLabel:SetText(": " .. text)
        messageLabel:SizeToContents()
        messagePanel:Add(messageLabel)
        messageLabel:Dock(LEFT)

        -- Scroll to the bottom. ScrollToChild keeps scrolling to the top so we do it manually
        timer.Simple(0.1, function()
            chatPanel:ScrollToChild(messagePanel)
            --chatPanel:GetVBar():AddScroll(100)
        end)
    end)
end

function EVENT:End()
    CloseFrames()
end

Randomat:register(EVENT)