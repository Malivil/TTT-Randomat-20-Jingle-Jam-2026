local EVENT = {}
EVENT.id = "andyscoming"

function EVENT:Initialize()
    timer.Simple(1, function()
        ANDY:RegisterRole()
    end)
end

function EVENT:Begin()
    -- Enable the tutorial page for this role when the event is running
    self:AddHook("TTTTutorialRoleEnabled", function(role)
        if role == ROLE_ANDY and Randomat:IsEventActive("andyscoming") then
            return true
        end
    end)

    self:AddHook("TTTTutorialRoleText", function(role, titleLabel)
        if role ~= ROLE_ANDY then return end

        local roleColor = ROLE_COLORS[ROLE_ANDY]
        return ROLE_STRINGS[ROLE_ANDY] .. " is an <span style='color: rgb(" .. roleColor.r .. ", " .. roleColor.g .. ", " .. roleColor.b .. ")'>independent role</span> who causes players they get near to ragdoll and go blind temporarily."
    end)

    -- Andy gets a secondary win if they are alive when the round ends
    self:AddHook("TTTScoringSecondaryWins", function(wintype, secondary_wins)
        for _, p in player.Iterator() do
            if not p:Alive() or p:IsSpec() then continue end
            if not p:IsRole(ROLE_ANDY) then continue end

            table.insert(secondary_wins, {
                rol = ROLE_ANDY,
                txt = LANG.GetTranslation("hilite_andy_secondary"),
                col = ROLE_COLORS[ROLE_ANDY]
            })
            return
        end
    end)

    local blind = false
    net.Receive("RdmtAndysComingBlind", function()
        blind = net.ReadBool()
    end)

    self:AddHook("HUDPaint", function()
        if blind and Randomat.Client:Alive() and not Randomat.Client:IsSpec() then
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end)
end

Randomat:register(EVENT)