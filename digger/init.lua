-- Configuration
local BUILD_RANGE = 4.0
local DIG_RANGE = 7.0 -- Adjusted to 7 meters for the auto-digger search radius
local PLACEMENT_OFFSET = 0.01

-- Persistent Storage setup (must be called at mod load time)
local storage = minetest.get_mod_storage()

-- Helper functions to load/save target block data
local target_blocks = {}

local function save_targets()
    storage:set_string("target_blocks", minetest.serialize(target_blocks))
end

local function load_targets()
    local raw_data = storage:get_string("target_blocks")
    if raw_data and raw_data ~= "" then
        local loaded = minetest.deserialize(raw_data)
        if type(loaded) == "table" then
            target_blocks = loaded
        end
    end
end

-- Load targets on startup
load_targets()

-- Toggle variables to turn the features on/off
local auto_bridge_enabled = false
local auto_digger_enabled = false

-- Helper function to calculate distance
local function get_distance(pos1, pos2)
    return math.sqrt((pos1.x - pos2.x)^2 + (pos1.y - pos2.y)^2 + (pos1.z - pos2.z)^2)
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
-- AUTO-DIGGER FEATURE
-- ==========================================

-- Scans and automatically digs any matching blocks from your target list while in range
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
                    
                    -- Check if this block name exists in our target list table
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
    params = "[add <node> | remove <node> | list | clear | on | off]",
    description = "Manages and toggles the auto-digger CSM target nodes",
    func = function(param)
        local args = {}
        for word in string.gmatch(param or "", "%S+") do
            table.insert(args, word)
        end

        local action = string.lower(args[1] or "")
        local node_name = args[2]

        if action == "add" then
            if not node_name then
                minetest.display_chat_message("[CSM] Usage: .digger add <nodename>")
                return
            end
            target_blocks[node_name] = true
            save_targets()
            minetest.display_chat_message("[CSM] Added target: " .. node_name)

        elseif action == "remove" or action == "del" then
            if not node_name then
                minetest.display_chat_message("[CSM] Usage: .digger remove <nodename>")
                return
            end
            if target_blocks[node_name] then
                target_blocks[node_name] = nil
                save_targets()
                minetest.display_chat_message("[CSM] Removed target: " .. node_name)
            else
                minetest.display_chat_message("[CSM] Target not found: " .. node_name)
            end

        elseif action == "list" then
            local list = {}
            for name in pairs(target_blocks) do
                table.insert(list, name)
            end
            if #list == 0 then
                minetest.display_chat_message("[CSM] Digger target list is empty.")
            else
                minetest.display_chat_message("[CSM] Target nodes: " .. table.concat(list, ", "))
            end

        elseif action == "clear" then
            target_blocks = {}
            save_targets()
            minetest.display_chat_message("[CSM] Cleared all digger targets.")

        elseif action == "on" then
            auto_digger_enabled = true
            minetest.display_chat_message("[CSM] Auto-Digger: ENABLED")

        elseif action == "off" then
            auto_digger_enabled = false
            minetest.display_chat_message("[CSM] Auto-Digger: DISABLED")

        else
            auto_digger_enabled = not auto_digger_enabled
            if auto_digger_enabled then
                minetest.display_chat_message("[CSM] Auto-Digger: ENABLED")
            else
                minetest.display_chat_message("[CSM] Auto-Digger: DISABLED")
            end
        end
    end,
})
