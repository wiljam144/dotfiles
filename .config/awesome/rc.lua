local gears               = require("gears")
local awful               = require("awful")
                            require("awful.autofocus")
local wibox               = require("wibox")
local beautiful           = require("beautiful")
local naughty             = require("naughty")

if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "There were errors during startup!",
                     text = awesome.startup_errors })
end

do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        if in_error then return end
        in_error = true
        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "An error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end

beautiful.init(gears.filesystem.get_themes_dir() .. "default/theme.lua")
beautiful.useless_gap = 6      
beautiful.border_width = 0
beautiful.border_focus = "#1e2229"
beautiful.border_normal = "#1e2229"

beautiful.font = "Go Mono 12"
beautiful.bg_normal = "#1e2229"
beautiful.fg_normal = "#dde1e7"

terminal = "alacritty"
modkey = "Mod4"

awful.layout.layouts = {
    awful.layout.suit.max,
    awful.layout.suit.tile.left,
}

require("stats")

local taglist_buttons = gears.table.join(
    awful.button({ }, 1, function(t) t:view_only() end)
)

local function stat_widget(index)
    local tb = wibox.widget.textbox()
    awesome.connect_signal("stats::update", function(...)
        tb.text = select(index, ...)
    end)
    return wibox.widget {
        tb,
        left = 30, right = 6,
        widget = wibox.container.margin,
    }
end

local function create_bar(s)
    local taglist = awful.widget.taglist {
        screen  = s,
        filter  = function(t) return t.selected or #t:clients() > 0 end,
        buttons = taglist_buttons,
        layout  = { spacing = 16, layout = wibox.layout.fixed.horizontal },
        widget_template = {
            widget = wibox.widget.textbox,
            create_callback = function(self, t)
                self.text = (t.selected and "&" or "") .. t.index
            end,
            update_callback = function(self, t)
                self.text = (t.selected and "&" or "") .. t.index
            end,
        },
    }

    local weekday = awful.widget.watch("env LC_ALL=C date +%a", 10)
    local clock   = wibox.widget.textclock("<b>%H:%M:%S</b>", 1)
    local date    = wibox.widget.textclock("%m-%d", 10)

    local center = wibox.widget {
        weekday, clock, date,
        spacing = 30,
        layout  = wibox.layout.fixed.horizontal,
    }

    local right = wibox.widget {
        stat_widget(1), stat_widget(2), stat_widget(3),
        layout = wibox.layout.fixed.horizontal,
    }

    s.mywibox = awful.wibar {
        position = "top",
        screen   = s,
        height   = 30,
        bg       = "#1e2229",
        fg       = "#dde1e7",
    }

    s.mywibox:setup {
        layout = wibox.layout.align.horizontal,
        expand = "none",  
        { 
            taglist,
            left = 6,
            widget = wibox.container.margin,
        },
        center, 
        { 
            right,
            right = 6,
            widget = wibox.container.margin,
        },
    }
end

awful.screen.connect_for_each_screen(function(s)
    gears.wallpaper.maximized(os.getenv("HOME") .. "/Custom/wall2.jpg", s)
    awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9" }, s, awful.layout.layouts[2])
    create_bar(s)
end)

require("bindings")

awful.rules.rules = {
    { rule = { },
      properties = { border_width = beautiful.border_width,
                     border_color = beautiful.border_normal,
                     tag = nil,
                     switch_to_tags = false,
                     focus = awful.client.focus.filter,
                     raise = true,
                     keys = clientkeys,
                     buttons = clientbuttons,
                     screen = awful.screen.preferred,
                     placement = awful.placement.no_overlap+awful.placement.no_offscreen
      }
    },

    { rule = { class = "Emacs" },
      properties = { size_hints_honor = false }
    },

    { rule_any = {
        type = { "dialog" },
        role = { "pop-up" }
    }, properties = { floating = true }
    },
}

client.connect_signal("manage", function (c)
   if awesome.startup
      and not c.size_hints.user_position
      and not c.size_hints.program_position then
        awful.placement.no_offscreen(c)
   end
end)

client.connect_signal("mouse::enter", function(c)
    c:emit_signal("request::activate", "mouse_enter", {raise = false})
end)
client.connect_signal("focus", function(c) c.border_color = beautiful.border_focus end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)
