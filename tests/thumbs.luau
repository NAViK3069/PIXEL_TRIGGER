-- thumbs:<n of 4>   the maps' little pictures, drawn from the maps (for tools/thumbs.js)
local part = tonumber((...))
local H = require("./harness").start()
H.G.hostPicture = function() return nil end
local keys = H.R["arena/maps.js"].MAP_KEYS
for i = 0, keys.length - 1 do if i % 4 == part - 1 then H.dump("map_" .. keys[i], H.M.mapThumb(nil, keys[i])) end end
H.summary()
