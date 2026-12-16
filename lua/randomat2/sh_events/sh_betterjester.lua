BETTERJESTER = {
    registered = false
}

function BETTERJESTER:RegisterRole()
    if self.registered then return end

    self.registered = true

    -- Register the Better Jester
    local role = {
        nameraw = "betterjester",
        name = "Better Jester",
        nameplural = "Better Jesters",
        nameext = "a Better Jester",
        nameshort = "bjr",
        team = ROLE_TEAM_JESTER,
        blockspawnconvars = true
    }
    CreateConVar("ttt_betterjester_starting_health", "100")
    CreateConVar("ttt_betterjester_max_health", "100")
    CreateConVar("ttt_betterjester_name", role.name, FCVAR_REPLICATED)
    CreateConVar("ttt_betterjester_name_plural", role.nameplural, FCVAR_REPLICATED)
    CreateConVar("ttt_betterjester_name_article", "", FCVAR_REPLICATED)
    RegisterRole(role)

    if CLIENT then
        -- Popup
        LANG.AddToLanguage("english", "info_popup_betterjester", [[You are {role}!

Whoever kills you dooms their whole team to death!]])
    end
end