local EVENT = {}

EVENT.Title = "Andy's Coming!"
EVENT.Description = "PLACES EVERYBODY!"
EVENT.ExtDescription = "Turns an independent player into Andy who causes players to ragdoll and go blind when they get near"
EVENT.id = "andyscoming"
EVENT.Categories = {"biased_traitor", "rolechange", "largeimpact"}

util.AddNetworkString("RdmtAndysComingBlind")

CreateConVar("randomat_andyscoming_radius", "6", FCVAR_NONE, "This distance (in meters) before a player is considered \"close\" to another", 1, 30)

function EVENT:Initialize()
    timer.Simple(1, function()
        ANDY:RegisterRole()
    end)
end

function EVENT:Begin()
    local indep
    for _, p in ipairs(self:GetAlivePlayers(true)) do
        if Randomat:IsIndependentTeam(p) then
            indep = p
            break
        end
    end

    if not IsPlayer(indep) then return end
    Randomat:SetRole(indep, ROLE_ANDY)
    SendFullStateUpdate()
    timer.Simple(0, function()
        Randomat:PrintMessage(indep, MSG_PRINTBOTH, "You are now " .. ROLE_STRINGS[ROLE_ANDY] .. "! If someone comes near you, they will ragdoll and go blind. Survive to win!")
    end)

    local radius = GetConVar("randomat_andyscoming_radius"):GetFloat() * UNITS_PER_METER
    local radiusSqr = radius * radius
    self:AddHook("TTTPlayerAliveThink", function(ply)
        if not IsPlayer(indep) then return end
        if not indep:Alive() or indep:IsSpec() then return end
        if ply == indep then return end

        local distSqr = ply:GetPos():DistToSqr(indep:GetPos())
        local ragdolled = ply:IsRagdolled()
        if distSqr <= radiusSqr then
            if not ragdolled then
                ply:Ragdoll()
                net.Start("RdmtAndysComingBlind")
                    net.WriteBool(true)
                net.Send(ply)
            end
        elseif ragdolled then
            ply:UnRagdoll()
            net.Start("RdmtAndysComingBlind")
                net.WriteBool(false)
            net.Send(ply)
        end
    end)
end

function EVENT:End()
    for _, p in player.Iterator() do
        if p:IsRagdolled() then
            p:UnRagdoll()
        end
    end
end

function EVENT:Condition()
    if not CR_VERSION then return false, "This event is only available in the new Custom Roles" end

    for _, p in ipairs(self:GetAlivePlayers()) do
        if Randomat:IsIndependentTeam(p) then
            return true
        end
    end
    return false, "This event requires a living independent role"
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"radius"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(sliders, {
                cmd = v,
                dsc = convar:GetHelpText(),
                min = convar:GetMin(),
                max = convar:GetMax(),
                dcm = 0
            })
        end
    end
    return sliders
end

Randomat:register(EVENT)