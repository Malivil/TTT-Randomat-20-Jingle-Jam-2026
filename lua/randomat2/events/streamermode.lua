local EVENT = {}

EVENT.Title = "Streamer Mode"
EVENT.Description = "Watching your own stream while playing can be distracting... but maybe chat will be helpful"
EVENT.id = "streamermode"
EVENT.Categories = {"fun", "moderateimpact"}

util.AddNetworkString("RdmtStreamerModeDeath")
util.AddNetworkString("RdmtStreamerModeChat")

local playerNames = {
    "xXpwner42069Xx",
    "Brad",
    "mrt",
    "DrHousesLeftNut",
    "streamerfan123",
    "AnxiousGnome",
    "CrosswordClive",
    "TinyTornado",
    "quietfire",
    "nico.solders",
    "Ansel_Thorne",
    "ControllerKid",
    "Aurora_27",
    "xX_Darkblade_Xx"
}
local playerColors = {}
local messages = {
    ["beggar"] = {
        "TOY TOY TOY",
        "give 'em something good!"
    },
    ["credits"] = {
        "cash money",
        "bling bling",
        "$$$",
        "get that cheddar",
        "what are you going to buy?",
        "get an RMB!",
        "why no spend creds"
    },
    ["death"] = {
        "RIP in peace",
        "Fs in chat",
        "F",
        "lol, owned",
        "oh, they're super dead",
        "bye felicia"
    },
    ["detective"] = {
        "someone call 911!",
        "moooomm!",
        "oh, they found it",
        "anyone have a defib?",
        "which body was that?",
        "oh wait, they died?"
    },
    ["drop"] = {
        "looking for something better, eh?",
        "gotta find the right one",
        "what, you run out of ammo?"
    },
    ["push"] = {
        "it's the bristol pusher over here",
        "hey, don't fall lmao",
        "whoa, watch out",
        "uh oh",
        "what're you trying to do?"
    },
    ["role"] = {
        "Hey, weren't they a different role before?",
        "wait, how did they change?",
        "jumping ship",
        "bye losers"
    },
    ["rolefeature"] = {
        "hey, they did the thing!",
        "do they get bonus points for that?",
        "now what do they do?",
        "is that a win for them?",
        "how does that work?"
    },
    ["shoot"] = {
        "pew",
        "lmao bang",
        "bang, bang bitch",
        "HAVE AT YOU!",
        "blam blam",
        "they're obviously jester lol"
    },
    ["spawn"] = {
        "SOMEHOW PALPATINE HAS RETURNED",
        "they're back?",
        "wait, I thought they were dead",
        "how did they come back?",
        "oh, I didn't realize they could buy a defib..."
    },
    ["spray"] = {
        "what's that say?",
        "cool spray",
        "that's cool",
        "who sprayed that?",
        "where'd they get that spray?"
    },
    ["step"] = {
        "where ya goin'?",
        "what, just gonna run away?",
        "left foot, right foot",
        "bye bye",
        "RUN AWAY!"
    },
    ["weapon"] = {
        "ooh, fancy",
        "oh that's a good one",
        "you sure you want to use that?",
        "new pew pew",
        "waste of inventory space"
    }
}
local frequency = {
    ["beggar"] = 1,
    ["credits"] = 0.5,
    ["death"] = 0.5,
    ["detective"] = 0.5,
    ["drop"] = 0.1,
    ["push"] = 1,
    ["role"] = 1,
    ["rolefeature"] = 1,
    ["shoot"] = 0.05,
    ["spawn"] = 0.5,
    ["spray"] = 1,
    ["step"] = 0.001,
    ["weapon"] = 0.1
}

local function SendChat(chatType)
    if math.random() > frequency[chatType] then return end

    local playerName = playerNames[math.random(#playerNames)]
    if not playerColors[playerName] then
        playerColors[playerName] = ColorRand()
    end

    net.Start("RdmtStreamerModeChat")
        net.WriteString(playerName)
        net.WriteColor(playerColors[playerName])
        net.WriteString(messages[chatType][math.random(#messages[chatType])])
    net.Broadcast()
end

function EVENT:Begin()
    self:AddHook("TTTBodyCreditsLooted", function(ply, deadPly, rag, credits)
        SendChat("credits")
    end)

    self:AddHook("PlayerDeath", function(victim, inflictor, attacker)
        if not IsPlayer(victim) then return end

        net.Start("RdmtStreamerModeDeath")
        net.Send(victim)

        SendChat("death")
    end)

    self:AddHook("TTTDetectiveCalledToBody", function(ply, owner, rag)
        SendChat("detective")
    end)

    self:AddHook("PlayerDroppedWeapon", function(ply, wep)
        if not IsPlayer(ply) then return end
        if not ply:Alive() or ply:IsSpec() then return end
        SendChat("drop")
    end)

    self:AddHook("TTTPlayerWasPushed", function(ply, pusher, pushvel)
        SendChat("push")
    end)

    self:AddHook("TTTPlayerRoleChanged", function(ply, oldRole, role)
        if oldRole == ROLE_NONE then return end
        SendChat("role")
        if oldRole == ROLE_BEGGAR then
            SendChat("beggar")
        end
    end)

    self:AddHook("PostEntityFireBullets", function(ent, data)
        SendChat("shoot")
    end)

    self:AddHook("PlayerSpawn", function(ply, transition)
        if transition then return end
        SendChat("spawn")
    end)

    self:AddHook("PlayerSpray", function(sprayer)
        SendChat("spray")
    end)

    self:AddHook("PlayerFootstep", function(ply, pos, foot, sound, volume, filter)
        SendChat("step")
    end)

    self:AddHook("WeaponEquip", function(wep, ply)
        SendChat("weapon")
    end)

    -- Role-specific events
    local function SendRoleFeature()
        SendChat("rolefeature")
    end
    self:AddHook("TTTBeggarConvert", function()
        SendRoleFeature()
        SendChat("beggar")
    end)
    self:AddHook("TTTCupidLoversChosen", SendRoleFeature)
    self:AddHook("TTTCurePlayer", SendRoleFeature)
    self:AddHook("TTTDetectiveLikePromoted", SendRoleFeature)
    self:AddHook("TTTFakeCurePlayer", SendRoleFeature)
    self:AddHook("TTTParasiteRespawn", SendRoleFeature)
    self:AddHook("TTTQuartermasterCrateOpened", SendRoleFeature)
    self:AddHook("TTTTurncoatTeamChanged", SendRoleFeature)
    self:AddHook("TTTVampireBodyEaten", SendRoleFeature)
    self:AddHook("TTTZombieBodyEaten", SendRoleFeature)
end

function EVENT:Condition()
    -- Double negate to confirm truthy or falsy to specifically true/false
    return not not CR_VERSION, "This event is only available in the new Custom Roles"
end

Randomat:register(EVENT)