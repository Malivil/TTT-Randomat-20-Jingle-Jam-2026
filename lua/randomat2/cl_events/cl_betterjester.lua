local EVENT = {}
EVENT.id = "betterjester"

function EVENT:Initialize()
    timer.Simple(1, function()
        BETTERJESTER:RegisterRole()
    end)
end

function EVENT:Begin()
    -- Enable the tutorial page for this role when the event is running
    self:AddHook("TTTTutorialRoleEnabled", function(role)
        if role == ROLE_BETTERJESTER and Randomat:IsEventActive("betterjester") then
            return true
        end
    end)

    self:AddHook("TTTTutorialRoleText", function(role, titleLabel)
        if role ~= ROLE_BETTERJESTER then return end

        local roleColor = ROLE_COLORS[ROLE_BETTERJESTER]
        return "The " .. ROLE_STRINGS[ROLE_BETTERJESTER] .. " is a member of the <span style='color: rgb(" .. roleColor.r .. ", " .. roleColor.g .. ", " .. roleColor.b .. ")'>jester team</span> who, when killed, causes their killer's whole team to die as well."
    end)

    -- The Better Jester gets a secondary win if they are dead when the round ends
    self:AddHook("TTTScoringSecondaryWins", function(wintype, secondary_wins)
        for _, p in player.Iterator() do
            if p:Alive() and not p:IsSpec() then continue end
            if not p:IsRole(ROLE_BETTERJESTER) then continue end

            table.insert(secondary_wins, ROLE_BETTERJESTER)
            return
        end
    end)
end

Randomat:register(EVENT)