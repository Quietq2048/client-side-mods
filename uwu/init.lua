local modname = core.get_current_modname()

-- Configuration state variables
local uwu_enabled = false
local mode = "full" -- Modes: "light", "full", "stutter"

-- Lists of cute faces/emotes to append
local faces = { " uwu", " owo", " >w<", " ^w^", " :3", " (˘ ³˘)♥", " (U ᵕ U❁)" }

-- Helper function to "uwu-ify" text
local function uwuify(text)
    if text:sub(1, 1) == "/" or text:sub(1, 1) == "." then
        return text -- Ignore commands so we don't break game actions
    end

    -- Force lowercase if in full mode
    if mode == "full" or mode == "stutter" then
        text = text:lower()
    end

    -- Basic substitutions
    text = text:gsub("r", "w")
    text = text:gsub("l", "w")
    text = text:gsub("R", "W")
    text = text:gsub("L", "W")
    text = text:gsub("ove", "uv")
    text = text:gsub("no", "nyo")
    text = text:gsub("na", "nya")
    text = text:gsub("ne", "nye")
    text = text:gsub("ni", "nyi")
    text = text:gsub("nu", "nyu")

    -- Mode-specific adjustments
    if mode == "stutter" then
        -- Adds a stutter to words starting with certain letters (e.g., "w-what")
        text = text:gsub("%f[%a]([bcdfghjklmnpqrstvwxyz])", "%1-%1")
    end

    -- Append a random face/suffix at the end of the sentence
    if mode == "full" or mode == "stutter" then
        math.randomseed(os.time())
        local random_face = faces[math.random(#faces)]
        text = text .. random_face
    end

    return text
end

-- ==================== COMMANDS ====================

core.register_chatcommand("uwustop", {
    description = "Turn off UWU talking mode",
    func = function()
        uwu_enabled = false
        return true, "UwU mode deactivated. Back to boring adult speak."
    end
})

core.register_chatcommand("uwustart", {
    params = "[mode]",
    description = "Turn on UWU talking mode (modes: light, full, stutter)",
    func = function(param)
        if param and param ~= "" then
            if param == "light" or param == "full" or param == "stutter" then
                mode = param
            else
                return false, "Invalid mode! Choose from: light, full, stutter"
            end
        else
            mode = "full" -- Default fallback
        end

        uwu_enabled = true
        return true, "UwU mode activated! Mode set to: " .. mode .. " (◕‿◕✿)"
    end
})

-- ==================== HOOKS ====================

-- Intercept outgoing text before it hits the server
core.register_on_sending_chat_message(function(message)
    if not uwu_enabled then return false end -- Send normally if disabled

    local altered_message = uwuify(message)
    
    -- If the text was changed, send the modified version instead
    if altered_message ~= message then
        core.send_chat_message(altered_message)
        return true -- Blocks the original unmodified message from sending
    end

    return false
end)

-- Automatically disable on death just like the reference script
core.register_on_death(function() 
    uwu_enabled = false 
end)

print("[" .. modname .. "] UwU Translator Loaded! Type .uwustart to begin.")
