local EVENT = {}

EVENT.Title = "Live, Damn You!"
EVENT.Description = "Detectives can beat bodies with crowbars or pick them up and smash them into walls to revive players"
EVENT.id = "livedamnyou"
EVENT.Categories = {"biased_innocent", "moderateimpact"}

CreateConVar("randomat_livedamnyou_debounce", "2", FCVAR_NONE, "How often (in seconds) a ragdoll can be damaged to progress toward resurrection", 0.1, 10)
CreateConVar("randomat_livedamnyou_max_progress", "20", FCVAR_NONE, "The maximum progress toward resurrection that each damage event can cause", 0, 100)

function EVENT:BeforeEventTrigger(ply, options, ...)
    -- Update this in case the role names have been changed
    self.Description = Randomat:GetRolePluralString(ROLE_DETECTIVE) .. " can beat bodies with crowbars or pick them up and smash them into walls to revive players"
end

function EVENT:Begin()
    local debounce = {}
    local debounce_time = GetConVar("randomat_livedamnyou_debounce"):GetFloat()
    local progress = {}
    local max_progress = GetConVar("randomat_livedamnyou_max_progress"):GetInt()

    self:AddHook("PostEntityTakeDamage", function(ent, dmginfo, taken)
        if not taken then return end
        if not IsValid(ent) then return end
        if ent:GetClass() ~= "prop_ragdoll" then return end

        local attacker = dmginfo:GetAttacker()
        local inflictor = dmginfo:GetInflictor()
        -- Bashing a ragdoll into the world has the attacker and inflictor both set to the world
        if attacker == game.GetWorld() then
            if inflictor ~= game.GetWorld() then return end
        -- Otherwise if this is a player attacker then we require a detective and a melee weapon
        elseif IsPlayer(attacker) then
            if not Randomat:IsDetectiveTeam(attacker) then return end
            if inflictor.Kind ~= WEAPON_MELEE then return end
        else
            return
        end

        local damage = dmginfo:GetDamage()
        if damage <= 0 then return end

        local victim = CORPSE.GetPlayer(ent)
        if not IsPlayer(victim) then return end

        local curTime = CurTime()
        local entIndex = ent:EntIndex()
        -- Don't let entities take damage too often
        if debounce[entIndex] and debounce[entIndex] > curTime then return end
        debounce[entIndex] = curTime + debounce_time

        local progress_tick = math.min(damage, max_progress)
        if not progress[entIndex] then progress[entIndex] = 0 end
        progress[entIndex] = progress[entIndex] + progress_tick

        -- Once we reach 100%, resurrect
        if progress[entIndex] >= 100 then
            local body = victim.server_ragdoll or victim:GetRagdollEntity()
            local credits = 0
            if IsValid(body) then
                credits = CORPSE.GetCredits(body, 0)
                victim:SetEyeAngles(Angle(0, body:GetAngles().y, 0))
                victim:SetPos(FindRespawnLocation(body:GetPos()) or body:GetPos())
                body:Remove()
            end
            Randomat:PrintMessage(victim, MSG_PRINTBOTH, "Live, damn you!")
            victim:SpawnForRound(true)
            victim:SetCredits(credits)

            progress[entIndex] = nil
            debounce[entIndex] = nil
        end
    end)
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"debounce", "max_progress"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(sliders, {
                cmd = v,
                dsc = convar:GetHelpText(),
                min = convar:GetMin(),
                max = convar:GetMax(),
                dcm = v == "debounce" and 2 or 0
            })
        end
    end
    return sliders
end

Randomat:register(EVENT)