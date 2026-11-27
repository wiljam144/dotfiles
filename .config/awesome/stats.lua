local gears = require("gears")

local function read_file(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

local function read_cpu_temp()
    local p = io.popen("cat /sys/devices/platform/thinkpad_hwmon/hwmon/hwmon*/temp1_input 2>/dev/null")
    if not p then return nil end
    local s = p:read("*l")
    p:close()
    local n = tonumber(s)
    return n and math.floor(n / 1000 + 0.5) or nil
end

local last_total, last_idle = 0, 0
local function read_cpu_usage()
    local line = (read_file("/proc/stat") or ""):match("^cpu%s+([^\n]+)")
    if not line then return 0 end
    local vals, total = {}, 0
    for v in line:gmatch("%d+") do
        vals[#vals + 1] = tonumber(v)
    end
    for i = 1, math.min(8, #vals) do total = total + vals[i] end
    local idle = (vals[4] or 0) + (vals[5] or 0)
    local dt, di = total - last_total, idle - last_idle
    last_total, last_idle = total, idle
    if dt <= 0 then return 0 end
    return math.floor((1 - di / dt) * 100 + 0.5)
end

local function read_ram()
    local info = read_file("/proc/meminfo") or ""
    local total = tonumber(info:match("MemTotal:%s+(%d+)")) or 0
    local avail = tonumber(info:match("MemAvailable:%s+(%d+)")) or 0
    return (total - avail) * 1024 / 1e9, total * 1024 / 1e9
end

local function read_battery()
    local cap = (read_file("/sys/class/power_supply/BAT0/capacity") or "?"):gsub("%s+", "")
    local status = (read_file("/sys/class/power_supply/BAT0/status") or ""):gsub("%s+", "")
    return cap, status == "Charging" and "+" or ""
end

gears.timer {
    timeout = 2,
    call_now = true,
    autostart = true,
    callback = function()
        local temp = read_cpu_temp()
        local used, total = read_ram()
        local cap, charging = read_battery()
        awesome.emit_signal("stats::update",
            string.format("CPU %d%%/%s°C", read_cpu_usage(), temp and tostring(temp) or "?"),
            string.format("RAM %.1f/%.1f GB", used, total),
            string.format("BAT %s%%%s", cap, charging))
    end
}
