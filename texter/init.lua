local center = {x=0, y=80, z=0}
local speed = 0.1 -- Delay between block steps (lower is faster)
local building = false

-- Font Dictionary: 5 rows high. Matrices can be 3 or 5 columns wide (1 = block, 0 = empty)
local font = {
    A = { {1,1,1}, {1,0,1}, {1,1,1}, {1,0,1}, {1,0,1} },
    B = { {1,1,0}, {1,0,1}, {1,1,0}, {1,0,1}, {1,1,0} },
    C = { {1,1,1}, {1,0,0}, {1,0,0}, {1,0,0}, {1,1,1} },
    D = { {1,1,0}, {1,0,1}, {1,0,1}, {1,0,1}, {1,1,0} },
    E = { {1,1,1}, {1,0,0}, {1,1,1}, {1,0,0}, {1,1,1} },
    F = { {1,1,1}, {1,0,0}, {1,1,0}, {1,0,0}, {1,0,0} },
    G = { {1,1,1}, {1,0,0}, {1,0,1}, {1,0,1}, {1,1,1} },
    H = { {1,0,1}, {1,0,1}, {1,1,1}, {1,0,1}, {1,0,1} },
    I = { {1,1,1}, {0,1,0}, {0,1,0}, {0,1,0}, {1,1,1} },
    J = { {0,0,1}, {0,0,1}, {0,0,1}, {1,0,1}, {1,1,1} },
    K = { {1,0,1}, {1,0,1}, {1,1,0}, {1,0,1}, {1,0,1} },
    L = { {1,0,0}, {1,0,0}, {1,0,0}, {1,0,0}, {1,1,1} },
    
    -- Upgraded to 5x5 Matrix Layout
    M = { {1,0,0,0,1}, {1,1,0,1,1}, {1,0,1,0,1}, {1,0,0,0,1}, {1,0,0,0,1} },
    N = { {1,0,0,0,1}, {1,1,0,0,1}, {1,0,1,0,1}, {1,0,0,1,1}, {1,0,0,0,1} },
    
    O = { {1,1,1}, {1,0,1}, {1,0,1}, {1,0,1}, {1,1,1} },
    P = { {1,1,1}, {1,0,1}, {1,1,1}, {1,0,0}, {1,0,0} },
    Q = { {1,1,1}, {1,0,1}, {1,0,1}, {1,1,1}, {0,0,1} },
    R = { {1,1,1}, {1,0,1}, {1,1,0}, {1,0,1}, {1,0,1} },
    S = { {1,1,1}, {1,0,0}, {1,1,1}, {0,0,1}, {1,1,1} },
    T = { {1,1,1}, {0,1,0}, {0,1,0}, {0,1,0}, {0,1,0} },
    U = { {1,0,1}, {1,0,1}, {1,0,1}, {1,0,1}, {1,1,1} },
    V = { {1,0,1}, {1,0,1}, {1,0,1}, {1,0,1}, {0,1,0} },
    
    -- Upgraded to 5x5 Matrix Layout
    W = { {1,0,0,0,1}, {1,0,0,0,1}, {1,0,1,0,1}, {1,1,0,1,1}, {1,0,0,0,1} },
    
    X = { {1,0,1}, {1,0,1}, {0,1,0}, {1,0,1}, {1,0,1} },
    Y = { {1,0,1}, {1,0,1}, {1,1,1}, {0,1,0}, {0,1,0} },
    Z = { {1,1,1}, {0,0,1}, {0,1,0}, {1,0,0}, {1,1,1} },
    
    -- Numbers 0-9
    ["0"] = { {1,1,1}, {1,0,1}, {1,0,1}, {1,0,1}, {1,1,1} },
    ["1"] = { {0,1,0}, {1,1,0}, {0,1,0}, {0,1,0}, {1,1,1} },
    ["2"] = { {1,1,1}, {0,0,1}, {1,1,1}, {1,0,0}, {1,1,1} },
    ["3"] = { {1,1,1}, {0,0,1}, {1,1,1}, {0,0,1}, {1,1,1} },
    ["4"] = { {1,0,1}, {1,0,1}, {1,1,1}, {0,0,1}, {0,0,1} },
    ["5"] = { {1,1,1}, {1,0,0}, {1,1,1}, {0,0,1}, {1,1,1} },
    ["6"] = { {1,1,1}, {1,0,0}, {1,1,1}, {1,0,1}, {1,1,1} },
    ["7"] = { {1,1,1}, {0,0,1}, {0,1,0}, {0,1,0}, {0,1,0} },
    ["8"] = { {1,1,1}, {1,0,1}, {1,1,1}, {1,0,1}, {1,1,1} },
    ["9"] = { {1,1,1}, {1,0,1}, {1,1,1}, {0,0,1}, {1,1,1} },
    
    [" "] = { {0,0,0}, {0,0,0}, {0,0,0}, {0,0,0}, {0,0,0} }
}

-- Target tracking variables
local build_queue = {}
local current_index = 1
local timer = 0

local function generate_text_path(text)
    build_queue = {}
    text = text:upper() 
    
    local cursor_x = 0
    
    for i = 1, #text do
        local char = text:sub(i, i)
        local matrix = font[char] or font[" "] 
        
        -- Dynamically determine character width (handles 3 or 5 blocks natively)
        local char_width = #matrix[1]
        
        -- Loop through the character matrix
        for row = 1, 5 do
            for col = 1, char_width do
                if matrix[row][col] == 1 then
                    table.insert(build_queue, {
                        x = center.x + cursor_x + (col - 1),
                        y = center.y + (5 - row), -- Keep row 1 at the top
                        z = center.z
                    })
                end
            end
        end
        -- Adjust cursor progression dynamically: character width + 1 block gap spacing
        cursor_x = cursor_x + char_width + 1 
    end
end

core.register_globalstep(function(dtime)
    if not building then return end

    timer = timer + dtime
    if timer >= speed then
        timer = 0
        
        local player = core.localplayer
        if not player or current_index > #build_queue then
            building = false
            core.display_chat_message("Text printing completed!")
            return
        end
        
        local target_pos = build_queue[current_index]
        player:set_pos(target_pos)
        current_index = current_index + 1
    end
end)

-- ==================== COMMANDS ====================

core.register_chatcommand("btext", {
    params = "<text>",
    description = "Autobuilds text dynamically shifting between 3-wide and 5-wide letter matrices",
    func = function(param)
        if param == "" then
            return false, "Please provide a text message. Usage: .btext WIN"
        end
        
        local player = core.localplayer
        if not player then return false, "No player found." end
        
        local p_pos = player:get_pos()
        center = {x = math.floor(p_pos.x), y = math.floor(p_pos.y), z = math.floor(p_pos.z)}
        
        generate_text_path(param)
        
        current_index = 1
        timer = 0
        building = true
        return true, "Text printing sequence initialized for: '" .. param .. "'"
    end
})

core.register_chatcommand("btextstop", {
    description = "Abort active text generation path routing",
    func = function()
        building = false
        return true, "Text printer halted."
    end
})
