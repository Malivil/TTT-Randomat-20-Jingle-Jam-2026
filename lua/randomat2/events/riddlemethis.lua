local EVENT = {}

EVENT.Title = "Hey! Riddle me this!"
EVENT.Description = "Answer each riddle in chat within the configurable amount of time OR DIE!"
EVENT.id = "riddlemethis"
EVENT.Type = EVENT_TYPE_TYPED_RESPONSE
EVENT.Categories = {"gamemode", "largeimpact"}

CreateConVar("randomat_riddlemethis_timer", 20, FCVAR_NONE, "The amount of time players have to answer each riddle", 5, 60)
CreateConVar("randomat_riddlemethis_kill_wrong", 1, FCVAR_NONE, "Whether to kill players who answer the riddle incorrectly", 0, 1)

local values = {
    {
        text = "What has to be broken before you can use it?",
        answers = { "egg", "an egg", "a egg", "eggs" }
    },
    {
        text = "I'm tall when I'm young, and I'm short when I'm old. What am I?",
        answers = { "candle", "a candle", "candles" }
    },
    {
        text = "What is full of holes but still holds water?",
        answers = { "sponge", "a sponge", "sponges" }
    },
    {
        text = "What is always in front of you but can't be seen?",
        answers = { "future", "the future" }
    },
    {
        text = "What gets wet while drying?",
        answers = { "towel", "a towel", "towels" }
    },
    {
        text = "The more of this there is, the less you see. What is it?",
        answers = { "darkness" }
    },
    {
        text = "What has hands, but can't clap?",
        answers = { "clock", "a clock", "clocks" }
    },
    {
        text = "What building has the most stories?",
        answers = { "library", "a library", "libraries", "the library" }
    },
    {
        text = "I am an odd number. Take away a letter and I become even. What number am I?",
        answers = { "7", "seven" }
    },
    {
        text = "What five-letter word becomes shorter when you add two letters to it?",
        answers = { "short" }
    },
    {
        text = "What begins with an \"e\" and only contains one letter?",
        answers = { "envelope", "an envelope", "a envelope", "envelopes" }
    },
    {
        text = "A word I know, six letters it contains, remove one letter and 12 remains. What is it?",
        answers = { "dozen" }
    },
    {
        text = "What word is spelled wrong in every dictionary?",
        answers = { "wrong" }
    },
    {
        text = "What is the Answer to the Ultimate Question of Life, the Universe, and Everything?",
        answers = { "42", "fortytwo", "forty-two", "fourtytwo", "fourty-two"}
    },
    {
        text = "What is so fragile that saying its name breaks it?",
        answer = { "silence", "quiet" }
    },
    {
        text = "What can run but never walks, has a mouth but never talks, has a head but never weeps, has a bed but never sleeps?",
        answers = { "river", "a river", "rivers" }
    },
    {
        text = "With pointed fangs I sit and wait; with piercing force I crunch out fate; grabbing victims, proclaiming might; physically joining with a single bite. What am I?",
        answers = { "stapler", "a stapler", "staplers" }
    },
    {
        text = "The person who makes it has no need of it; the person who buys it has no use for it. The person who uses it can neither see nor feel it. What is it?",
        answers = { "coffin", "a coffin", "coffins" }
    },
    {
        text = "What has roots as nobody sees, is taller than trees, up, up it goes, and yet never grows?",
        answers = { "mountain", "a mountain", "the mountain", "mountains" }
    },
    {
        text = "Thirty white horses on a red hill. First they champ, then they stamp, then they stand still. What are they?",
        answers = { "teeth", "tooths", "teef" }
    },
    {
        text = "Voiceless it cries, wingless flutters, toothless bites, mouth-less mutters. What is it?",
        answers = { "wind", "the wind", "winds", "breeze", "a breeze", "the breeze", "breezes" }
    },
    {
        text = "A box without hinges, key, or lid, yet golden treasure inside is hid. What is it?",
        answers = { "egg", "an egg", "a egg", "eggs" }
    },
    {
        text = "All things it devours, birds, bees, beasts, trees, flowers. Gnaws iron, bites steel, grinds hard stones to meal. What is it?",
        answers = { "time" }
    },
    {
        text = "What has a neck but no head?",
        answers = { "Bottle" }
    },
    {
        text = "What has a head but no brain?",
        answers = { "lettuce" }
    },
    {
        text = "I have a neck, but no head. I have two arms, but no hands. What am I?",
        answers = { "shirt", "a shirt", "shirts", "jumper", "a jumper", "jumpers", "sweater", "a sweater", "sweaters" }
    },
    {
        text = "What word contains 26 letters but only has three syllables?",
        answers = { "alphabet", "the alphabet" }
    },
    {
        text = "What comes down but never goes up?",
        answers = { "rain", "the rain" }
    },
    {
        text = "David's father has three sons: Snap, Crackle and _____?",
        answers = { "david" }
    },
    {
        text = "I am easy to lift, but hard to throw. What am I?",
        answers = { "feather", "a feather", "feathers" }
    },
    {
        text = "Which fish costs the most?",
        answers = { "goldfish", "a goldfish" }
    },
    {
        text = "What goes up, but never comes down?",
        answers = { "age", "your age" }
    },
    {
        text = "What has many rings but no fingers?",
        answers = { "phone", "chainmail" }
    },
    {
        text = "What can you break without touching it?",
        answers = { "promise", "a promise", "your promise" }
    },
    {
        text = "I sometimes run, but I can't walk. What am I?",
        answers = { "nose", "a nose", "your nose", "my nose", "noses" }
    },
    {
        text = "It has keys, but no locks. It has space, but no room. You can enter, but can't go inside. What is it?",
        answers = { "keyboard", "a keyboard", "keyboards" }
    },
    {
        text = "Forward, I am heavy; backward, I am not. What am I?",
        answers = { "ton" }
    },
    {
        text = "What loses its head in the morning but gets it back at night?",
        answers = { "pillow", "a pillow", "pillows" }
    },
    {
        text = "What kind of tree can you carry in your hand?",
        answers = { "palm", "a palm", "palms" }
    },
    {
        text = "I can be cracked, made, told, and played. What am I?",
        answers = { "joke", "a joke", "jokes" }
    },
    {
        text = "I cannot talk, but I always reply when spoken to. What am I?",
        answers = { "echo", "an echo", "a echo", "echoes", "echos" }
    },
    {
        text = "What can go through glass without breaking it?",
        answers = { "light" }
    },
    {
        text = "What gets bigger the more you take away?",
        answers = { "hole", "a hole", "holes" }
    },
    {
        text = "I have no life, but I can die. What am I?",
        answers = { "battery", "a battery", "batteries" }
    },
    {
        text = "What kind of room has no walls, door or windows?",
        answers = { "mushroom", "a mushroom", "mushrooms" }
    },
    {
        text = "I make a loud sound when I'm changing. When I do change, I get bigger but weigh less. What am I?",
        answers = { "popcorn" }
    },
    {
        text = "I'm orange, I wear a green hat, and I sound like a parrot. What am I?",
        answers = { "carrot", "a carrot", "carrots" }
    },
    {
        text = "What runs all around a backyard, yet never moves?",
        answers = { "fence", "a fence", "the fence", "fences" }
    },
    {
        text = "Take off my skin — I won't cry, but you will! What am I?",
        answers = { "onion", "an onion", "a onion", "onions" }
    },
    {
        text = "What invention lets you look right through a wall?",
        answers = { "window", "a window", "windows" }
    },
    {
        text = "What is always on its way but never arrives?",
        answers = { "tomorrow" }
    },
    {
        text = "What has a bottom at the top?",
        answers = { "leg", "a leg", "legs", "your legs" }
    },
    {
        text = "What can you catch but never throw?",
        answers = { "cold", "a cold", "colds" }
    },
    {
        text = "What has many teeth but cannot bite?",
        answers = { "comb", "a comb", "combs" }
    },
    {
        text = "What has branches, but no fruit, trunk or leaves?",
        answers = { "bank", "a bank", "banks" }
    },
    {
        text = "What thrives when you feed it but dies when you water it?",
        answers = { "fire", "a fire", "fires" }
    },
    {
        text = "Where is the only place where today comes before yesterday?",
        answers = { "dictionary", "a dictionary", "dictionaries", "dictionarys" }
    },
    {
        text = "What is black when it's clean and white when it's dirty?",
        answers = { "chalkboard", "a chalkboard", "chalkboards" }
    },
    {
        text = "I have one eye but am unable to see. What am I?",
        answers = { "needle", "a needle", "needles" }
    },
    {
        text = "What has words but never speaks?",
        answers = { "book", "abook", "books" }
    },
    {
        text = "What has ears but cannot hear?",
        answers = { "corn" }
    },
    {
        text = "What has lots of keys but cannot open doors?",
        answers = { "piano", "a piano", "pianos", "keyboard", "a keyboard", "keyboards" }
    },
    {
        text = "What has a bark but no bite?",
        answers = { "tree", "a tree", "trees" }
    },
    {
        text = "What has cities but no houses, forests but no trees, and rivers but no water?",
        answers = { "map", "a map", "maps" }
    },
    {
        text = "What tastes better than it smells?",
        answers = { "tongue", "a tongue", "tongues", "your tongue" }
    },
    {
        text = "I turn once, what is out will not get in. I turn again, what is in will not get out. What am I?",
        answers = { "key", "a key", "keys", "your keys" }
    },
    {
        text = "I fly without wings. I cry without eyes. What am I?",
        answers = { "cloud", "a cloud", "clouds" }
    }
}

