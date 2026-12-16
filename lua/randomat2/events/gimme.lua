local EVENT = {}

EVENT.Title = "Gimme!"
EVENT.Description = "Pushing a player causes them to drop their held weapon"
EVENT.id = "gimme"
EVENT.Categories = {"biased_traitor", "smallimpact"}

CreateConVar("randomat_gimme_drop_crowbar", "0", FCVAR_NONE, "Whether to drop a player's crowbar if that's what they are holding", 0, 1)

function EVENT:Begin()
    local drop_crowbar = GetConVar("randomat_gimme_drop_crowbar"):GetBool()
    self:AddHook("TTTPlayerWasPushed", function(ply, owner, pushvel)
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep.AllowDrop then
            -- Don't drop the player's crowbar if that isn't enabled
            if not drop_crowbar and WEPS.GetClass(wep) == "weapon_zm_improvised" then return end

            ply:DropWeapon(wep)
        end
    end)
end

function EVENT:Condition()
    -- Don't run this event when there's a killer with a throwable crowbar since that doesn't push
    if cvars.Bool("ttt_killer_crowbar_enabled") and player.IsRoleLiving(ROLE_KILLER) then return false, "Cannot run while there's a living Killer with a throwable crowbar" end

    -- Double negate to confirm truthy or falsy to specifically true/false
    return not not CR_VERSION, "This event is only available in the new Custom Roles"
end

Randomat:register(EVENT)