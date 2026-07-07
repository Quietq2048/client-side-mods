local modname = core.get_current_modname()

local target_name = nil
local following = false
local speed = 7.0
local stop_distance = 3.0

local function get_target_pos()
    if not target_name then return nil end
    
    -- Safer way to get player
    for _, player in ipairs(core.get_connected_players() or {}) do
        if player:get_name() == target_name then
            return player:get_pos()
        end
    end
    return nil
end

local function follow_step()
    if not following then return end

    local my_pos = core.localplayer:get_pos()
    local target_pos = get_target_pos()

    if not my_pos or not target_pos then
        following = false
        target_name = nil
        return
    end

    local dist = vector.distance(my_pos, target_pos)
    if dist <= stop_distance then
        return
    end

    local dir = vector.direction(my_pos, target_pos)
    local move = vector.multiply(dir, speed * 0.05)

    core.localplayer:set_pos(vector.add(my_pos, move))
end

core.register_chatcommand("follow", {
    params = "<playername> | stop",
    description = "Auto follow a player",
    func = function(param)
        if param == "stop" or param == "" then
            following = false
            target_name = nil
            return true, "Stopped following."
        end

        -- Check if player exists
        local found = false
        for _, p in ipairs(core.get_connected_players() or {}) do
            if p:get_name() == param then
                found = true
                break
            end
        end

        if found then
            target_name = param
            following = true
            return true, "Now following " .. param
        else
            return false, "Player '" .. param .. "' not found."
        end
    end
})

core.register_globalstep(function(dtime)
    follow_step()
end)

print("[" .. modname .. "] Fixed Auto Follow loaded!")
print("Command: .follow <playername>  or  .follow stop")