local last_chosen = {}
local max_last_chosen = 5
function EVENT:ChooseRiddle(first, quiz_time)
    -- Make sure we don't choose the same riddle multiple times
    local chosen
    repeat
        chosen = values[math.random(#values)]
    until not table.HasValue(last_chosen, chosen.text)
    table.insert(last_chosen, chosen)

    -- Make sure we only keep a short history
    while #last_chosen > max_last_chosen do
        table.remove(last_chosen, 1)
    end

    -- Let everyone know what the riddle is
    local message = "The " .. (first and "first" or "next") .. " riddle is:\n" .. chosen.text
    local time = math.Round(quiz_time)
    self:SmallNotify(message, time)

    return chosen
end

function EVENT:BeforeEventTrigger(ply, options, ...)
    local time = GetConVar("randomat_riddlemethis_timer"):GetInt()
    local kill_wrong = GetConVar("randomat_riddlemethis_kill_wrong"):GetBool()
    local description = "Answer each riddle in chat within " .. time .. " seconds OR DIE!"
    if kill_wrong then
        description = description .. " Wrong answers also mean death!"
    end
    self.Description = description
end

function EVENT:Begin()
    local time = GetConVar("randomat_riddlemethis_timer"):GetInt()
    local kill_wrong = GetConVar("randomat_riddlemethis_kill_wrong"):GetBool()

    timer.Create("RdmtRiddleMeThisDelay", time, 1, function()
        local safe = {}
        local chosen = self:ChooseRiddle(true, time)

        self:AddHook("PlayerSay", function(ply, text, team_only)
            if not IsValid(ply) or ply:IsSpec() then return end

            local sid64 = ply:SteamID64()
            if safe[sid64] then return end
            if table.HasValue(chosen.answers, text:lower()) then
                ply:PrintMessage(HUD_PRINTTALK, "You're safe!")
                Randomat:Notify("You're safe!", nil, ply)
                safe[sid64] = true
                return ""
            else
                ply:PrintMessage(HUD_PRINTTALK, "WRONG!")
                Randomat:Notify("WRONG!", nil, ply)
                if kill_wrong then
                    ply:Kill()
                end
            end
        end)

        timer.Create("RdmtRiddleMeThisTimer", time, 0, function()
            -- Kill everyone who hasn't answered the prompt correctly yet
            for _, p in ipairs(self:GetAlivePlayers()) do
                if not safe[p:SteamID64()] then
                    p:PrintMessage(HUD_PRINTTALK, "Time's up!")
                    Randomat:Notify("Time's up!", nil, p)
                    p:Kill()
                end
                p:PrintMessage(HUD_PRINTTALK, "Riddle answer: " .. chosen.answers[1])
            end

            table.Empty(safe)
            chosen = self:ChooseRiddle(false, time)
        end)
    end)
end

function EVENT:End()
    timer.Remove("RdmtRiddleMeThisDelay")
    timer.Remove("RdmtRiddleMeThisTimer")
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"timer"}) do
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

    local checks = {}
    for _, v in ipairs({"kill_wrong"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(checks, {
                cmd = v,
                dsc = convar:GetHelpText()
            })
        end
    end
    return sliders, checks
end

Randomat:register(EVENT)