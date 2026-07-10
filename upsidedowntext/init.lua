local modname = core.get_current_modname()

-- Configuration state variables
local flip_enabled = false

-- Upside-down character mapping table
local flip_map = {
    ["a"] = "ɐ", ["b"] = "q", ["c"] = "ɔ", ["d"] = "p", ["e"] = "ǝ", ["f"] = "ɟ",
    ["g"] = "ƃ", ["h"] = "ɥ", ["i"] = "ᴉ", ["j"] = "ɾ", ["k"] = "ʞ", ["l"] = "l",
    ["m"] = "ɯ", ["n"] = "u", ["o"] = "o", ["p"] = "d", ["q"] = "b", ["r"] = "ɹ",
    ["s"] = "s", ["t"] = "ʇ", ["u"] = "n", ["v"] = "ʌ", ["w"] = "ʍ", ["x"] = "x",
    ["y"] = "ʎ", ["z"] = "z",
    
    ["A"] = "∀", ["B"] = "𐐒", ["C"] = "Ɔ", ["D"] = "◖", ["E"] = "Ǝ", ["F"] = "Ⅎ",
    ["G"] = "⅁", ["H"] = "H", ["I"] = "I", ["J"] = "ſ", ["K"] = "ʞ", ["L"] = "˥",
    ["M"] = "W", ["N"] = "N", ["O"] = "O", ["P"] = "Ԁ", ["Q"] = "Ό", ["R"] = "ᴚ",
    ["S"] = "S", ["T"] = "┴", ["U"] = "∩", ["V"] = "Λ", ["W"] = "M", ["X"] = "X",
    ["Y"] = "⅄", ["Z"] = "Z",
    
    ["1"] = "Ɩ", ["2"] = "ᄅ", ["3"] = "Ɛ", ["4"] = "ㄣ", ["5"] = "ϛ", 
    ["6"] = "9", ["7"] = "ㄥ", ["8"] = "8", ["9"] = "6", ["0"] = "0",
    
    ["."] = "˙", [","] = "‘", ["'"] = ",", ['"'] = "„", ["?"] = "¿", 
    ["!"] = "¡", ["("] = ")", [")"] = "(", ["["] = "]", ["]"] = "[",
    ["{"] = "}", ["}"] = "{", ["<"] = ">", [">"] = "<", ["_"] = "‾"
}

-- Helper function to flip and reverse text string
local function flip_text(text)
    if text:sub(1, 1) == "/" or text:sub(1, 1) == "." then
        return text -- Ignore system/chat commands
    end

    local result = ""
    -- Loop backwards through the string to reverse it
    for i = #text, 1, -1 do
        local char = text:sub(i, i)
        -- Substitute if it's in our map, otherwise leave original char
        result = result .. (flip_map[char] or char)
    end

    return result
end

-- ==================== COMMANDS ====================

core.register_chatcommand("flipstop", {
    description = "Turn off upside down talking mode",
    func = function()
        flip_enabled = false
        return true, "Text flipping deactivated. Gravity has been restored."
    end
})

core.register_chatcommand("flipstart", {
    description = "Turn on upside down talking mode",
    func = function()
        flip_enabled = true
        return true, "˙pǝʇɐʌᴉʇɔɐ ǝpoɯ dᴉlℲ"
    end
})

-- ==================== HOOKS ====================

-- Intercept outgoing text before it hits the server
core.register_on_sending_chat_message(function(message)
    if not flip_enabled then return false end -- Send normally if disabled

    local altered_message = flip_text(message)
    
    -- If the text was successfully modified, send it along instead
    if altered_message ~= message then
        core.send_chat_message(altered_message)
        return true -- Blocks the original normal message
    end

    return false
end)

-- Automatically disable on death
core.register_on_death(function() 
    flip_enabled = false 
end)

print("[" .. modname .. "] Text Flipper Loaded! Type .flipstart to begin.")
