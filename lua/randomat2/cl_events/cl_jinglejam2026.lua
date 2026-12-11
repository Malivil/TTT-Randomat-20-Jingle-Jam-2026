local game = game
local player = player
local math = math

local PlayerIterator = player.Iterator
local MathClamp = math.Clamp
local MathMin = math.min
local MathRound = math.Round

local EVENT = {}
EVENT.id = "jinglejam2026"

local song = {
    bpm = 104,
    music = {
        {note = "X", len = 0.5},
        --- Jingle Bells
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 1.5},
        --- Jingle Bells
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 1.5},
        -- Jingle all the way
        {note = "E4", len = 0.75},
        {note = "G4", len = 0.75},
        {note = "C4", len = 0.75},
        {note = "D4", len = 0.75},
        {note = "E4", len = 1.5},
        -- Oh what fun it is to ride on a
        {note = "F4", len = 0.75},
        {note = "F4", len = 0.75},
        {note = "F4", len = 1},
        {note = "F4", len = 0.5},
        {note = "F4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.65},
        {note = "E4", len = 0.45},
        {note = "E4", len = 0.75},
        -- One-horse open sleigh-eigh
        {note = "E4", len = 0.75},
        {note = "D4", len = 0.75},
        {note = "D4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "D4", len = 1.5},
        {note = "G4", len = 1.5},
        --- Jingle Bells
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 1.5},
        --- Jingle Bells
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 1.5},
        -- Jingle all the way
        {note = "E4", len = 0.75},
        {note = "G4", len = 0.75},
        {note = "C4", len = 0.75},
        {note = "D4", len = 0.75},
        {note = "E4", len = 1.5},
        -- Oh what fun it is to ride on a
        {note = "F4", len = 0.75},
        {note = "F4", len = 0.75},
        {note = "F4", len = 1},
        {note = "F4", len = 0.5},
        {note = "F4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "E4", len = 0.65},
        {note = "E4", len = 0.45},
        {note = "E4", len = 0.75},
        -- One-horse open sleigh
        {note = "F4", len = 0.75},
        {note = "F4", len = 0.75},
        {note = "E4", len = 0.75},
        {note = "D4", len = 0.75},
        {note = "C4", len = 1.5}
    }
}

local baseSpeed = 220

function EVENT:Begin()
    local pitch_enable = GetConVar("randomat_jinglejam2026_pitch_enable")
    local pitch_max = GetConVar("randomat_jinglejam2026_pitch_max")
    local pitch_min = GetConVar("randomat_jinglejam2026_pitch_min")
    local pitch_scale = GetConVar("randomat_jinglejam2026_pitch_scale")
    local play_backwards = GetConVar("randomat_jinglejam2026_play_backwards")

    local function PlayJingleJam2026Note(ply, noteName, speed)
        local state = ply.JingleJam2026

        if state.currentPatch then
            state.currentPatch:Stop()
            state.currentPatch = nil
        end

        if noteName == "X" then return end

        local soundPath = "jinglejam2026/" .. noteName .. ".wav"
        state.currentPatch = CreateSound(ply, soundPath, speed)
        state.currentPatch:SetSoundLevel(75)

        local pitch = 100
        if pitch_enable:GetBool() then
            local effectiveSpeed = (speed or baseSpeed) * game.GetTimeScale()
            local speedRatio = effectiveSpeed / baseSpeed

            local pitchScale = pitch_scale:GetFloat()
            pitch = 100 + ((speedRatio - 1) * 100 * pitchScale)

            pitch = MathClamp(MathRound(pitch), pitch_min:GetInt(), pitch_max:GetInt())
        end

        state.currentPatch:PlayEx(1, pitch)
    end

    self:AddHook("Think", function()
        for _, ply in PlayerIterator() do
            if not ply:Alive() or ply:IsSpec() then
                if ply.JingleJam2026 and ply.JingleJam2026.currentPatch then
                    ply.JingleJam2026.currentPatch:Stop()
                    ply.JingleJam2026.currentPatch = nil
                end
                continue
            end

            ply.JingleJam2026 = ply.JingleJam2026 or {
                noteIndex = 1,
                distanceBuffer = 0,
                lastPosition = ply:GetPos(),
                currentPatch = nil,
                smoothedSpeed = baseSpeed
            }

            local state = ply.JingleJam2026
            local realSpeed = ply:GetVelocity():Length()
            state.smoothedSpeed = state.smoothedSpeed or realSpeed

            if realSpeed <= 180 then
                state.smoothedSpeed = 180
            elseif realSpeed > 180 and realSpeed <= 250 then
                state.smoothedSpeed = 220
            elseif realSpeed > 250 and realSpeed <= 315 then
                state.smoothedSpeed = 310
            else
                state.smoothedSpeed = MathMin(Lerp(FrameTime() * 4, state.smoothedSpeed, realSpeed), 400)
            end

            local crotchetDistance = baseSpeed * (60 / song.bpm)
            local currentPosition = ply:GetPos()

            local maxSpeedCap = 500
            local maxDistanceThisFrame = maxSpeedCap * FrameTime()

            local rawDistance = currentPosition:Distance(state.lastPosition)
            local distanceMoved = MathMin(rawDistance, maxDistanceThisFrame)

            if rawDistance > 1000 then distanceMoved = 0 end

            state.lastPosition = currentPosition
            state.distanceBuffer = state.distanceBuffer + distanceMoved

            local currentNoteData = song.music[state.noteIndex]
            local requiredDist = crotchetDistance * currentNoteData.len

            if state.distanceBuffer >= requiredDist then
                state.distanceBuffer = state.distanceBuffer - requiredDist

                local isMovingBackwards = false

                if play_backwards:GetBool() then
                    local velocity = ply:GetVelocity()

                    if velocity:LengthSqr() > 100 then
                        local aim = ply:GetAimVector()

                        local dot = velocity:GetNormalized():Dot(aim:GetNormalized())

                        if dot < -0.2 and ply:IsOnGround() then
                            isMovingBackwards = true
                        end
                    end
                end

                if isMovingBackwards then
                    state.noteIndex = state.noteIndex - 1
                    if state.noteIndex < 1 then
                        state.noteIndex = #song.music
                    end
                else
                    state.noteIndex = state.noteIndex + 1
                    if state.noteIndex > #song.music then
                        state.noteIndex = 1
                    end
                end

                local nextNoteData = song.music[state.noteIndex]
                PlayJingleJam2026Note(ply, nextNoteData.note, state.smoothedSpeed)
            end
        end
    end)
end

function EVENT:End()
    for _, ply in PlayerIterator() do
        if ply.JingleJam2026 and ply.JingleJam2026.currentPatch then
            ply.JingleJam2026.currentPatch:Stop()
            ply.JingleJam2026.currentPatch = nil
        end
        ply.JingleJam2026 = nil
    end
end

Randomat:register(EVENT)