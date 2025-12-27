-- EV12 Bot - Luanti 5.14.0 Edition
local bot_entity_ref = nil

-- Rejestracja jednostki z wykorzystaniem nowszych standardów API
minetest.register_entity("ev12:bot", {
    initial_properties = {
        physical = true,
        collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3}, -- Nieco wyższy dla realizmu
        visual = "cube",
        textures = {
            "bot_top.png", "bot_bottom.png", "bot_side.png", 
            "bot_side.png", "bot_side.png", "bot_side.png"
        },
        static_save = true,
        infotext = "Bot EV12 (v5.14.0)",
    },

    on_activate = function(self, staticdata, dtime_s)
        bot_entity_ref = self.object
        minetest.log("action", "[EV12] Bot zainicjalizowany w świecie.")
    end,

    on_punch = function(self, puncher)
        if puncher:is_player() then
            minetest.chat_send_player(puncher:get_player_name(), "Bot: Auć! Nie bij mnie!")
        end
    end,
})

-- Nowoczesna obsługa czatu (register_on_chat_message bywa wypierane przez register_on_sending_chat_messages w nowszych API, ale to pozostaje stabilne)
minetest.register_on_chat_message(function(name, message)
    if not message:find("!") == 1 then return end
    
    local cmd_parts = message:sub(2):split(" ")
    local cmd = cmd_parts[1] and cmd_parts[1]:lower()
    local param = cmd_parts[2]

    -- Sprawdzenie czy bot żyje
    if not bot_entity_ref or not bot_entity_ref:get_pos() then
        if cmd == "przywolaj" then
            local player = minetest.get_player_by_name(name)
            if player then
                bot_entity_ref = minetest.add_entity(player:get_pos(), "ev12:bot")
                minetest.chat_send_player(name, "Bot: Jestem na Twoje rozkazy!")
            end
            return true
        end
        return false -- Jeśli bot nie istnieje, nie reaguj na resztę komend
    end

    local pos = bot_entity_ref:get_pos()

    if cmd == "dom" then
        -- Użycie minetest.bulk_set_node (jeśli dostępne w 5.14.0) dla szybkości
        for x = -2, 2 do
            for z = -2, 2 do
                for y = 0, 3 do
                    local b_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    if y == 0 or y == 3 or math.abs(x) == 2 or math.abs(z) == 2 then
                        minetest.set_node(b_pos, {name = "default:brick"})
                    else
                        minetest.remove_node(b_pos)
                    end
                end
            end
        end
        minetest.chat_send_player(name, "Bot: Dom z cegły wybudowany!")
        return true

    elseif cmd == "skacz" then
        bot_entity_ref:set_velocity({x=0, y=10, z=0})
        minetest.chat_send_player(name, "Bot: Hop!")
        return true
    end
end)