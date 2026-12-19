local EVENT = {}

EVENT.Title = "Better Jester?"
EVENT.Description = "Turns a jester into a Better Jester who causes the whole team of whoever kills them to die"
EVENT.id = "betterjester"
EVENT.Categories = {"biased_traitor", "rolechange", "largeimpact"}

function EVENT:Initialize()
    timer.Simple(1, function()
        BETTERJESTER:RegisterRole()
    end)
end

function EVENT:BeforeEventTrigger(ply, options, ...)
    -- Update this in case the role names have been changed
    self.Description = "Turns " .. Randomat:GetRoleExtendedString(ROLE_JESTER):lower() .. " into " .. Randomat:GetRoleExtendedString(ROLE_BETTERJESTER):lower() .. " who causes the whole team of whoever kills them to die"
end

function EVENT:Begin()
    local jester
    for _, p in ipairs(self:GetAlivePlayers(true)) do
        if Randomat:IsJesterTeam(p) then
            jester = p
            break
        end
    end

    if not IsPlayer(jester) then return end
    Randomat:SetRole(jester, ROLE_BETTERJESTER)
    SendFullStateUpdate()
    timer.Simple(0, function()
        Randomat:PrintMessage(jester, MSG_PRINTBOTH, "You are now the " .. ROLE_STRINGS[ROLE_BETTERJESTER] .. "! If someone kills you, their whole team dies")
    end)

    self:AddHook("PlayerDeath", function(victim, inflictor, attacker)
        if not victim:IsRole(ROLE_BETTERJESTER) then return end

        for _, p in ipairs(self:GetAlivePlayers()) do
            if p:IsSameTeam(attacker) then
                p:Kill()
            end
        end
    end)
end

function EVENT:Condition()
    if not CR_VERSION then return false, "This event is only available in the new Custom Roles" end

    for _, p in ipairs(self:GetAlivePlayers()) do
        if Randomat:IsJesterTeam(p) then
            return true
        end
    end
    return false, "This event requires a living member of the jester team"
end

Randomat:register(EVENT)