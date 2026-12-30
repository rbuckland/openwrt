-- Channel airtime and per-station retries and failures, from iw
local function lines(cmd)
  local p = io.popen(cmd)
  local out = {}
  if p then for l in p:lines() do out[#out + 1] = l end p:close() end
  return out
end

local function scrape()
  local active = metric("wifi_channel_active_ms_total", "counter")
  local busy = metric("wifi_channel_busy_ms_total", "counter")
  local tx = metric("wifi_channel_transmit_ms_total", "counter")
  local noise = metric("wifi_channel_noise_dbm", "gauge")
  local retries = metric("wifi_station_tx_retries_total", "counter")
  local failed = metric("wifi_station_tx_failed_total", "counter")

  for _, l in ipairs(lines("iw dev")) do
    local ifname = l:match("Interface (%S+)")
    if ifname and ifname:match("^phy%d+%-ap%d+$") then
      local lab, inuse = { ifname = ifname }, false
      for _, s in ipairs(lines("iw dev " .. ifname .. " survey dump")) do
        if s:match("frequency:") then inuse = s:match("in use") ~= nil end
        if inuse then
          local v = s:match("channel active time:%s+(%d+)") if v then active(lab, tonumber(v)) end
          v = s:match("channel busy time:%s+(%d+)") if v then busy(lab, tonumber(v)) end
          v = s:match("channel transmit time:%s+(%d+)") if v then tx(lab, tonumber(v)) end
          v = s:match("noise:%s+(%-?%d+)") if v then noise(lab, tonumber(v)) end
        end
      end
      local mac
      for _, s in ipairs(lines("iw dev " .. ifname .. " station dump")) do
        mac = s:match("^Station (%S+)") or mac
        local r = s:match("tx retries:%s+(%d+)")
        if r then retries({ ifname = ifname, mac = mac:upper() }, tonumber(r)) end
        local f = s:match("tx failed:%s+(%d+)")
        if f then failed({ ifname = ifname, mac = mac:upper() }, tonumber(f)) end
      end
    end
  end
end

return { scrape = scrape }
