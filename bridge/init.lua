-- 1. Configuration variables at the very top
local BUILD_RANGE = 4.0
local PLACEMENT_OFFSET = 0.01

-- 2. Helper distance function
local function get_distance(pos1, pos2)
    return math.sqrt((pos1.x - pos2.x)^2 + (pos1.y - pos2.y)^2 + (pos1.z - pos2.z)^2)
end

-- 3. The logic function MUST be defined before the command calls it
local function build_csm_line(start_pos, length, width, direction)
    local player = minetest.localplayer
    if not player then return end
    
    local held_item = player:get_wielded_item()
    local block_name = held_item:get_name()
    
    if block_name == "" or minetest.get_node_def(block_name).drawtype == "airlike" then
        minetest.display_chat_message("[CSM] Error: You must hold a valid block in your hand!")
        return false
    end

    if get_distance(player:get_pos(), start_pos) > BUILD_RANGE then
        minetest.display_chat_message("[CSM] Target out of range!")
        return false
    end

    local cross_dir = (direction == "x") and "z" or "x"

    for l = 0, length - 1 do
        for w = 0, width - 1 do
            local target_pos = {
                x = start_pos.x + (direction == "x" and l or 0) + (cross_dir == "x" and w or 0),
                y = start_pos.y,
                z = start_pos.z + (direction == "z" and l or 0) + (cross_dir == "z" and w or 0)
            }

            local final_pos = {
                x = target_pos.x + PLACEMENT_OFFSET,
                y = target_pos.y + PLACEMENT_OFFSET,
                z = target_pos.z + PLACEMENT_OFFSET
            }

            if get_distance(player:get_pos(), final_pos) <= BUILD_RANGE then
                minetest.place_node(final_pos, {name = block_name})
            end
        end
    end
    
    minetest.display_chat_message("[CSM] Built line using: " .. block_name)
    return true
end

-- 4. Register the chat command at the VERY BOTTOM
minetest.register_chatcommand("bridge", {
    params = "<length> [width]",
    description = "Builds a flat 2D line using the held block in the direction you are facing",
    func = function(param)
        local length_str, width_str = param:match("^(%d+)%s*(%d*)$")
        if not length_str then
            minetest.display_chat_message("[CSM] Usage: .bridge <length> [width]")
            return
        end
        
        local length = tonumber(length_str)
        local width = tonumber(width_str) or 1

        local player = minetest.localplayer
        if not player then return end
        
        local p_pos = player:get_pos()
        local start_pos = {
            x = math.floor(p_pos.x + 0.5),
            y = math.floor(p_pos.y - 0.5),
            z = math.floor(p_pos.z + 0.5)
        }

        local yaw = player:get_yaw()
        local direction = "z"
        
        local degree = math.deg(yaw) % 360
        if (degree > 45 and degree <= 135) or (degree > 225 and degree <= 315) then
            direction = "x"
        end

        -- This will now find the local function successfully!
        build_csm_line(start_pos, length, width, direction)
    end,
})
