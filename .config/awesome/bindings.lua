local gears = require("gears")
local awful = require("awful")

root.buttons(gears.table.join(
    awful.button({ modkey }, 1, awful.mouse.client.move),
    awful.button({ modkey }, 3, awful.mouse.client.resize)
))

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c) client.focus = c; c:raise() end),
    awful.button({ modkey }, 1, awful.mouse.client.move),
    awful.button({ modkey }, 3, awful.mouse.client.resize)
)

globalkeys = gears.table.join(
    awful.key({ modkey,            }, "Return", function () awful.spawn(terminal) end, {description = "open terminal", group = "launcher"}),
    awful.key({ modkey,            }, "d",      function () awful.spawn("rofi -show drun") end, {description = "app launcher", group = "launcher"}),
    awful.key({ modkey,            }, "Print",  function () awful.spawn("flameshot gui") end),

    awful.key({ modkey,            }, "q",      function () if client.focus then client.focus:kill() end end, {description = "close client", group = "client"}),
    awful.key({ modkey,            }, "j",      function () awful.client.focus.byidx( 1) end, {description = "focus next", group = "client"}),
    awful.key({ modkey,            }, "k",      function () awful.client.focus.byidx(-1) end, {description = "focus previous", group = "client"}),
    awful.key({ modkey, "Shift"    }, "j",      function () awful.client.swap.byidx(  1)    end, {description = "swap with next", group = "client"}),
    awful.key({ modkey, "Shift"    }, "k",      function () awful.client.swap.byidx( -1)    end, {description = "swap with previous", group = "client"}),

    awful.key({ modkey,            }, "h",      function () awful.tag.incmwfact( 0.05)         end, {description = "increase master width", group = "layout"}),
    awful.key({ modkey,            }, "l",      function () awful.tag.incmwfact(-0.05)         end, {description = "decrease master width", group = "layout"}),
    awful.key({ modkey,            }, "t",  function () awful.layout.inc( 1)                end, {description = "select next layout", group = "layout"}),
    awful.key({ modkey, "Shift"    }, "t",  function () awful.layout.inc(-1)                end, {description = "select previous layout", group = "layout"}),

    awful.key({ modkey, "Shift" }, "r",     awesome.restart, {description = "reload awesome", group = "awesome"}),
    awful.key({ modkey, "Shift"    }, "c",      awesome.quit, {description = "quit awesome", group = "awesome"}),

    awful.key({ }, "XF86MonBrightnessDown", function () awful.spawn("brightnessctl set 10%-%") end),
    awful.key({ }, "XF86MonBrightnessUp", function () awful.spawn("brightnessctl set 10%+%") end)
)

for i = 1, 9 do
    globalkeys = gears.table.join(globalkeys,
        awful.key({ modkey }, "#" .. i + 9,
                  function ()
                        local screen = awful.screen.focused()
                        local tag = screen.tags[i]
                        if tag then tag:view_only() end
                  end,
                  {description = "view tag #"..i, group = "tag"}),
        awful.key({ modkey, "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then client.focus:move_to_tag(tag) end
                       end
                  end,
                  {description = "move focused client to tag #"..i, group = "tag"})
    )
end

root.keys(globalkeys)

clientkeys = gears.table.join(
    awful.key({ modkey, "Shift" }, "f",     function (c) c.fullscreen = not c.fullscreen; c:raise() end, {description = "toggle fullscreen", group = "client"}),
    awful.key({ modkey,          }, "space", function (c) c.floating = not c.floating end, {description = "toggle floating", group = "client"}),
    awful.key({ modkey, "Shift" }, "m", function (c) c.maximized = not c.maximized end, {description = "toggle maximized", group = "client"})
)
