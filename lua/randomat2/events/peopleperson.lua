local EVENT = {}

EVENT.Title = "Are You a \"People Person\"?"
EVENT.Description = "You either like people or you don't, stray too far or get too close and you take damage"
EVENT.id = "peopleperson"
EVENT.Categories = {"biased_traitor", "moderateimpact"}

CreateConVar("randomat_peopleperson_radius", "6", FCVAR_NONE, "This distance (in meters) before a player is considered \"close\" to another", 1, 30)
CreateConVar("randomat_peopleperson_interval", "10", FCVAR_NONE, "The cooldown (in seconds) between damage instances", 1, 60)
CreateConVar("randomat_peopleperson_damage", "1", FCVAR_NONE, "How much damage to do each interval", 1, 100)

local function CheckDistance(ply, distSqr, radiusSqr, damage, interval)
    if ply.RdmtPeoplePersonNextDamage > CurTime() then return end

    if (ply.RdmtPeoplePersonClose and distSqr <= radiusSqr) or
        (not ply.RdmtPeoplePersonClose and distSqr >= radiusSqr) then
        ply.RdmtPeoplePersonNextDamage = CurTime() + interval

        -- Do damage
        if (ply:Health() - damage) > 0 then
            local dmginfo = DamageInfo()
            dmginfo:SetDamage(damage)
            dmginfo:SetAttacker(game.GetWorld())
            dmginfo:SetInflictor(game.GetWorld())
            dmginfo:SetDamageType(DMG_GENERIC)
            dmginfo:SetDamageForce(Vector(0, 0, 0))
            ply:TakeDamageInfo(dmginfo)
        -- Or kill, depending on how much health they have left
        else
            ply:Kill()
        end
    end
end

function EVENT:Begin()
    for i, p in ipairs(self:GetPlayers(true)) do
        p.RdmtPeoplePersonClose = i % 2 == 0
        p.RdmtPeoplePersonNextDamage = 0

        timer.Simple(0, function()
            local distance = p.RdmtPeoplePersonClose and "far from" or "close to"
            Randomat:PrintMessage(p, MSG_PRINTBOTH, "You need to stay " .. distance .. " other players or risk taking damage!")
        end)
    end

    local radius = GetConVar("randomat_peopleperson_radius"):GetFloat() * UNITS_PER_METER
    local radiusSqr = radius * radius
    local damage = GetConVar("randomat_peopleperson_damage"):GetInt()
    local interval = GetConVar("randomat_peopleperson_interval"):GetInt()

    self:AddHook("TTTPlayerAliveThink", function(ply)
        for _, p in player.Iterator() do
            if not IsPlayer(p) then continue end
            if p == ply then continue end
            if not p:Alive() or p:IsSpec() then return end

            local distSqr = ply:GetPos():DistToSqr(p:GetPos())
            CheckDistance(ply, distSqr, radiusSqr, damage, interval)
        end
    end)
end

function EVENT:End()
    for _, p in player.Iterator() do
        if not IsPlayer(p) then continue end
        p.RdmtPeoplePersonClose = nil
        p.RdmtPeoplePersonNextDamage = nil
    end
end

function EVENT:Condition()
    -- Double negate to confirm truthy or falsy to specifically true/false
    return not not CR_VERSION, "This event is only available in the new Custom Roles"
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"radius", "interval", "damage"}) do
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