-- .ghost <texture_name> [duration]
-- Examples: 
-- .ghost default_diamond_block.png
-- .ghost default_wood.png 10
core.register_chatcommand("ghost", {
    params = "<texture> [duration]",
    description = "Spawn a client-side ghost block using any valid texture file string",
    func = function(param)
        local player = core.localplayer
        if not player then return false, "Player not found." end
        
        -- Parse the custom texture file name and optional expiration timer
        local texture_name, duration = param:match("^([%a%d_.-]+)%s*([%d.-]*)$")
        
        if not texture_name or texture_name == "" then
            return false, "Usage: .ghost <texture_file.png> [duration_seconds]"
        end
        
        -- Default to 20 seconds if no duration is typed
        local time_limit = tonumber(duration) or 20.0
        
        local pos = player:get_pos()
        local block_pos = {
            x = math.floor(pos.x + 0.5),
            y = math.floor(pos.y),
            z = math.floor(pos.z + 0.5)
        }
        
        core.add_particle({
            pos = block_pos,
            velocity = {x=0, y=0, z=0},
            acceleration = {x=0, y=0, z=0},
            expirationtime = time_limit,
            size = 11, -- Scale fits standard block bounding criteria
            collisiondetection = false,
            vertical = false,
            texture = texture_name .. "^[opacity:180", 
        })
        
        return true, "Spawned ghost visual [" .. texture_name .. "] for " .. time_limit .. "s at " .. core.pos_to_string(block_pos)
    end
})
