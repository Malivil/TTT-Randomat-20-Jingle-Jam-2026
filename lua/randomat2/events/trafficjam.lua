local EVENT = {}

EVENT.Title = "Traffic Jam"
EVENT.Description = "Everyone gets a Detective Toy Car"
EVENT.id = "trafficjam"
EVENT.Categories = {"fun", "item", "moderateimpact"}

function EVENT:Begin()
    for _, ply in ipairs(self:GetAlivePlayers()) do
        local airboat = ply:Give("equip_airboat")
        if IsValid(airboat) then
            TTTPAP:ApplyRandomUpgrade(airboat)
        end
    end
end

local carModel = Model("models/simfphys_vehicle1/cozycoupe.mdl")
function EVENT:Condition()
    if not TTTPAP then return false, "Requires the Pack-a-Punch to run" end
    if not util.IsValidModel(carModel) then return false, "Requires the Cozy Coupe to run" end

    local airboat = weapons.Get("equip_airboat")
    return IsValid(airboat), "Requires the Airboat Spawner to run"
end

Randomat:register(EVENT)