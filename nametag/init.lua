local modname = core.get_current_modname()

local function set_nametag(text, color, size)
    local player = core.localplayer
    if not player or not player.set_nametag then
        return false, "Nametag editing not supported on this client"
    end

    player:set_nametag({
        text = text or player:get_player_name(),
        color = color or {r = 255, g = 255, b = 255, a = 255},
        size = size or 1.0
    })
    return true
end

core.register_chatcommand("nametag", {
    params = "color <r g b> | size <number> | prefix <text> | reset",
    description = "Nametag hacks",
    func = function(param)
        if param == "reset" then
            local player = core.localplayer
            if player and player.set_nametag then
                player:set_nametag({text = player:get_player_name()})
            end
            return true, "Nametag reset"
        end

        if param:find("^color") then
            local r, g, b = param:match("color%s+(%d+)%s+(%d+)%s+(%d+)")
            if r and g and b then
                set_nametag(nil, {r=tonumber(r), g=tonumber(g), b=tonumber(b), a=255})
                return true, "Nametag color updated"
            end
        elseif param:find("^size") then
            local s = param:match("size%s+([%d.]+)")
            if s then
                set_nametag(nil, nil, tonumber(s))
                return true, "Nametag size set to " .. s
            end
        elseif param:find("^prefix") then
            local prefix = param:match("prefix%s+(.+)")
            if prefix then
                local player = core.localplayer
                if player then
                    set_nametag("[" .. prefix .. "] " .. player:get_player_name())
                    return true, "Prefix added"
                end
            end
        end

        return false, "Usage: .nametag color r g b | size <num> | prefix <text> | reset"
    end
})

print("[" .. modname .. "] Nametag Hacks (Fixed) loaded!")
print("Try: .nametag color 255 0 255")
print(".nametag size 2")
print(".nametag prefix VIP")
print(".nametag reset")
