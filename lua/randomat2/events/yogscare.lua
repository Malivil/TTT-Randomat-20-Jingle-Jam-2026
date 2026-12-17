
local EVENT = {}

EVENT.Title = "Yogscare"
EVENT.Description = "Shows a Yogscast member PNG and plays a clip of them yelling"
EVENT.id = "yogscare"
EVENT.StartSecret = true
EVENT.Categories = {"smallimpact"}

util.AddNetworkString("RdmtYogscareScare")

local scares = {
    { name = "boba",   sound_count = 1, width = 253, height = 266 },
    { name = "duncan", sound_count = 2, width = 777, height = 720 },
    { name = "lewis",  sound_count = 1, width = 238, height = 248 },
    { name = "pyrion", sound_count = 1, width = 451, height = 652 },
    { name = "simon",  sound_count = 1, width = 395, height = 257 },
    { name = "sips",   sound_count = 1, width = 447, height = 248 },
    { name = "smith",  sound_count = 1, width = 812, height = 584 }
}

CreateConVar("randomat_yogscare_timer_min", "5", FCVAR_NONE, "How often (in seconds) a popup should happen, minimum", 1, 60)
CreateConVar("randomat_yogscare_timer_max", "30", FCVAR_NONE, "How often (in seconds) a popup should happen, maximum", 1, 120)
CreateConVar("randomat_yogscare_display_time", "3", FCVAR_NONE, "How long (in seconds) the popup should show", 1, 15)

function EVENT:Begin()
    local min = GetConVar("randomat_yogscare_timer_min"):GetInt()
    local max = GetConVar("randomat_yogscare_timer_max"):GetInt()
    if min > max then
        min = max
    end

    local display_time = GetConVar("randomat_yogscare_display_time"):GetInt()
    timer.Create("RdmtYogscare", math.random(min, max), 0, function()
        local scare = scares[math.random(#scares)]
        local index = math.random(1, scare.sound_count)

        net.Start("RdmtYogscareScare")
            net.WriteString(scare.name)
            net.WriteUInt(index, 2)
            net.WriteUInt(scare.width, 10)
            net.WriteUInt(scare.height, 10)
            net.WriteUInt(display_time, 4)
        net.Broadcast()

        timer.Adjust("RdmtYogscare", math.random(min, max))
    end)
end

function EVENT:End()
    timer.Remove("RdmtYogscare")
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"timer_min", "timer_max", "display_time"}) do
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