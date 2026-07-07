-- Configuration
local BUILD_RANGE = 4.0
local DIG_RANGE = 7.0 -- Adjusted to 7 meters for the auto-digger search radius
local PLACEMENT_OFFSET = 0.01

-- Toggle variables to turn the features on/off
local auto_bridge_enabled = false
local auto_digger_enabled = false

-- Reverse buildbot state
local target_blocks = {} -- Stores a list of all block types you have manually dug

-- Helper function to calculate distance
local function get_distance(pos1, pos2)
    return math.sqrt((pos1.x - pos2.x)^2 + (pos1.y - pos2.y)^2 + (pos1.z - pos2.z)^2)
end

-- List of ignorable non-solid blocks
local function is_diggable(node_name)
    if node_name == "air" or node_name == "ignore" or node_name == "" then
        return false
    end
    return true
end

-- ==========================================
-- AUTO-BRIDGE FEATURE
-- ==========================================
local function auto_build_step()
    if not auto_bridge_enabled then return end

    local player = minetest.localplayer
    if not player then return end

    local held_item = player:get_wielded_item()
    local block_name = held_item:get_name()
    if block_name == "" or minetest.get_node_def(block_name).drawtype == "airlike" then
        return 
    end

    local p_pos = player:get_pos()
    local yaw = player:get_yaw()
    
    local look_x = -math.sin(yaw)
    local look_z = math.cos(yaw)

    local target_pos = {
        x = math.floor(p_pos.x + look_x + 0.5),
        y = math.floor(p_pos.y - 0.5),
        z = math.floor(p_pos.z + look_z + 0.5)
    }

    local current_node = minetest.get_node_or_nil(target_pos)
    if current_node and current_node.name ~= "air" then
        return
    end

    local final_pos = {
        x = target_pos.x + PLACEMENT_OFFSET,
        y = target_pos.y + PLACEMENT_OFFSET,
        z = target_pos.z + PLACEMENT_OFFSET
    }

    if get_distance(p_pos, final_pos) <= BUILD_RANGE then
        minetest.place_node(final_pos, {name = block_name})
    end
end

minetest.register_globalstep(auto_build_step)

-- ==========================================
-- AUTO-DIGGER FEATURE (MULTI-BLOCK REVERSE BUILDBOT)
-- ==========================================

-- 1. Adds any manually dug block type to the target list
minetest.register_on_punchnode(function(pos, node)
    if not auto_digger_enabled then return end

    local player = minetest.localplayer
    if not player then return end

    local p_pos = player:get_pos()
    if get_distance(p_pos, pos) > DIG_RANGE then return end

    local current_node = minetest.get_node_or_nil(pos)
    if current_node and is_diggable(current_node.name) then
        -- Add to our list if it isn't already being tracked
        if not target_blocks[current_node.name] then
            target_blocks[current_node.name] = true
            minetest.display_chat_message("[CSM] Added target: " .. current_node.name)
        end
        minetest.dig_node(pos) -- Break the initial block
    end
end)

-- 2. Scans and automatically digs any matching blocks from your list while in range
local function auto_dig_step()
    if not auto_digger_enabled or next(target_blocks) == nil then return end

    local player = minetest.localplayer
    if not player then return end

    local p_pos = player:get_pos()
    
    -- Center position around the player's current coordinate
    local center_x = math.floor(p_pos.x + 0.5)
    local center_y = math.floor(p_pos.y + 0.5)
    local center_z = math.floor(p_pos.z + 0.5)

    -- Scan a box matching the 7-meter spherical reach range
    local r = math.ceil(DIG_RANGE)
    for dx = -r, r do
        for dy = -r, r do
            for dz = -r, r do
                local dig_pos = {x = center_x + dx, y = center_y + dy, z = center_z + dz}
                
                -- Check if the specific coordinate is inside the 7-meter sphere reach limits
                if get_distance(p_pos, dig_pos) <= DIG_RANGE then
                    local current_node = minetest.get_node_or_nil(dig_pos)
                    
                    -- Check if this block name exists in our tracked list table
                    if current_node and target_blocks[current_node.name] then
                        minetest.dig_node(dig_pos)
                        return -- Dig one block per physics step to prevent server rubberbanding
                    end
                end
            end
        end
    end
end

minetest.register_globalstep(auto_dig_step)

-- ==========================================
-- CHAT COMMAND REGISTRATIONS
-- ==========================================

-- .bridge Command
minetest.register_chatcommand("bridge", {
    params = "",
    description = "Toggles runtime continuous bridge building on or off",
    func = function()
        auto_bridge_enabled = not auto_bridge_enabled
        if auto_bridge_enabled then
            minetest.display_chat_message("[CSM] Auto-Bridge: ENABLED")
        else
            minetest.display_chat_message("[CSM] Auto-Bridge: DISABLED")
        end
    end,
})

-- .digger Command
minetest.register_chatcommand("digger", {
    params = "[on|off]",
    description = "Toggles autonomous multi-block digger mode within 7 meters",
    func = function(param)
        local lower_param = string.lower(param or "")
        
        if lower_param == "on" then
            auto_digger_enabled = true
            target_blocks = {} -- Clear old targets
            minetest.display_chat_message("[CSM] Multi-Digger: ENABLED (Dig blocks manually to add them to your target list)")
        elseif lower_param == "off" then
            auto_digger_enabled = false
            target_blocks = {}
            minetest.display_chat_message("[CSM] Multi-Digger: DISABLED")
        else
            auto_digger_enabled = not auto_digger_enabled
            target_blocks = {}
            if auto_digger_enabled then
                minetest.display_chat_message("[CSM] Multi-Digger: ENABLED (Dig blocks manually to add them to your target list)")
            else
                minetest.display_chat_message("[CSM] Multi-Digger: DISABLED")
            end
        end
    end,
})
