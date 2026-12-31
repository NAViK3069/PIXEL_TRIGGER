-- arena/maps.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/maps.js"]
local function hoist()

end
local function run()
	M.MAPS = JS.ordered({
			lab = JS.ordered({
			name = "THE LAB",
			w = 84,
			h = 34,
			theme = "lab",
			desc = "FOUR FLOORS ROUND AN ACID VAT",
			build = function(self, L)
			L:shell()
			L:fill(1, 30, 82, 32, 1)
			L:fill(30, 30, 53, 31, 0)
			L:row(31, 30, 53, 4)
			L:row(27, 32, 38, 2)
			L:row(27, 45, 51, 2)
			L:row(24, 39, 44, 2)
			L:row(21, 35, 37, 2)
			L:row(21, 46, 48, 2)
			L:row(18, 33, 50, 2)
			L:row(23, 1, 24)
			L:row(23, 59, 82)
			L:row(23, 26, 31, 2)
			L:row(23, 52, 57, 2)
			L:row(16, 1, 29)
			L:row(16, 54, 82)
			L:row(13, 30, 33, 2)
			L:row(13, 50, 53, 2)
			L:row(9, 1, 5)
			L:row(9, 8, 26)
			L:row(9, 36, 47)
			L:row(9, 57, 75)
			L:row(9, 78, 82)
			L:row(5, 28, 34, 2)
			L:row(5, 49, 55, 2)
			for _, x in JS.nextItem, JS.arr({[0] = 10, 22, 61, 73, length = 4}), -1 do
				L:ladder(x, 23, 29)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 6, 20, 63, 77, length = 4}), -1 do
				L:ladder(x, 16, 22)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 3, 12, 22, 61, 71, 80, length = 6}), -1 do
				L:ladder(x, 9, 15)
			end
			L:ladder(41, 9, 17)
			L:ladder(31, 5, 12)
			L:ladder(52, 5, 12)
			L:fill(15, 28, 16, 29, 1)
			L:fill(67, 28, 68, 29, 1)
			L:fill(14, 21, 15, 22, 1)
			L:fill(68, 21, 69, 22, 1)
			L:fill(25, 14, 26, 15, 1)
			L:fill(57, 14, 58, 15, 1)
			L:fill(16, 7, 17, 8, 1)
			L:fill(66, 7, 67, 8, 1)
			L:pad(28, 30)
			L:pad(55, 30)
			L:pad(28, 16)
			L:pad(55, 16)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 1, length = 2}), JS.arr({[0] = 24, 1, length = 2}), JS.arr({[0] = 42, 1, length = 2}), JS.arr({[0] = 60, 1, length = 2}), JS.arr({[0] = 75, 1, length = 2}), JS.arr({[0] = 10, 10, length = 2}), JS.arr({[0] = 25, 10, length = 2}), JS.arr({[0] = 41, 10, length = 2}), JS.arr({[0] = 60, 10, length = 2}), JS.arr({[0] = 74, 10, length = 2}), JS.arr({[0] = 8, 17, length = 2}), JS.arr({[0] = 24, 17, length = 2}), JS.arr({[0] = 59, 17, length = 2}), JS.arr({[0] = 75, 17, length = 2}), JS.arr({[0] = 12, 24, length = 2}), JS.arr({[0] = 26, 24, length = 2}), JS.arr({[0] = 57, 24, length = 2}), JS.arr({[0] = 71, 24, length = 2}), (JS.arr({[0] = 41, 19, length = 2})), length = 19}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y)
			end
			L.deco:push({kind = "monitors", x = 11, y = 5.2}, {kind = "monitors", x = 68, y = 5.2}, {kind = "reactor", x = 38, y = 3.5}, {kind = "server", x = 1.5, y = 10.4}, {kind = "server", x = 81, y = 10.4}, {kind = "server", x = 27, y = 10.4}, {kind = "tank", x = 8, y = 18.5}, {kind = "tank", x = 17, y = 18.5}, {kind = "tank", x = 66, y = 18.5}, {kind = "tank", x = 74, y = 18.5}, {kind = "window", x = 3, y = 25}, {kind = "window", x = 76, y = 25}, {kind = "door", x = 25, y = 26.2}, {kind = "door", x = 57, y = 26.2}, {kind = "sign", x = 18, y = 25, text = "LAB-07"}, {kind = "sign", x = 62, y = 25, text = "BIOHAZARD"}, {kind = "sign", x = 38, y = 14.5, text = "CORE ACCESS"}, {kind = "vent", x = 13, y = 11}, {kind = "vent", x = 67, y = 11}, {kind = "pipes", y = 1}, {kind = "pipes", y = 17})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "crate", 3, 30, length = 3}), JS.arr({[0] = "wcrate", 4, 30, length = 3}), JS.arr({[0] = "barrel", 24, 30, length = 3}), JS.arr({[0] = "barrel", 59, 30, length = 3}), JS.arr({[0] = "crate", 79, 30, length = 3}), JS.arr({[0] = "wcrate", 80, 30, length = 3}), JS.arr({[0] = "cabinet", 18, 30, length = 3}), JS.arr({[0] = "cabinet", 64, 30, length = 3}), JS.arr({[0] = "table", 8, 23, length = 3}), JS.arr({[0] = "chair", 11, 23, length = 3}), JS.arr({[0] = "barrel", 23, 23, length = 3}), JS.arr({[0] = "barrel", 60, 23, length = 3}), JS.arr({[0] = "table", 75, 23, length = 3}), JS.arr({[0] = "chair", 72, 23, length = 3}), JS.arr({[0] = "crate", 2, 16, length = 3}), JS.arr({[0] = "locker", 9, 16, length = 3}), JS.arr({[0] = "table", 14, 16, length = 3}), JS.arr({[0] = "barrel", 23, 16, length = 3}), JS.arr({[0] = "barrel", 60, 16, length = 3}), JS.arr({[0] = "table", 68, 16, length = 3}), JS.arr({[0] = "locker", 74, 16, length = 3}), JS.arr({[0] = "crate", 81, 16, length = 3}), JS.arr({[0] = "wcrate", 9, 9, length = 3}), JS.arr({[0] = "table", 19, 9, length = 3}), JS.arr({[0] = "crate", 37, 9, length = 3}), JS.arr({[0] = "crate", 46, 9, length = 3}), JS.arr({[0] = "table", 62, 9, length = 3}), (JS.arr({[0] = "wcrate", 74, 9, length = 3})), length = 28}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 9)
			L:spawn(7, 16)
			L:spawn(5, 23)
			L:spawn(7, 30)
			L:spawn(79, 9)
			L:spawn(76, 16)
			L:spawn(78, 23)
			L:spawn(76, 30)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			warehouse = JS.ordered({
			name = "WAREHOUSE",
			w = 88,
			h = 32,
			theme = "warehouse",
			desc = "CONTAINERS, MEZZANINES AND LONG CATWALKS",
			build = function(self, L)
			L:shell()
			L:fill(1, 29, 86, 30, 1)
			L:fill(26, 26, 31, 28, 1)
			L:fill(56, 26, 61, 28, 1)
			L:row(26, 35, 37, 2)
			L:row(26, 50, 52, 2)
			L:row(23, 38, 49, 2)
			L:row(22, 1, 18)
			L:row(22, 69, 86)
			L:row(19, 20, 23, 2)
			L:row(19, 64, 67, 2)
			L:row(20, 28, 31, 2)
			L:row(20, 56, 59, 2)
			L:row(16, 8, 26, 2)
			L:row(16, 30, 57, 2)
			L:row(16, 61, 79, 2)
			L:row(10, 1, 14, 2)
			L:row(10, 30, 57, 2)
			L:row(10, 73, 86, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 12, 22, 28, length = 3}), JS.arr({[0] = 75, 22, 28, length = 3}), JS.arr({[0] = 12, 16, 21, length = 3}), JS.arr({[0] = 75, 16, 21, length = 3}), JS.arr({[0] = 5, 10, 21, length = 3}), JS.arr({[0] = 82, 10, 21, length = 3}), JS.arr({[0] = 43, 16, 22, length = 3}), JS.arr({[0] = 35, 10, 15, length = 3}), (JS.arr({[0] = 52, 10, 15, length = 3})), length = 9}), -1 do
				local x, a, b = _v[0], _v[1], _v[2]
				L:ladder(x, a, b)
			end
			L:pad(22, 29)
			L:pad(65, 29)
			L:pad(28, 20)
			for _, x in JS.nextItem, JS.arr({[0] = 10, 24, 44, 63, 78, length = 5}), -1 do
				L:lamp(x, 1)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 6, 11, length = 2}), JS.arr({[0] = 81, 11, length = 2}), JS.arr({[0] = 18, 17, length = 2}), JS.arr({[0] = 44, 17, length = 2}), JS.arr({[0] = 70, 17, length = 2}), JS.arr({[0] = 5, 23, length = 2}), (JS.arr({[0] = 82, 23, length = 2})), length = 7}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y)
			end
			L.deco:push({kind = "shelves", x = 38, y = 24, w = 12, h = 5}, {kind = "shelves", x = 2, y = 17, w = 5, h = 5}, {kind = "shelves", x = 81, y = 17, w = 5, h = 5}, {kind = "rollup", x = 18, y = 26}, {kind = "rollup", x = 66, y = 26}, {kind = "forklift", x = 8, y = 27.25}, {kind = "forklift", x = 77, y = 27.25}, {kind = "sign", x = 40, y = 20, text = "LOADING BAY"}, {kind = "sign", x = 8, y = 19, text = "NO SMOKING"}, {kind = "sign", x = 70, y = 19, text = "BAY 2"}, {kind = "vent", x = 44, y = 5}, {kind = "vent", x = 20, y = 5}, {kind = "vent", x = 66, y = 5})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 2, 29, length = 3}), JS.arr({[0] = "wcrate", 3, 29, length = 3}), JS.arr({[0] = "wcrate", 2, 29, 14, length = 4}), JS.arr({[0] = "pallet", 33, 29, length = 3}), JS.arr({[0] = "barrel", 40, 29, length = 3}), JS.arr({[0] = "wcrate", 46, 29, length = 3}), JS.arr({[0] = "pallet", 53, 29, length = 3}), JS.arr({[0] = "wcrate", 84, 29, length = 3}), JS.arr({[0] = "wcrate", 85, 29, length = 3}), JS.arr({[0] = "wcrate", 85, 29, 14, length = 4}), JS.arr({[0] = "crate", 28, 26, length = 3}), JS.arr({[0] = "barrel", 59, 26, length = 3}), JS.arr({[0] = "wcrate", 2, 22, length = 3}), JS.arr({[0] = "crate", 15, 22, length = 3}), JS.arr({[0] = "barrel", 17, 22, length = 3}), JS.arr({[0] = "barrel", 70, 22, length = 3}), JS.arr({[0] = "crate", 72, 22, length = 3}), JS.arr({[0] = "wcrate", 85, 22, length = 3}), JS.arr({[0] = "wcrate", 15, 16, length = 3}), JS.arr({[0] = "wcrate", 40, 16, length = 3}), JS.arr({[0] = "barrel", 48, 16, length = 3}), JS.arr({[0] = "wcrate", 72, 16, length = 3}), JS.arr({[0] = "crate", 3, 10, length = 3}), JS.arr({[0] = "crate", 84, 10, length = 3}), (JS.arr({[0] = "wcrate", 44, 10, length = 3})), length = 25}), -1 do
				local k, x, y, lift = _v[0], _v[1], _v[2], _v[3]
				L:prop(k, x, y, 0, (if lift ~= nil then lift else 0))
			end
			L:spawn(6, 10)
			L:spawn(7, 22)
			L:spawn(15, 16)
			L:spawn(6, 29)
			L:spawn(81, 10)
			L:spawn(80, 22)
			L:spawn(72, 16)
			L:spawn(81, 29)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			office = JS.ordered({
			name = "OFFICE",
			w = 84,
			h = 34,
			theme = "office",
			desc = "FOUR STOREYS ROUND AN ATRIUM",
			build = function(self, L)
			L:shell()
			L:row(32, 1, 82)
			for _, y in JS.nextItem, JS.arr({[0] = 25, 17, 9, length = 3}), -1 do
				L:row(y, 1, 35)
				L:row(y, 48, 82)
			end
			L:row(29, 38, 45, 2)
			L:row(21, 38, 45, 2)
			L:row(13, 38, 45, 2)
			L:row(26, 36, 37, 2)
			L:row(26, 46, 47, 2)
			L:row(18, 36, 37, 2)
			L:row(18, 46, 47, 2)
			L:row(10, 36, 37, 2)
			L:row(10, 46, 47, 2)
			for _, x in JS.nextItem, JS.arr({[0] = 8, 30, 53, 75, length = 4}), -1 do
				L:ladder(x, 25, 31)
				L:ladder(x, 9, 16)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 18, 33, 50, 65, length = 4}), -1 do
				L:ladder(x, 17, 24)
			end
			-- low cubicle walls to jump over or hide behind
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 16, 30, length = 2}), JS.arr({[0] = 67, 30, length = 2}), JS.arr({[0] = 24, 23, length = 2}), JS.arr({[0] = 59, 23, length = 2}), JS.arr({[0] = 11, 23, length = 2}), JS.arr({[0] = 72, 23, length = 2}), JS.arr({[0] = 14, 15, length = 2}), JS.arr({[0] = 69, 15, length = 2}), JS.arr({[0] = 26, 15, length = 2}), JS.arr({[0] = 57, 15, length = 2}), JS.arr({[0] = 18, 7, length = 2}), (JS.arr({[0] = 64, 7, length = 2})), length = 12}), -1 do
				local x, y = _v[0], _v[1]
				L:fill(x, y, x, (y or 0/0) + 1, 1)
			end
			L:pad(41, 32)
			for _, x in JS.nextItem, JS.arr({[0] = 6, 22, 41, 60, 76, length = 5}), -1 do
				L:lamp(x, 1)
				L:lamp(x, 18)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 10, 26, 56, 72, length = 4}), -1 do
				L:lamp(x, 10)
				L:lamp(x, 26)
			end
			L.deco:push({kind = "citywindow", x = 4, y = 3, w = 6, h = 2}, {kind = "citywindow", x = 25, y = 3, w = 6, h = 2}, {kind = "citywindow", x = 53, y = 3, w = 6, h = 2}, {kind = "citywindow", x = 74, y = 3, w = 6, h = 2}, {kind = "citywindow", x = 20, y = 11, w = 5, h = 2}, {kind = "citywindow", x = 59, y = 11, w = 5, h = 2}, {kind = "citywindow", x = 3, y = 19, w = 6, h = 2}, {kind = "citywindow", x = 75, y = 19, w = 6, h = 2}, {kind = "citywindow", x = 21, y = 27, w = 6, h = 2}, {kind = "citywindow", x = 57, y = 27, w = 6, h = 2}, {kind = "whiteboard", x = 13, y = 4}, {kind = "whiteboard", x = 68, y = 12}, {kind = "whiteboard", x = 25, y = 20}, {kind = "clock", x = 41, y = 3}, {kind = "clock", x = 28, y = 11}, {kind = "elevator", x = 40, y = 29.95}, {kind = "plantpot", x = 2, y = 6.95}, {kind = "plantpot", x = 80, y = 14.95}, {kind = "plantpot", x = 2, y = 22.95}, {kind = "plantpot", x = 80, y = 29.95}, {kind = "sign", x = 37, y = 24, text = "ATRIUM"}, {kind = "sign", x = 70, y = 28, text = "EXIT"})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "desk", 11, 9, length = 3}), JS.arr({[0] = "chair", 14, 9, length = 3}), JS.arr({[0] = "monitor", 11, 9, length = 3}), JS.arr({[0] = "desk", 26, 9, length = 3}), JS.arr({[0] = "monitor", 26, 9, length = 3}), JS.arr({[0] = "desk", 56, 9, length = 3}), JS.arr({[0] = "monitor", 56, 9, length = 3}), JS.arr({[0] = "desk", 70, 9, length = 3}), JS.arr({[0] = "chair", 73, 9, length = 3}), JS.arr({[0] = "monitor", 70, 9, length = 3}), JS.arr({[0] = "cooler", 34, 9, length = 3}), JS.arr({[0] = "cooler", 49, 9, length = 3}), JS.arr({[0] = "desk", 4, 17, length = 3}), JS.arr({[0] = "monitor", 4, 17, length = 3}), JS.arr({[0] = "bookshelf", 22, 17, length = 3}), JS.arr({[0] = "cabinet", 28, 17, length = 3}), JS.arr({[0] = "cabinet", 55, 17, length = 3}), JS.arr({[0] = "bookshelf", 62, 17, length = 3}), JS.arr({[0] = "desk", 77, 17, length = 3}), JS.arr({[0] = "monitor", 77, 17, length = 3}), JS.arr({[0] = "desk", 4, 25, length = 3}), JS.arr({[0] = "chair", 7, 25, length = 3}), JS.arr({[0] = "monitor", 4, 25, length = 3}), JS.arr({[0] = "desk", 20, 25, length = 3}), JS.arr({[0] = "monitor", 20, 25, length = 3}), JS.arr({[0] = "cooler", 28, 25, length = 3}), JS.arr({[0] = "cooler", 55, 25, length = 3}), JS.arr({[0] = "desk", 62, 25, length = 3}), JS.arr({[0] = "monitor", 62, 25, length = 3}), JS.arr({[0] = "desk", 76, 25, length = 3}), JS.arr({[0] = "monitor", 76, 25, length = 3}), JS.arr({[0] = "cabinet", 3, 32, length = 3}), JS.arr({[0] = "desk", 11, 32, length = 3}), JS.arr({[0] = "monitor", 11, 32, length = 3}), JS.arr({[0] = "bookshelf", 24, 32, length = 3}), JS.arr({[0] = "barrel", 35, 32, length = 3}), JS.arr({[0] = "barrel", 48, 32, length = 3}), JS.arr({[0] = "bookshelf", 59, 32, length = 3}), JS.arr({[0] = "desk", 71, 32, length = 3}), JS.arr({[0] = "monitor", 71, 32, length = 3}), (JS.arr({[0] = "wcrate", 80, 32, length = 3})), length = 41}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 9)
			L:spawn(7, 17)
			L:spawn(13, 25)
			L:spawn(5, 32)
			L:spawn(79, 9)
			L:spawn(76, 17)
			L:spawn(70, 25)
			L:spawn(78, 32)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			rooftops = JS.ordered({
			name = "ROOFTOPS",
			w = 96,
			h = 30,
			theme = "roof",
			openBottom = true,
			desc = "OUTDOORS AT NIGHT - MIND THE GAPS",
			build = function(self, L)
			L:fill(0, 16, 18, 29, 1)
			L:fill(23, 13, 38, 29, 1)
			L:fill(43, 17, 54, 29, 1)
			L:fill(59, 14, 74, 29, 1)
			L:fill(79, 17, 95, 29, 1)
			L:row(16, 19, 22, 2)
			L:row(17, 39, 42, 2)
			L:row(17, 55, 58, 2)
			L:row(17, 75, 78, 2)
			L:ladder(39, 12, 16)
			L:ladder(58, 13, 16)
			L:fill(27, 10, 32, 12, 1)
			L:row(7, 25, 34, 2)
			L:ladder(24, 7, 12)
			L:row(8, 61, 72, 2)
			L:ladder(60, 8, 13)
			L:row(11, 6, 12, 2)
			L:ladder(5, 11, 15)
			L:row(12, 84, 90, 2)
			L:ladder(83, 12, 16)
			L:row(14, 46, 50, 2)
			L:fill(14, 14, 15, 15, 1)
			L:fill(68, 12, 69, 13, 1)
			L:pad(52, 17)
			L:pad(2, 16)
			L:pad(93, 17)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, 15, length = 2}), JS.arr({[0] = 16, 15, length = 2}), JS.arr({[0] = 36, 12, length = 2}), JS.arr({[0] = 45, 16, length = 2}), JS.arr({[0] = 53, 16, length = 2}), JS.arr({[0] = 62, 13, length = 2}), JS.arr({[0] = 73, 13, length = 2}), JS.arr({[0] = 81, 16, length = 2}), (JS.arr({[0] = 93, 16, length = 2})), length = 9}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "watertower", x = 27, y = 0.5}, {kind = "billboard", x = 62, y = 1.1}, {kind = "antenna", x = 90, y = 13, h = 4}, {kind = "antenna", x = 10, y = 7, h = 4}, {kind = "antenna", x = 48, y = 13, h = 4}, {kind = "sign", x = 44, y = 19, text = "HOTEL"}, {kind = "sign", x = 60, y = 16, text = "CITY BANK"})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "ac", 8, 16, length = 3}), JS.arr({[0] = "wcrate", 12, 16, length = 3}), JS.arr({[0] = "barrel", 17, 16, length = 3}), JS.arr({[0] = "ac", 34, 13, length = 3}), JS.arr({[0] = "wcrate", 25, 13, length = 3}), JS.arr({[0] = "barrel", 37, 13, length = 3}), JS.arr({[0] = "wcrate", 30, 10, length = 3}), JS.arr({[0] = "ac", 49, 17, length = 3}), JS.arr({[0] = "wcrate", 45, 17, length = 3}), JS.arr({[0] = "ac", 64, 14, length = 3}), JS.arr({[0] = "wcrate", 72, 14, length = 3}), JS.arr({[0] = "pallet", 62, 14, length = 3}), JS.arr({[0] = "barrel", 73, 14, length = 3}), JS.arr({[0] = "ac", 86, 17, length = 3}), JS.arr({[0] = "wcrate", 81, 17, length = 3}), JS.arr({[0] = "wcrate", 9, 11, length = 3}), (JS.arr({[0] = "wcrate", 88, 12, length = 3})), length = 17}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(6, 16)
			L:spawn(10, 11)
			L:spawn(27, 13)
			L:spawn(30, 7)
			L:spawn(89, 17)
			L:spawn(86, 12)
			L:spawn(70, 14)
			L:spawn(66, 8)
		end,
		}, {"name", "w", "h", "theme", "openBottom", "desc", "build"}),
			site = JS.ordered({
			name = "BUILDING SITE",
			w = 92,
			h = 32,
			theme = "site",
			desc = "OUTDOORS - GIRDERS AND SCAFFOLDING",
			build = function(self, L)
			L:fill(0, 30, 91, 31, 1)
			L:fill(0, 0, 0, 29, 1)
			L:fill(91, 0, 91, 29, 1)
			L:wall(16, 8, 75, 29)
			L:row(23, 16, 75)
			L:row(23, 44, 47, 2)
			L:row(16, 22, 69)
			L:row(16, 44, 47, 0)
			L:row(19, 44, 47, 2)
			L:row(9, 30, 61, 2)
			L:row(26, 3, 10, 2)
			L:row(26, 81, 88, 2)
			L:row(20, 4, 12, 2)
			L:row(20, 79, 87, 2)
			L:row(23, 12, 15, 2)
			L:row(23, 76, 79, 2)
			L:row(13, 8, 17, 2)
			L:row(13, 74, 83, 2)
			L:row(16, 18, 21, 2)
			L:row(16, 70, 73, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 20, 29, length = 3}), JS.arr({[0] = 83, 20, 29, length = 3}), JS.arr({[0] = 10, 13, 19, length = 3}), JS.arr({[0] = 81, 13, 19, length = 3}), JS.arr({[0] = 18, 23, 29, length = 3}), JS.arr({[0] = 73, 23, 29, length = 3}), JS.arr({[0] = 34, 23, 29, length = 3}), JS.arr({[0] = 57, 23, 29, length = 3}), JS.arr({[0] = 26, 16, 22, length = 3}), JS.arr({[0] = 65, 16, 22, length = 3}), JS.arr({[0] = 40, 16, 22, length = 3}), JS.arr({[0] = 51, 16, 22, length = 3}), JS.arr({[0] = 34, 9, 15, length = 3}), (JS.arr({[0] = 57, 9, 15, length = 3})), length = 14}), -1 do
				local x, a, b = _v[0], _v[1], _v[2]
				L:ladder(x, a, b)
			end
			L:fill(24, 28, 25, 29, 1)
			L:fill(66, 28, 67, 29, 1)
			L:fill(44, 28, 47, 29, 1)
			L:fill(30, 21, 31, 22, 1)
			L:fill(60, 21, 61, 22, 1)
			L:fill(32, 14, 33, 15, 1)
			L:fill(58, 14, 59, 15, 1)
			L:pad(13, 30)
			L:pad(78, 30)
			L:pad(42, 23)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, 29, length = 2}), JS.arr({[0] = 14, 29, length = 2}), JS.arr({[0] = 40, 29, length = 2}), JS.arr({[0] = 52, 29, length = 2}), JS.arr({[0] = 77, 29, length = 2}), JS.arr({[0] = 88, 29, length = 2}), JS.arr({[0] = 24, 22, length = 2}), JS.arr({[0] = 46, 22, length = 2}), (JS.arr({[0] = 68, 22, length = 2})), length = 9}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "crane", x = 86, y = 2, h = 28}, {kind = "cones", x = 20, y = 29}, {kind = "cones", x = 71, y = 29}, {kind = "cones", x = 42, y = 29}, {kind = "sign", x = 40, y = 26, text = "HARD HAT AREA"}, {kind = "sign", x = 28, y = 19, text = "DANGER"})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 3, 30, length = 3}), JS.arr({[0] = "pallet", 6, 30, length = 3}), JS.arr({[0] = "sandbags", 21, 30, length = 3}), JS.arr({[0] = "barrel", 28, 30, length = 3}), JS.arr({[0] = "pipes", 37, 30, length = 3}), JS.arr({[0] = "wcrate", 50, 30, length = 3}), JS.arr({[0] = "wcrate", 51, 30, length = 3}), JS.arr({[0] = "wcrate", 50, 30, 14, length = 4}), JS.arr({[0] = "barrel", 62, 30, length = 3}), JS.arr({[0] = "sandbags", 70, 30, length = 3}), JS.arr({[0] = "pallet", 85, 30, length = 3}), JS.arr({[0] = "wcrate", 88, 30, length = 3}), JS.arr({[0] = "wcrate", 20, 23, length = 3}), JS.arr({[0] = "barrel", 38, 23, length = 3}), JS.arr({[0] = "pallet", 52, 23, length = 3}), JS.arr({[0] = "toolbox", 56, 23, length = 3}), JS.arr({[0] = "wcrate", 71, 23, length = 3}), JS.arr({[0] = "wcrate", 28, 16, length = 3}), JS.arr({[0] = "sandbags", 38, 16, length = 3}), JS.arr({[0] = "barrel", 53, 16, length = 3}), JS.arr({[0] = "wcrate", 63, 16, length = 3}), JS.arr({[0] = "wcrate", 5, 20, length = 3}), JS.arr({[0] = "wcrate", 85, 20, length = 3}), JS.arr({[0] = "toolbox", 44, 9, length = 3}), JS.arr({[0] = "sandbags", 12, 13, length = 3}), (JS.arr({[0] = "sandbags", 79, 13, length = 3})), length = 26}), -1 do
				local k, x, y, lift = _v[0], _v[1], _v[2], _v[3]
				L:prop(k, x, y, 0, (if lift ~= nil then lift else 0))
			end
			L:spawn(5, 30)
			L:spawn(6, 20)
			L:spawn(20, 23)
			L:spawn(24, 16)
			L:spawn(86, 30)
			L:spawn(84, 20)
			L:spawn(71, 23)
			L:spawn(67, 16)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			reactor = JS.ordered({
			name = "REACTOR",
			w = 80,
			h = 36,
			theme = "lab",
			desc = "GALLERIES ROUND THE CORE, ACID BELOW",
			build = function(self, L)
			L:shell()
			L:fill(1, 33, 78, 34, 1)
			L:fill(25, 33, 54, 33, 0)
			L:row(34, 25, 54, 4)
			L:fill(36, 31, 43, 33, 1)
			L:row(31, 27, 31, 2)
			L:row(31, 48, 52, 2)
			L:row(26, 1, 22)
			L:row(26, 57, 78)
			L:row(28, 24, 26, 2)
			L:row(28, 53, 55, 2)
			L:row(24, 30, 49, 2)
			L:row(27, 32, 34, 2)
			L:row(27, 45, 47, 2)
			L:row(19, 8, 28)
			L:row(19, 51, 71)
			L:row(21, 30, 31, 2)
			L:row(21, 48, 49, 2)
			L:row(18, 34, 45)
			L:row(12, 1, 18)
			L:row(12, 61, 78)
			L:row(15, 20, 24, 2)
			L:row(15, 55, 59, 2)
			L:row(11, 26, 53, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 26, 32, length = 3}), JS.arr({[0] = 20, 26, 32, length = 3}), JS.arr({[0] = 59, 26, 32, length = 3}), JS.arr({[0] = 71, 26, 32, length = 3}), JS.arr({[0] = 12, 19, 25, length = 3}), JS.arr({[0] = 24, 19, 25, length = 3}), JS.arr({[0] = 55, 19, 25, length = 3}), JS.arr({[0] = 67, 19, 25, length = 3}), JS.arr({[0] = 5, 12, 25, length = 3}), JS.arr({[0] = 74, 12, 25, length = 3}), JS.arr({[0] = 14, 12, 18, length = 3}), JS.arr({[0] = 65, 12, 18, length = 3}), JS.arr({[0] = 39, 18, 23, length = 3}), (JS.arr({[0] = 39, 11, 17, length = 3})), length = 14}), -1 do
				local x, a, b = _v[0], _v[1], _v[2]
				L:ladder(x, a, b)
			end
			L:fill(15, 24, 16, 25, 1)
			L:fill(63, 24, 64, 25, 1)
			L:fill(19, 17, 20, 18, 1)
			L:fill(59, 17, 60, 18, 1)
			L:pad(3, 33)
			L:pad(76, 33)
			L:pad(25, 19)
			L:pad(54, 19)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 1, length = 2}), JS.arr({[0] = 24, 1, length = 2}), JS.arr({[0] = 40, 1, length = 2}), JS.arr({[0] = 56, 1, length = 2}), JS.arr({[0] = 72, 1, length = 2}), JS.arr({[0] = 6, 13, length = 2}), JS.arr({[0] = 15, 13, length = 2}), JS.arr({[0] = 64, 13, length = 2}), JS.arr({[0] = 73, 13, length = 2}), JS.arr({[0] = 12, 20, length = 2}), JS.arr({[0] = 24, 20, length = 2}), JS.arr({[0] = 55, 20, length = 2}), JS.arr({[0] = 67, 20, length = 2}), JS.arr({[0] = 8, 27, length = 2}), JS.arr({[0] = 20, 27, length = 2}), JS.arr({[0] = 59, 27, length = 2}), JS.arr({[0] = 71, 27, length = 2}), JS.arr({[0] = 31, 25, length = 2}), (JS.arr({[0] = 48, 25, length = 2})), length = 19}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y)
			end
			L.deco:push({kind = "reactor", x = 37, y = 3}, {kind = "reactor", x = 37, y = 25.2}, {kind = "tank", x = 10, y = 7.3}, {kind = "tank", x = 67, y = 7.3}, {kind = "tank", x = 3, y = 21.3}, {kind = "tank", x = 75, y = 21.3}, {kind = "server", x = 26, y = 13.4}, {kind = "server", x = 52, y = 13.4}, {kind = "monitors", x = 16, y = 15}, {kind = "monitors", x = 60, y = 15}, {kind = "sign", x = 34, y = 15, text = "CORE - KEEP OUT"}, {kind = "sign", x = 9, y = 22, text = "GALLERY A"}, {kind = "sign", x = 62, y = 22, text = "GALLERY B"}, {kind = "vent", x = 28, y = 6}, {kind = "vent", x = 50, y = 6}, {kind = "pipes", y = 20})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "crate", 12, 33, length = 3}), JS.arr({[0] = "wcrate", 17, 33, length = 3}), JS.arr({[0] = "barrel", 23, 33, length = 3}), JS.arr({[0] = "barrel", 56, 33, length = 3}), JS.arr({[0] = "wcrate", 62, 33, length = 3}), JS.arr({[0] = "crate", 67, 33, length = 3}), JS.arr({[0] = "crate", 2, 26, length = 3}), JS.arr({[0] = "table", 17, 26, length = 3}), JS.arr({[0] = "table", 61, 26, length = 3}), JS.arr({[0] = "crate", 77, 26, length = 3}), JS.arr({[0] = "barrel", 10, 19, length = 3}), JS.arr({[0] = "locker", 16, 19, length = 3}), JS.arr({[0] = "locker", 63, 19, length = 3}), JS.arr({[0] = "barrel", 69, 19, length = 3}), JS.arr({[0] = "wcrate", 37, 18, length = 3}), JS.arr({[0] = "wcrate", 42, 18, length = 3}), JS.arr({[0] = "crate", 2, 12, length = 3}), JS.arr({[0] = "table", 9, 12, length = 3}), JS.arr({[0] = "table", 69, 12, length = 3}), JS.arr({[0] = "crate", 77, 12, length = 3}), JS.arr({[0] = "barrel", 33, 11, length = 3}), (JS.arr({[0] = "barrel", 46, 11, length = 3})), length = 22}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 12)
			L:spawn(10, 19)
			L:spawn(5, 26)
			L:spawn(6, 33)
			L:spawn(75, 12)
			L:spawn(69, 19)
			L:spawn(74, 26)
			L:spawn(73, 33)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			yard = JS.ordered({
			name = "FREIGHT YARD",
			w = 100,
			h = 30,
			theme = "site",
			desc = "OUTDOORS - CONTAINERS UNDER A GANTRY",
			build = function(self, L)
			L:fill(0, 28, 99, 29, 1)
			L:fill(0, 0, 0, 27, 1)
			L:fill(99, 0, 99, 27, 1)
			-- containers, one and two high: three rows each, so one jump gets up a level
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 14, 25, length = 3}), JS.arr({[0] = 18, 26, 25, length = 3}), JS.arr({[0] = 18, 22, 22, length = 3}), JS.arr({[0] = 34, 40, 25, length = 3}), JS.arr({[0] = 46, 53, 25, length = 3}), JS.arr({[0] = 46, 49, 22, length = 3}), JS.arr({[0] = 59, 65, 25, length = 3}), JS.arr({[0] = 73, 81, 25, length = 3}), JS.arr({[0] = 77, 81, 22, length = 3}), (JS.arr({[0] = 85, 91, 25, length = 3})), length = 10}), -1 do
				local x0, x1, top = _v[0], _v[1], _v[2]
				L:fill(x0, top, x1, (top or 0/0) + 2, 1)
			end
			L:row(16, 2, 97, 2)
			L:row(19, 28, 32, 2)
			L:row(19, 67, 71, 2)
			L:row(19, 42, 44, 2)
			L:row(19, 55, 57, 2)
			L:row(22, 28, 31, 2)
			L:row(22, 68, 71, 2)
			L:row(10, 20, 34, 2)
			L:row(10, 65, 79, 2)
			L:row(10, 44, 55, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 16, 27, length = 3}), JS.arr({[0] = 95, 16, 27, length = 3}), JS.arr({[0] = 33, 16, 27, length = 3}), JS.arr({[0] = 66, 16, 27, length = 3}), JS.arr({[0] = 50, 16, 24, length = 3}), JS.arr({[0] = 22, 10, 15, length = 3}), JS.arr({[0] = 77, 10, 15, length = 3}), (JS.arr({[0] = 50, 10, 15, length = 3})), length = 8}), -1 do
				local x, a, b = _v[0], _v[1], _v[2]
				L:ladder(x, a, b)
			end
			L:pad(16, 28)
			L:pad(83, 28)
			L:pad(43, 28)
			L:pad(56, 28)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 2, 27, length = 2}), JS.arr({[0] = 15, 27, length = 2}), JS.arr({[0] = 31, 27, length = 2}), JS.arr({[0] = 42, 27, length = 2}), JS.arr({[0] = 56, 27, length = 2}), JS.arr({[0] = 70, 27, length = 2}), JS.arr({[0] = 84, 27, length = 2}), (JS.arr({[0] = 97, 27, length = 2})), length = 8}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "crane", x = 12, y = 2, h = 26}, {kind = "crane", x = 86, y = 2, h = 26}, {kind = "cones", x = 29, y = 27}, {kind = "cones", x = 69, y = 27}, {kind = "cones", x = 41, y = 27}, {kind = "sign", x = 46, y = 13, text = "FREIGHT YARD 3"}, {kind = "sign", x = 9, y = 26, text = "HEAVY LOAD"}, {kind = "sign", x = 74, y = 26, text = "BAY 7"})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 2, 28, length = 3}), JS.arr({[0] = "pallet", 6, 28, length = 3}), JS.arr({[0] = "barrel", 29, 28, length = 3}), JS.arr({[0] = "sandbags", 31, 28, length = 3}), JS.arr({[0] = "wcrate", 38, 28, length = 3}), JS.arr({[0] = "pipes", 61, 28, length = 3}), JS.arr({[0] = "barrel", 68, 28, length = 3}), JS.arr({[0] = "sandbags", 70, 28, length = 3}), JS.arr({[0] = "pallet", 93, 28, length = 3}), JS.arr({[0] = "wcrate", 97, 28, length = 3}), JS.arr({[0] = "wcrate", 10, 25, length = 3}), JS.arr({[0] = "barrel", 24, 25, length = 3}), JS.arr({[0] = "crate", 38, 25, length = 3}), JS.arr({[0] = "barrel", 52, 25, length = 3}), JS.arr({[0] = "crate", 62, 25, length = 3}), JS.arr({[0] = "wcrate", 75, 25, length = 3}), JS.arr({[0] = "wcrate", 89, 25, length = 3}), JS.arr({[0] = "wcrate", 20, 22, length = 3}), JS.arr({[0] = "wcrate", 47, 22, length = 3}), JS.arr({[0] = "barrel", 79, 22, length = 3}), JS.arr({[0] = "wcrate", 12, 16, length = 3}), JS.arr({[0] = "barrel", 40, 16, length = 3}), JS.arr({[0] = "wcrate", 60, 16, length = 3}), JS.arr({[0] = "barrel", 88, 16, length = 3}), JS.arr({[0] = "wcrate", 28, 10, length = 3}), (JS.arr({[0] = "wcrate", 72, 10, length = 3})), length = 26}), -1 do
				local k, x, y, lift = _v[0], _v[1], _v[2], _v[3]
				L:prop(k, x, y, 0, (if lift ~= nil then lift else 0))
			end
			L:spawn(6, 16)
			L:spawn(11, 25)
			L:spawn(20, 22)
			L:spawn(6, 28)
			L:spawn(93, 16)
			L:spawn(88, 25)
			L:spawn(79, 22)
			L:spawn(93, 28)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			metro = JS.ordered({
			name = "SUBWAY",
			w = 96,
			h = 30,
			theme = "metro",
			desc = "PLATFORMS, TRACKS AND A CONCOURSE",
			build = function(self, L)
			L:shell()
			L:fill(1, 27, 94, 28, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 30, length = 2}), JS.arr({[0] = 42, 53, length = 2}), (JS.arr({[0] = 65, 94, length = 2})), length = 3}), -1 do
				local x0, x1 = _v[0], _v[1]
				L:fill(x0, 24, x1, 26, 1)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 33, 40, length = 2}), (JS.arr({[0] = 55, 62, length = 2})), length = 2}), -1 do
				local x0, x1 = _v[0], _v[1]
				L:row(22, x0, x1)
				L:fill(x0, 23, x0, 24, 1)
				L:fill(x1, 23, x1, 24, 1)
			end
			L:row(18, 1, 26)
			L:row(18, 69, 94)
			L:row(18, 38, 57, 2)
			L:row(16, 28, 35, 2)
			L:row(16, 60, 67, 2)
			L:row(13, 24, 31, 2)
			L:row(13, 64, 71, 2)
			L:row(10, 1, 20)
			L:row(10, 75, 94)
			L:row(10, 40, 55, 2)
			for _, x in JS.nextItem, JS.arr({[0] = 31, 41, 54, 64, length = 4}), -1 do
				L:ladder(x, 24, 26)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 8, 22, 73, 87, length = 4}), -1 do
				L:ladder(x, 18, 23)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 4, 16, 79, 91, length = 4}), -1 do
				L:ladder(x, 10, 17)
			end
			L:ladder(47, 18, 23)
			L:ladder(47, 10, 17)
			L:fill(14, 22, 15, 23, 1)
			L:fill(80, 22, 81, 23, 1)
			L:fill(11, 16, 12, 17, 1)
			L:fill(83, 16, 84, 17, 1)
			L:fill(9, 8, 10, 9, 1)
			L:fill(85, 8, 86, 9, 1)
			L:pad(28, 24)
			L:pad(67, 24)
			L:pad(44, 24)
			for _, x in JS.nextItem, JS.arr({[0] = 6, 22, 47, 73, 89, length = 5}), -1 do
				L:lamp(x, 1)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 6, 19, 76, 89, length = 4}), -1 do
				L:lamp(x, 11)
				L:lamp(x, 19)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 47, 37, 58, length = 3}), -1 do
				L:lamp(x, 19)
			end
			L.deco:push({kind = "sign", x = 10, y = 20.5, text = "LINE 3"}, {kind = "sign", x = 76, y = 20.5, text = "LINE 3"}, {kind = "sign", x = 44, y = 20.5, text = "MIND THE GAP"}, {kind = "sign", x = 10, y = 13, text = "WAY OUT"}, {kind = "sign", x = 76, y = 13, text = "WAY OUT"}, {kind = "clock", x = 47, y = 5}, {kind = "door", x = 24, y = 20.2}, {kind = "door", x = 69, y = 20.2}, {kind = "vent", x = 30, y = 4}, {kind = "vent", x = 62, y = 4}, {kind = "pipes", y = 1})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "table", 5, 24, length = 3}), JS.arr({[0] = "chair", 18, 24, length = 3}), JS.arr({[0] = "cooler", 25, 24, length = 3}), JS.arr({[0] = "barrel", 48, 24, length = 3}), JS.arr({[0] = "cooler", 70, 24, length = 3}), JS.arr({[0] = "chair", 77, 24, length = 3}), JS.arr({[0] = "table", 90, 24, length = 3}), JS.arr({[0] = "wcrate", 2, 18, length = 3}), JS.arr({[0] = "cabinet", 19, 18, length = 3}), JS.arr({[0] = "cabinet", 76, 18, length = 3}), JS.arr({[0] = "wcrate", 93, 18, length = 3}), JS.arr({[0] = "barrel", 43, 18, length = 3}), JS.arr({[0] = "barrel", 52, 18, length = 3}), JS.arr({[0] = "crate", 2, 10, length = 3}), JS.arr({[0] = "barrel", 18, 10, length = 3}), JS.arr({[0] = "crate", 44, 10, length = 3}), JS.arr({[0] = "crate", 51, 10, length = 3}), JS.arr({[0] = "barrel", 77, 10, length = 3}), JS.arr({[0] = "crate", 93, 10, length = 3}), JS.arr({[0] = "pallet", 36, 27, length = 3}), (JS.arr({[0] = "pallet", 59, 27, length = 3})), length = 21}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(6, 10)
			L:spawn(6, 18)
			L:spawn(8, 24)
			L:spawn(21, 24)
			L:spawn(89, 10)
			L:spawn(89, 18)
			L:spawn(87, 24)
			L:spawn(74, 24)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			towers = JS.ordered({
			name = "TWIN TOWERS",
			w = 88,
			h = 40,
			theme = "roof",
			openBottom = true,
			desc = "OUTDOORS - BRIDGES BETWEEN TWO TOWERS",
			build = function(self, L)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 6, 26, length = 2}), (JS.arr({[0] = 61, 81, length = 2})), length = 2}), -1 do
				local x0, x1 = _v[0], _v[1]
				L:wall(x0, 6, x1, 33)
				L:fill(x0, 34, x1, 39, 1)
				for _, f in JS.nextItem, JS.arr({[0] = 6, 13, 20, 27, length = 4}), -1 do
					L:row(f, x0, x1)
					L:fill(x0, (f or 0/0) + 1, x0, (f or 0/0) + 3, 1)
					L:fill(x1, (f or 0/0) + 1, x1, (f or 0/0) + 3, 1)
				end
			end
			L:row(27, 15, 17, 2)
			L:row(27, 70, 72, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 10, 27, length = 2}), JS.arr({[0] = 22, 20, length = 2}), JS.arr({[0] = 10, 13, length = 2}), (JS.arr({[0] = 22, 6, length = 2})), length = 4}), -1 do
				local x, a = _v[0], _v[1]
				L:ladder(x, a, (a or 0/0) + 6)
				L:ladder(87 - (x or 0/0), a, (a or 0/0) + 6)
			end
			L:row(27, 27, 60, 2)
			L:row(13, 27, 60, 2)
			L:row(20, 27, 33, 2)
			L:row(20, 54, 60, 2)
			L:fill(38, 20, 49, 21, 1)
			L:fill(42, 11, 45, 12, 1)
			L:fill(38, 33, 49, 35, 1)
			L:ladder(40, 27, 32)
			L:ladder(47, 27, 32)
			L:row(20, 1, 5, 2)
			L:row(27, 1, 5, 2)
			L:row(20, 82, 86, 2)
			L:row(27, 82, 86, 2)
			L:ladder(3, 20, 26)
			L:ladder(84, 20, 26)
			L:row(8, 28, 31, 2)
			L:row(8, 56, 59, 2)
			L:row(6, 34, 53, 2)
			L:row(3, 12, 20, 2)
			L:row(3, 67, 75, 2)
			L:pad(16, 34)
			L:pad(71, 34)
			L:pad(43, 33)
			for _, x in JS.nextItem, JS.arr({[0] = 12, 20, 67, 75, length = 4}), -1 do
				for _, y in JS.nextItem, JS.arr({[0] = 7, 14, 21, 28, length = 4}), -1 do
					L:lamp(x, y)
				end
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 29, 26, length = 2}), JS.arr({[0] = 58, 26, length = 2}), JS.arr({[0] = 29, 12, length = 2}), JS.arr({[0] = 58, 12, length = 2}), JS.arr({[0] = 41, 19, length = 2}), (JS.arr({[0] = 46, 19, length = 2})), length = 6}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "antenna", x = 8, y = 2, h = 4}, {kind = "antenna", x = 79, y = 2, h = 4}, {kind = "sign", x = 12, y = 30.5, text = "TOWER A"}, {kind = "sign", x = 67, y = 30.5, text = "TOWER B"}, {kind = "citywindow", x = 14, y = 9, w = 5, h = 2}, {kind = "citywindow", x = 68, y = 9, w = 5, h = 2}, {kind = "citywindow", x = 13, y = 16, w = 5, h = 2}, {kind = "citywindow", x = 69, y = 16, w = 5, h = 2})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "ac", 9, 6, length = 3}), JS.arr({[0] = "wcrate", 18, 6, length = 3}), JS.arr({[0] = "ac", 77, 6, length = 3}), JS.arr({[0] = "wcrate", 69, 6, length = 3}), JS.arr({[0] = "desk", 15, 13, length = 3}), JS.arr({[0] = "monitor", 15, 13, length = 3}), JS.arr({[0] = "cabinet", 24, 13, length = 3}), JS.arr({[0] = "desk", 71, 13, length = 3}), JS.arr({[0] = "monitor", 71, 13, length = 3}), JS.arr({[0] = "cabinet", 63, 13, length = 3}), JS.arr({[0] = "bookshelf", 8, 20, length = 3}), JS.arr({[0] = "table", 15, 20, length = 3}), JS.arr({[0] = "bookshelf", 79, 20, length = 3}), JS.arr({[0] = "table", 71, 20, length = 3}), JS.arr({[0] = "cooler", 24, 27, length = 3}), JS.arr({[0] = "wcrate", 8, 27, length = 3}), JS.arr({[0] = "cooler", 63, 27, length = 3}), JS.arr({[0] = "wcrate", 79, 27, length = 3}), JS.arr({[0] = "barrel", 8, 34, length = 3}), JS.arr({[0] = "wcrate", 24, 34, length = 3}), JS.arr({[0] = "barrel", 79, 34, length = 3}), JS.arr({[0] = "wcrate", 63, 34, length = 3}), JS.arr({[0] = "wcrate", 41, 20, length = 3}), JS.arr({[0] = "barrel", 47, 20, length = 3}), JS.arr({[0] = "sandbags", 36, 13, length = 3}), JS.arr({[0] = "sandbags", 51, 13, length = 3}), JS.arr({[0] = "barrel", 2, 20, length = 3}), (JS.arr({[0] = "barrel", 85, 20, length = 3})), length = 28}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(9, 13)
			L:spawn(20, 20)
			L:spawn(9, 27)
			L:spawn(20, 34)
			L:spawn(78, 13)
			L:spawn(67, 20)
			L:spawn(78, 27)
			L:spawn(67, 34)
		end,
		}, {"name", "w", "h", "theme", "openBottom", "desc", "build"}),
			mine = JS.ordered({
			name = "THE MINE",
			w = 92,
			h = 36,
			theme = "mine",
			desc = "GALLERIES, A CAVERN, A CRAWLWAY UNDER ACID",
			build = function(self, L)
			L:fill(0, 0, 91, 35, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 27, 4, 64, 31, length = 4}), JS.arr({[0] = 3, 5, 26, 11, length = 4}), JS.arr({[0] = 3, 15, 27, 21, length = 4}), JS.arr({[0] = 3, 25, 28, 31, length = 4}), JS.arr({[0] = 65, 5, 88, 11, length = 4}), JS.arr({[0] = 64, 15, 88, 21, length = 4}), (JS.arr({[0] = 63, 25, 88, 31, length = 4})), length = 7}), -1 do
				local x0, y0, x1, y1 = _v[0], _v[1], _v[2], _v[3]
				L:fill(x0, y0, x1, y1, 0)
			end
			L:row(31, 38, 53, 4)
			L:fill(44, 4, 47, 7, 1)
			L:row(28, 40, 51, 2)
			L:row(27, 30, 36, 2)
			L:row(27, 55, 61, 2)
			L:row(23, 38, 53, 2)
			L:row(19, 30, 36, 2)
			L:row(19, 55, 61, 2)
			L:row(15, 38, 53, 2)
			L:row(15, 29, 33, 2)
			L:row(15, 58, 62, 2)
			L:row(10, 40, 51, 2)
			for _, x in JS.nextItem, JS.arr({[0] = 6, 20, 71, 85, length = 4}), -1 do
				L:ladder(x, 12, 21)
				L:ladder(x, 22, 31)
			end
			L:ladder(45, 15, 22)
			L:ladder(45, 10, 14)
			L:row(33, 25, 66, 5)
			L:row(34, 25, 66, 0)
			L:ladder(24, 32, 34)
			L:ladder(67, 32, 34)
			L:fill(13, 30, 14, 31, 1)
			L:fill(77, 30, 78, 31, 1)
			L:fill(12, 20, 13, 21, 1)
			L:fill(78, 20, 79, 21, 1)
			L:fill(11, 10, 12, 11, 1)
			L:fill(79, 10, 80, 11, 1)
			L:pad(34, 32)
			L:pad(57, 32)
			for _, x in JS.nextItem, JS.arr({[0] = 9, 22, 69, 82, length = 4}), -1 do
				L:lamp(x, 5)
				L:lamp(x, 15)
				L:lamp(x, 25)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 34, 57, length = 2}), -1 do
				L:lamp(x, 4)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 32, 26, length = 2}), JS.arr({[0] = 59, 26, length = 2}), JS.arr({[0] = 32, 18, length = 2}), JS.arr({[0] = 59, 18, length = 2}), JS.arr({[0] = 41, 22, length = 2}), JS.arr({[0] = 50, 22, length = 2}), JS.arr({[0] = 41, 14, length = 2}), (JS.arr({[0] = 50, 14, length = 2})), length = 8}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "sign", x = 8, y = 7, text = "SHAFT 1"}, {kind = "sign", x = 74, y = 7, text = "SHAFT 2"}, {kind = "sign", x = 9, y = 17, text = "DANGER"}, {kind = "sign", x = 74, y = 27, text = "NO LAMPS NO WORK"}, {kind = "sign", x = 26, y = 28, text = "CRAWLWAY"}, {kind = "sign", x = 42, y = 25, text = "KEEP OFF"}, {kind = "pipes", y = 5})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 3, 12, length = 3}), JS.arr({[0] = "barrel", 17, 12, length = 3}), JS.arr({[0] = "toolbox", 23, 12, length = 3}), JS.arr({[0] = "barrel", 74, 12, length = 3}), JS.arr({[0] = "toolbox", 68, 12, length = 3}), JS.arr({[0] = "wcrate", 88, 12, length = 3}), JS.arr({[0] = "wcrate", 3, 22, length = 3}), JS.arr({[0] = "pallet", 16, 22, length = 3}), JS.arr({[0] = "sandbags", 24, 22, length = 3}), JS.arr({[0] = "sandbags", 67, 22, length = 3}), JS.arr({[0] = "pallet", 75, 22, length = 3}), JS.arr({[0] = "wcrate", 88, 22, length = 3}), JS.arr({[0] = "wcrate", 3, 32, length = 3}), JS.arr({[0] = "pipes", 10, 32, length = 3}), JS.arr({[0] = "barrel", 18, 32, length = 3}), JS.arr({[0] = "barrel", 73, 32, length = 3}), JS.arr({[0] = "pipes", 81, 32, length = 3}), JS.arr({[0] = "wcrate", 88, 32, length = 3}), JS.arr({[0] = "barrel", 29, 32, length = 3}), JS.arr({[0] = "barrel", 62, 32, length = 3}), JS.arr({[0] = "wcrate", 42, 15, length = 3}), JS.arr({[0] = "wcrate", 49, 15, length = 3}), JS.arr({[0] = "crate", 40, 23, length = 3}), (JS.arr({[0] = "crate", 51, 23, length = 3})), length = 24}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 12)
			L:spawn(9, 22)
			L:spawn(8, 32)
			L:spawn(18, 12)
			L:spawn(87, 12)
			L:spawn(82, 22)
			L:spawn(83, 32)
			L:spawn(73, 12)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			colosseum = JS.ordered({
			name = "COLOSSEUM",
			w = 88,
			h = 30,
			theme = "sand",
			desc = "OUTDOORS - STANDS, SAND, A PASSAGE BENEATH",
			build = function(self, L)
			L:fill(0, 28, 87, 29, 1)
			L:fill(0, 0, 0, 27, 1)
			L:fill(87, 0, 87, 27, 1)
			L:wall(1, 6, 7, 27)
			L:wall(80, 6, 86, 27)
			L:wall(1, 24, 36, 27)
			L:wall(51, 24, 86, 27)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 7, 10, length = 3}), JS.arr({[0] = 8, 13, 13, length = 3}), JS.arr({[0] = 14, 19, 16, length = 3}), JS.arr({[0] = 20, 25, 19, length = 3}), JS.arr({[0] = 26, 31, 22, length = 3}), (JS.arr({[0] = 32, 36, 25, length = 3})), length = 6}), -1 do
				local x0, x1, top = _v[0], _v[1], _v[2]
				L:fill(x0, top, x1, 27, 1)
				L:fill(87 - (x1 or 0/0), top, 87 - (x0 or 0/0), 27, 1)
			end
			L:fill(1, 24, 31, 27, 0)
			L:fill(56, 24, 86, 27, 0)
			L:fill(32, 26, 36, 27, 0)
			L:fill(51, 26, 55, 27, 0)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 11, 13, length = 2}), (JS.arr({[0] = 23, 19, length = 2})), length = 2}), -1 do
				local x, a = _v[0], _v[1]
				L:ladder(x, a, 27)
				L:ladder(87 - (x or 0/0), a, 27)
			end
			L:fill(41, 24, 46, 27, 1)
			L:row(20, 34, 53, 2)
			L:row(14, 38, 49, 2)
			L:ladder(43, 14, 19)
			L:ladder(43, 20, 23)
			L:row(7, 2, 6, 2)
			L:row(7, 81, 85, 2)
			L:pad(38, 28)
			L:pad(49, 28)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 2, 9, length = 2}), JS.arr({[0] = 85, 9, length = 2}), JS.arr({[0] = 15, 15, length = 2}), JS.arr({[0] = 72, 15, length = 2}), JS.arr({[0] = 27, 21, length = 2}), JS.arr({[0] = 60, 21, length = 2}), JS.arr({[0] = 36, 19, length = 2}), (JS.arr({[0] = 51, 19, length = 2})), length = 8}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 6, 19, 68, 81, length = 4}), -1 do
				L:lamp(x, 24)
			end
			L.deco:push({kind = "sign", x = 3, y = 25, text = "GATE A"}, {kind = "sign", x = 76, y = 25, text = "GATE B"}, {kind = "cones", x = 39, y = 27}, {kind = "cones", x = 47, y = 27})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "sandbags", 5, 10, length = 3}), JS.arr({[0] = "sandbags", 82, 10, length = 3}), JS.arr({[0] = "wcrate", 12, 13, length = 3}), JS.arr({[0] = "wcrate", 75, 13, length = 3}), JS.arr({[0] = "barrel", 15, 16, length = 3}), JS.arr({[0] = "barrel", 72, 16, length = 3}), JS.arr({[0] = "sandbags", 22, 19, length = 3}), JS.arr({[0] = "sandbags", 65, 19, length = 3}), JS.arr({[0] = "barrel", 28, 22, length = 3}), JS.arr({[0] = "barrel", 59, 22, length = 3}), JS.arr({[0] = "wcrate", 3, 28, length = 3}), JS.arr({[0] = "wcrate", 84, 28, length = 3}), JS.arr({[0] = "pipes", 16, 28, length = 3}), JS.arr({[0] = "pipes", 71, 28, length = 3}), JS.arr({[0] = "barrel", 27, 28, length = 3}), JS.arr({[0] = "barrel", 60, 28, length = 3}), JS.arr({[0] = "wcrate", 40, 28, length = 3}), JS.arr({[0] = "wcrate", 47, 28, length = 3}), JS.arr({[0] = "crate", 37, 20, length = 3}), JS.arr({[0] = "crate", 50, 20, length = 3}), JS.arr({[0] = "wcrate", 42, 24, length = 3}), (JS.arr({[0] = "toolbox", 45, 14, length = 3})), length = 22}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 10)
			L:spawn(10, 13)
			L:spawn(17, 16)
			L:spawn(22, 19)
			L:spawn(83, 10)
			L:spawn(77, 13)
			L:spawn(70, 16)
			L:spawn(65, 19)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			harbor = JS.ordered({
			name = "CARGO SHIP",
			w = 104,
			h = 30,
			theme = "harbor",
			openBottom = true,
			desc = "OUTDOORS AT NIGHT - DECK, HOLD AND WATER",
			build = function(self, L)
			L:fill(0, 24, 14, 29, 1)
			L:fill(89, 24, 103, 29, 1)
			L:fill(24, 22, 79, 29, 1)
			L:row(23, 15, 23, 2)
			L:row(23, 80, 88, 2)
			L:fill(38, 22, 65, 26, 0)
			L:row(22, 46, 57, 2)
			L:ladder(40, 22, 26)
			L:ladder(63, 22, 26)
			L:fill(42, 25, 45, 26, 1)
			L:fill(58, 25, 61, 26, 1)
			L:fill(30, 20, 35, 21, 1)
			L:fill(30, 17, 33, 19, 1)
			L:wall(68, 12, 77, 21)
			L:row(17, 68, 77)
			L:row(12, 68, 77)
			for _, x in JS.nextItem, JS.arr({[0] = 68, 77, length = 2}), -1 do
				L:fill(x, 13, x, 14, 1)
				L:fill(x, 18, x, 19, 1)
			end
			L:ladder(72, 17, 21)
			L:ladder(72, 12, 16)
			L:row(8, 70, 75, 2)
			L:row(13, 40, 60, 2)
			L:ladder(50, 13, 21)
			L:row(17, 36, 39, 2)
			L:row(17, 61, 64, 2)
			L:row(16, 3, 12, 2)
			L:row(16, 91, 100, 2)
			L:ladder(2, 16, 23)
			L:ladder(101, 16, 23)
			L:pad(12, 24)
			L:pad(91, 24)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 5, 23, length = 2}), JS.arr({[0] = 14, 23, length = 2}), JS.arr({[0] = 25, 21, length = 2}), JS.arr({[0] = 37, 21, length = 2}), JS.arr({[0] = 66, 21, length = 2}), JS.arr({[0] = 79, 21, length = 2}), JS.arr({[0] = 89, 23, length = 2}), JS.arr({[0] = 98, 23, length = 2}), JS.arr({[0] = 45, 12, length = 2}), (JS.arr({[0] = 55, 12, length = 2})), length = 10}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L:lamp(72, 13)
			L:lamp(72, 18)
			for _, x in JS.nextItem, JS.arr({[0] = 46, 57, length = 2}), -1 do
				L:lamp(x, 23)
			end
			L.deco:push({kind = "crane", x = 6, y = 2, h = 22}, {kind = "crane", x = 94, y = 2, h = 22}, {kind = "antenna", x = 74, y = 3, h = 5}, {kind = "sign", x = 42, y = 28, text = "ZX-7 CARGO"}, {kind = "sign", x = 4, y = 26, text = "QUAY 4"}, {kind = "sign", x = 93, y = 26, text = "QUAY 5"}, {kind = "monitors", x = 70, y = 14})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 1, 24, length = 3}), JS.arr({[0] = "barrel", 9, 24, length = 3}), JS.arr({[0] = "pallet", 5, 24, length = 3}), JS.arr({[0] = "pallet", 96, 24, length = 3}), JS.arr({[0] = "barrel", 94, 24, length = 3}), JS.arr({[0] = "wcrate", 102, 24, length = 3}), JS.arr({[0] = "barrel", 25, 22, length = 3}), JS.arr({[0] = "sandbags", 37, 22, length = 3}), JS.arr({[0] = "sandbags", 66, 22, length = 3}), JS.arr({[0] = "barrel", 79, 22, length = 3}), JS.arr({[0] = "barrel", 35, 20, length = 3}), JS.arr({[0] = "wcrate", 50, 27, length = 3}), JS.arr({[0] = "barrel", 41, 27, length = 3}), JS.arr({[0] = "pipes", 54, 27, length = 3}), JS.arr({[0] = "barrel", 62, 27, length = 3}), JS.arr({[0] = "cabinet", 74, 17, length = 3}), JS.arr({[0] = "table", 70, 12, length = 3}), JS.arr({[0] = "chair", 75, 12, length = 3}), JS.arr({[0] = "wcrate", 47, 13, length = 3}), JS.arr({[0] = "wcrate", 56, 13, length = 3}), JS.arr({[0] = "wcrate", 10, 16, length = 3}), (JS.arr({[0] = "wcrate", 93, 16, length = 3})), length = 22}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 24)
			L:spawn(7, 16)
			L:spawn(31, 17)
			L:spawn(26, 22)
			L:spawn(99, 24)
			L:spawn(96, 16)
			L:spawn(74, 12)
			L:spawn(70, 17)
		end,
		}, {"name", "w", "h", "theme", "openBottom", "desc", "build"}),
			pit = JS.ordered({
			name = "THE PIT",
			w = 64,
			h = 26,
			theme = "mine",
			desc = "SMALL AND SYMMETRICAL - MADE FOR 1 V 1",
			build = function(self, L)
			L:shell()
			L:fill(1, 23, 62, 24, 1)
			L:fill(1, 18, 9, 22, 1)
			L:fill(54, 18, 62, 22, 1)
			L:ladder(10, 18, 22)
			L:ladder(53, 18, 22)
			L:row(12, 1, 7, 2)
			L:row(12, 56, 62, 2)
			L:ladder(5, 12, 17)
			L:ladder(58, 12, 17)
			L:row(20, 14, 20, 2)
			L:row(20, 43, 49, 2)
			L:row(17, 24, 39, 2)
			L:row(13, 28, 35, 2)
			L:fill(30, 21, 33, 22, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 13, length = 2}), JS.arr({[0] = 59, 13, length = 2}), JS.arr({[0] = 31, 14, length = 2}), JS.arr({[0] = 17, 21, length = 2}), JS.arr({[0] = 46, 21, length = 2}), JS.arr({[0] = 12, 1, length = 2}), (JS.arr({[0] = 51, 1, length = 2})), length = 7}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y)
			end
			L.deco:push({kind = "sign", x = 27, y = 9, text = "THE PIT"}, {kind = "pipes", y = 3})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 2, 18, length = 3}), JS.arr({[0] = "barrel", 7, 18, length = 3}), JS.arr({[0] = "wcrate", 61, 18, length = 3}), JS.arr({[0] = "barrel", 56, 18, length = 3}), JS.arr({[0] = "crate", 22, 23, length = 3}), (JS.arr({[0] = "crate", 41, 23, length = 3})), length = 6}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 18)
			L:spawn(3, 12)
			L:spawn(15, 23)
			L:spawn(17, 20)
			L:spawn(59, 18)
			L:spawn(60, 12)
			L:spawn(48, 23)
			L:spawn(46, 20)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			canyon = JS.ordered({
			name = "CANYON",
			w = 150,
			h = 38,
			theme = "sand",
			desc = "OUTDOORS - LONG, THREE WAYS ACROSS - FOR THE FLAG",
			build = function(self, L)
			L:fill(0, 31, 149, 37, 1)
			L:fill(0, 0, 0, 30, 1)
			L:fill(149, 0, 149, 30, 1)
			L:fill(23, 33, 126, 35, 0)
			L:ladder(23, 31, 35)
			L:ladder(126, 31, 35)
			L:fill(60, 35, 61, 35, 1)
			L:fill(88, 35, 89, 35, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 16, length = 2}), (JS.arr({[0] = 133, 148, length = 2})), length = 2}), -1 do
				local a, b = _v[0], _v[1]
				L:fill(a, 22, b, 30, 1)
			end
			L:fill(17, 25, 18, 30, 1)
			L:fill(19, 28, 21, 30, 1)
			L:fill(131, 25, 132, 30, 1)
			L:fill(128, 28, 130, 30, 1)
			L:fill(40, 28, 45, 30, 1)
			L:fill(104, 28, 109, 30, 1)
			L:fill(66, 24, 83, 30, 1)
			L:ladder(65, 24, 30)
			L:ladder(84, 24, 30)
			L:row(27, 59, 63, 2)
			L:row(27, 86, 90, 2)
			L:row(15, 10, 52, 2)
			L:row(15, 97, 139, 2)
			L:row(17, 56, 93, 2)
			L:ladder(12, 15, 21)
			L:ladder(137, 15, 21)
			L:ladder(74, 17, 23)
			L:ladder(50, 15, 30)
			L:ladder(99, 15, 30)
			L:fill(33, 13, 34, 14, 1)
			L:fill(115, 13, 116, 14, 1)
			L:pad(57, 31)
			L:pad(92, 31)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, 21, length = 2}), JS.arr({[0] = 14, 21, length = 2}), JS.arr({[0] = 135, 21, length = 2}), JS.arr({[0] = 146, 21, length = 2}), JS.arr({[0] = 30, 30, length = 2}), JS.arr({[0] = 55, 30, length = 2}), JS.arr({[0] = 94, 30, length = 2}), JS.arr({[0] = 119, 30, length = 2}), JS.arr({[0] = 74, 23, length = 2}), JS.arr({[0] = 30, 14, length = 2}), JS.arr({[0] = 119, 14, length = 2}), (JS.arr({[0] = 74, 16, length = 2})), length = 12}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "sign", x = 3, y = 18, text = "BLUE CAMP"}, {kind = "sign", x = 138, y = 18, text = "RED CAMP"}, {kind = "sign", x = 26, y = 29, text = "OLD MINE"}, {kind = "cones", x = 46, y = 30}, {kind = "cones", x = 101, y = 30})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "sandbags", 10, 22, length = 3}), JS.arr({[0] = "wcrate", 15, 22, length = 3}), JS.arr({[0] = "sandbags", 139, 22, length = 3}), JS.arr({[0] = "wcrate", 134, 22, length = 3}), JS.arr({[0] = "barrel", 30, 31, length = 3}), JS.arr({[0] = "barrel", 119, 31, length = 3}), JS.arr({[0] = "wcrate", 52, 31, length = 3}), JS.arr({[0] = "wcrate", 97, 31, length = 3}), JS.arr({[0] = "sandbags", 70, 24, length = 3}), JS.arr({[0] = "sandbags", 79, 24, length = 3}), JS.arr({[0] = "barrel", 74, 17, length = 3}), JS.arr({[0] = "wcrate", 40, 15, length = 3}), JS.arr({[0] = "wcrate", 109, 15, length = 3}), JS.arr({[0] = "barrel", 75, 36, length = 3}), JS.arr({[0] = "crate", 45, 36, length = 3}), (JS.arr({[0] = "crate", 104, 36, length = 3})), length = 16}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:flag(0, 6, 22)
			L:flag(1, 143, 22)
			L:spawn(3, 22)
			L:spawn(10, 22)
			L:spawn(14, 22)
			L:spawn(26, 31)
			L:spawn(146, 22)
			L:spawn(139, 22)
			L:spawn(135, 22)
			L:spawn(123, 31)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			forts = JS.ordered({
			name = "TWIN FORTS",
			w = 136,
			h = 36,
			theme = "site",
			desc = "OUTDOORS - TWO FORTS, A FIELD, A BRIDGE OVER IT",
			build = function(self, L)
			L:fill(0, 33, 135, 35, 1)
			L:fill(0, 0, 0, 32, 1)
			L:fill(135, 0, 135, 32, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 30, 30, length = 3}), (JS.arr({[0] = 105, 134, 105, length = 3})), length = 2}), -1 do
				local a, b, inner = _v[0], _v[1], _v[2]
				L:wall(a, 12, b, 32)
				L:row(26, a, b)
				L:row(19, a, b)
				L:row(12, a, b)
				L:fill(inner, 20, inner, 23, 1)
				L:fill(inner, 13, inner, 16, 1)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 8, 22, length = 2}), -1 do
				L:ladder(x, 26, 32)
				L:ladder(135 - (x or 0/0), 26, 32)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 5, 25, length = 2}), -1 do
				L:ladder(x, 19, 25)
				L:ladder(135 - (x or 0/0), 19, 25)
			end
			L:ladder(14, 12, 18)
			L:ladder(121, 12, 18)
			L:row(19, 31, 58, 2)
			L:row(19, 77, 104, 2)
			L:row(21, 61, 74, 2)
			L:ladder(42, 19, 32)
			L:ladder(93, 19, 32)
			L:row(12, 31, 104, 2)
			L:ladder(54, 12, 18)
			L:ladder(81, 12, 18)
			L:fill(48, 10, 49, 11, 1)
			L:fill(86, 10, 87, 11, 1)
			L:fill(67, 10, 68, 11, 1)
			L:fill(61, 29, 74, 32, 1)
			L:ladder(60, 29, 32)
			L:ladder(75, 29, 32)
			L:fill(36, 31, 38, 32, 1)
			L:fill(97, 31, 99, 32, 1)
			L:pad(50, 33)
			L:pad(85, 33)
			for _, x in JS.nextItem, JS.arr({[0] = 6, 18, 27, 108, 117, 129, length = 6}), -1 do
				L:lamp(x, 20)
				L:lamp(x, 27)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 40, 32, length = 2}), JS.arr({[0] = 56, 32, length = 2}), JS.arr({[0] = 79, 32, length = 2}), JS.arr({[0] = 95, 32, length = 2}), JS.arr({[0] = 44, 11, length = 2}), JS.arr({[0] = 67, 9, length = 2}), (JS.arr({[0] = 91, 11, length = 2})), length = 7}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "sign", x = 10, y = 29, text = "BLUE FORT"}, {kind = "sign", x = 118, y = 29, text = "RED FORT"}, {kind = "crane", x = 67, y = 1, h = 8}, {kind = "cones", x = 46, y = 32}, {kind = "cones", x = 89, y = 32})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 3, 33, length = 3}), JS.arr({[0] = "sandbags", 16, 33, length = 3}), JS.arr({[0] = "wcrate", 27, 33, length = 3}), JS.arr({[0] = "sandbags", 119, 33, length = 3}), JS.arr({[0] = "wcrate", 132, 33, length = 3}), JS.arr({[0] = "wcrate", 108, 33, length = 3}), JS.arr({[0] = "barrel", 12, 26, length = 3}), JS.arr({[0] = "wcrate", 26, 26, length = 3}), JS.arr({[0] = "barrel", 123, 26, length = 3}), JS.arr({[0] = "wcrate", 109, 26, length = 3}), JS.arr({[0] = "sandbags", 18, 19, length = 3}), JS.arr({[0] = "sandbags", 117, 19, length = 3}), JS.arr({[0] = "sandbags", 63, 29, length = 3}), JS.arr({[0] = "sandbags", 72, 29, length = 3}), JS.arr({[0] = "barrel", 45, 33, length = 3}), JS.arr({[0] = "barrel", 90, 33, length = 3}), JS.arr({[0] = "wcrate", 58, 12, length = 3}), (JS.arr({[0] = "wcrate", 77, 12, length = 3})), length = 18}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:flag(0, 5, 33)
			L:flag(1, 130, 33)
			L:spawn(12, 33)
			L:spawn(20, 33)
			L:spawn(10, 26)
			L:spawn(16, 19)
			L:spawn(123, 33)
			L:spawn(115, 33)
			L:spawn(125, 26)
			L:spawn(119, 19)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			highway = JS.ordered({
			name = "HIGHWAY",
			w = 168,
			h = 30,
			theme = "site",
			desc = "OUTDOORS - VERY LONG, AN OVERPASS OVER THE ROAD",
			build = function(self, L)
			L:fill(0, 27, 167, 29, 1)
			L:fill(0, 0, 0, 26, 1)
			L:fill(167, 0, 167, 26, 1)
			L:row(18, 20, 147)
			for _, x in JS.nextItem, JS.arr({[0] = 40, 84, 126, length = 3}), -1 do
				L:fill(x, 19, (x or 0/0) + 1, 22, 1)
			end
			L:fill(8, 24, 12, 26, 1)
			L:fill(13, 21, 17, 26, 1)
			L:fill(155, 24, 159, 26, 1)
			L:fill(150, 21, 154, 26, 1)
			L:ladder(60, 18, 26)
			L:ladder(107, 18, 26)
			L:row(11, 50, 70, 2)
			L:row(11, 97, 117, 2)
			L:ladder(52, 11, 17)
			L:ladder(115, 11, 17)
			for _, x in JS.nextItem, JS.arr({[0] = 30, 74, 92, 136, length = 4}), -1 do
				L:fill(x, 16, (x or 0/0) + 3, 17, 1)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 24, 66, 98, 138, length = 4}), -1 do
				L:fill(x, 25, (x or 0/0) + 4, 26, 1)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 26, length = 2}), JS.arr({[0] = 22, 17, length = 2}), JS.arr({[0] = 46, 17, length = 2}), JS.arr({[0] = 70, 17, length = 2}), JS.arr({[0] = 96, 17, length = 2}), JS.arr({[0] = 120, 17, length = 2}), JS.arr({[0] = 145, 17, length = 2}), JS.arr({[0] = 163, 26, length = 2}), JS.arr({[0] = 34, 26, length = 2}), JS.arr({[0] = 80, 26, length = 2}), JS.arr({[0] = 112, 26, length = 2}), (JS.arr({[0] = 150, 26, length = 2})), length = 12}), -1 do
				local x, y = _v[0], _v[1]
				L:lamp(x, y, true)
			end
			L.deco:push({kind = "sign", x = 55, y = 7, text = "EXIT 12"}, {kind = "sign", x = 102, y = 7, text = "CITY CENTER"}, {kind = "cones", x = 46, y = 26}, {kind = "cones", x = 118, y = 26}, {kind = "crane", x = 84, y = 1, h = 16})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "barrel", 3, 27, length = 3}), JS.arr({[0] = "wcrate", 6, 27, length = 3}), JS.arr({[0] = "sandbags", 50, 27, length = 3}), JS.arr({[0] = "barrel", 78, 27, length = 3}), JS.arr({[0] = "wcrate", 88, 27, length = 3}), JS.arr({[0] = "sandbags", 116, 27, length = 3}), JS.arr({[0] = "barrel", 162, 27, length = 3}), JS.arr({[0] = "wcrate", 164, 27, length = 3}), JS.arr({[0] = "sandbags", 24, 18, length = 3}), JS.arr({[0] = "barrel", 56, 18, length = 3}), JS.arr({[0] = "wcrate", 82, 18, length = 3}), JS.arr({[0] = "barrel", 110, 18, length = 3}), JS.arr({[0] = "sandbags", 142, 18, length = 3}), JS.arr({[0] = "wcrate", 60, 11, length = 3}), (JS.arr({[0] = "wcrate", 107, 11, length = 3})), length = 15}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 27)
			L:spawn(10, 24)
			L:spawn(15, 21)
			L:spawn(22, 18)
			L:spawn(163, 27)
			L:spawn(157, 24)
			L:spawn(152, 21)
			L:spawn(145, 18)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			foundry = JS.ordered({
			name = "FOUNDRY",
			w = 112,
			h = 36,
			theme = "lab",
			desc = "SYMMETRICAL - A PIT, A GANTRY, FLOORS EACH SIDE",
			build = function(self, L)
			L:shell()
			L:fill(1, 33, 110, 34, 1)
			L:fill(46, 33, 65, 33, 0)
			L:row(34, 46, 65, 4)
			L:row(30, 48, 53, 2)
			L:row(30, 58, 63, 2)
			L:row(27, 52, 59, 2)
			L:row(26, 1, 30)
			L:row(26, 81, 110)
			L:row(19, 1, 22)
			L:row(19, 89, 110)
			L:row(19, 34, 77, 2)
			L:row(21, 25, 31, 2)
			L:row(21, 80, 86, 2)
			L:row(12, 1, 40)
			L:row(12, 71, 110)
			L:row(12, 48, 63, 2)
			L:row(14, 43, 46, 2)
			L:row(14, 65, 68, 2)
			for _, x in JS.nextItem, JS.arr({[0] = 6, 27, length = 2}), -1 do
				L:ladder(x, 26, 32)
				L:ladder(111 - (x or 0/0), 26, 32)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 4, 20, length = 2}), -1 do
				L:ladder(x, 19, 25)
				L:ladder(111 - (x or 0/0), 19, 25)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 10, 37, length = 2}), -1 do
				L:ladder(x, 12, 18)
				L:ladder(111 - (x or 0/0), 12, 18)
			end
			L:ladder(40, 19, 32)
			L:ladder(71, 19, 32)
			L:ladder(55, 12, 18)
			L:fill(14, 31, 15, 32, 1)
			L:fill(96, 31, 97, 32, 1)
			L:fill(36, 31, 37, 32, 1)
			L:fill(74, 31, 75, 32, 1)
			L:fill(12, 24, 13, 25, 1)
			L:fill(98, 24, 99, 25, 1)
			L:fill(54, 17, 57, 18, 1)
			L:pad(42, 33)
			L:pad(69, 33)
			for _, x in JS.nextItem, JS.arr({[0] = 8, 24, 44, 67, 87, 103, length = 6}), -1 do
				L:lamp(x, 1)
				L:lamp(x, 20)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 12, 30, 81, 99, length = 4}), -1 do
				L:lamp(x, 27)
			end
			L.deco:push({kind = "tank", x = 3, y = 7.3}, {kind = "tank", x = 104, y = 7.3}, {kind = "reactor", x = 52, y = 3}, {kind = "sign", x = 50, y = 24, text = "FOUNDRY 2"}, {kind = "pipes", y = 15}, {kind = "vent", x = 30, y = 4}, {kind = "vent", x = 80, y = 4}, {kind = "monitors", x = 16, y = 14}, {kind = "monitors", x = 90, y = 14})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "barrel", 3, 33, length = 3}), JS.arr({[0] = "wcrate", 20, 33, length = 3}), JS.arr({[0] = "barrel", 30, 33, length = 3}), JS.arr({[0] = "barrel", 81, 33, length = 3}), JS.arr({[0] = "wcrate", 91, 33, length = 3}), JS.arr({[0] = "barrel", 108, 33, length = 3}), JS.arr({[0] = "crate", 2, 26, length = 3}), JS.arr({[0] = "locker", 17, 26, length = 3}), JS.arr({[0] = "crate", 109, 26, length = 3}), JS.arr({[0] = "locker", 94, 26, length = 3}), JS.arr({[0] = "wcrate", 8, 19, length = 3}), JS.arr({[0] = "wcrate", 103, 19, length = 3}), JS.arr({[0] = "barrel", 45, 19, length = 3}), JS.arr({[0] = "barrel", 66, 19, length = 3}), JS.arr({[0] = "crate", 4, 12, length = 3}), JS.arr({[0] = "table", 22, 12, length = 3}), JS.arr({[0] = "crate", 107, 12, length = 3}), (JS.arr({[0] = "table", 89, 12, length = 3})), length = 18}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			L:spawn(4, 33)
			L:spawn(17, 33)
			L:spawn(8, 26)
			L:spawn(14, 19)
			L:spawn(107, 33)
			L:spawn(94, 33)
			L:spawn(103, 26)
			L:spawn(97, 19)
		end,
		}, {"name", "w", "h", "theme", "desc", "build"}),
			training = JS.ordered({
			name = "TRAINING",
			w = 138,
			h = 64,
			theme = "range",
			training = true,
			areas = JS.arr({[0] = JS.arr({[0] = "ARMORY", 14, 27, length = 3}), JS.arr({[0] = "FIRING RANGE", 27, 27, length = 3}), JS.arr({[0] = "MOVEMENT COURSE", 24, 14, length = 3}), JS.arr({[0] = "GRAPPLE SHAFT", 66, 27, length = 3}), JS.arr({[0] = "LIVE FIRE", 104, 27, length = 3}), JS.arr({[0] = "THE LAB", 60, 36, length = 3}), JS.arr({[0] = "LAB: ACID RUN", 3, 46, length = 3}), JS.arr({[0] = "LAB: WALL CLIMB", 31, 62, length = 3}), JS.arr({[0] = "LAB: BOT ARENA", 64, 62, length = 3}), JS.arr({[0] = "LAB: TARGETS", 85, 62, length = 3}), JS.arr({[0] = "LAB: VENTS", 115, 42, length = 3}), (JS.arr({[0] = "WARDROBE", 70, 36, length = 3})), length = 12}),
			build = function(self, L)
			L:shell()
			L:fill(1, 27, 136, 29, 1)
			L:row(14, 1, 62)
			L:fill(63, 1, 63, 23, 1)
			L:fill(63, 1, 63, 13, 0)
			-- ARMORY (cols 1-24): the cabinets on the back wall, a ladder up to the course
			L.deco:push({kind = "gunlocker", x = 3, y = 23, w = 6, h = 4, use = "guns"}, {kind = "skillbay", x = 11, y = 23, w = 4, h = 4, use = "skills"}, {kind = "medcab", x = 17, y = 23, w = 5, h = 4, use = "med"}, {kind = "sign", x = 9, y = 19, text = "ARMORY"})
			L.signs:push({x = 6.5, y = 21, text = "E - OPEN A CABINET"})
			L:ladder(23, 14, 26)
			L:spawn(14, 27)
			-- FIRING RANGE (cols 25-62): a firing line, dummies at three distances,
			-- one walking, one on a catwalk, one up high
			L:row(26, 25, 25)
			L:row(22, 44, 50, 2)
			L:ladder(43, 22, 26)
			L:row(18, 54, 59, 2)
			L:ladder(53, 18, 26)
			L:ladder(61, 14, 26)
			-- at measured distances from the firing line (a cell's a metre: see how a shot falls off), one walking, one
			-- running, one on the catwalk, one up high
			L.dummies:push({x = 30, y = 27}, {x = 35, y = 27}, {x = 45, y = 27}, {x = 55, y = 27}, {x = 42, y = 27, patrol = JS.arr({[0] = 32, 52, length = 2})}, {x = 50, y = 27, patrol = JS.arr({[0] = 38, 60, length = 2}), fast = true}, {x = 47, y = 22}, {x = 57, y = 18})
			L.deco:push({kind = "sign", x = 34, y = 16, text = "FIRING RANGE"}, {kind = "target", x = 36, y = 20}, {kind = "target", x = 59, y = 23}, {kind = "monitors", x = 26, y = 15.5}, {kind = "vent", x = 50, y = 16})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 30, "5 M", length = 2}), JS.arr({[0] = 35, "10 M", length = 2}), JS.arr({[0] = 45, "20 M", length = 2}), (JS.arr({[0] = 55, "30 M", length = 2})), length = 4}), -1 do
				local x, m = _v[0], _v[1]
				L.signs:push({x = (x or 0/0) - 0.6, y = 25.3, text = m})
			end
			L.signs:push({x = 25.5, y = 22, text = "FIRING LINE"}, {x = 37, y = 18.2, text = "M - OPTIONS"})
			-- MOVEMENT COURSE (upstairs, cols 1-62)
			L:fill(7, 1, 12, 11, 1)
			L:row(12, 7, 12, 5)
			L:fill(17, 10, 18, 13, 1)
			L:row(6, 22, 34, 2)
			L:ladder(21, 6, 13)
			L:row(14, 37, 39, 0)
			L:row(11, 43, 46, 2)
			L:row(8, 48, 51, 2)
			L:row(5, 53, 56, 2)
			L.signs:push({x = 1.5, y = 9.5, text = "CROUCH UNDER"}, {x = 13.3, y = 8, text = "JUMP TWICE"}, {x = 23, y = 3.5, text = "S S - DROP THROUGH"}, {x = 36, y = 11, text = "JUMP THE GAP"}, {x = 26, y = 12, text = "SHIFT - ROLL"})
			L.deco:push({kind = "sign", x = 2, y = 2, text = "MOVEMENT COURSE"})
			-- GRAPPLE SHAFT (cols 64-98): ledges and blocks at every height; crates to break on the floor
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 67, 21, 70, length = 3}), JS.arr({[0] = 76, 17, 79, length = 3}), JS.arr({[0] = 86, 21, 89, length = 3}), JS.arr({[0] = 93, 13, 96, length = 3}), JS.arr({[0] = 81, 9, 84, length = 3}), JS.arr({[0] = 69, 11, 72, length = 3}), JS.arr({[0] = 89, 4, 92, length = 3}), JS.arr({[0] = 66, 5, 68, length = 3}), JS.arr({[0] = 74, 13, 75, 2, length = 4}), JS.arr({[0] = 84, 15, 87, 2, length = 4}), JS.arr({[0] = 95, 20, 97, 2, length = 4}), (JS.arr({[0] = 77, 4, 80, 2, length = 4})), length = 12}), -1 do
				local x0, y, x1, v = _v[0], _v[1], _v[2], _v[3]
				L:row(y, x0, x1, v or 1)
			end
			L.deco:push({kind = "sign", x = 70, y = 2, text = "GRAPPLE SHAFT - Q"}, {kind = "sign", x = 78, y = 24, text = "DEMOLITION"})
			L.dummies:push({x = 94, y = 13}, {x = 82, y = 9})
			-- three together, for what hits a crowd
			L.dummies:push({x = 80, y = 27}, {x = 82, y = 27}, {x = 84, y = 26.99})
			L.signs:push({x = 79, y = 24.5, text = "AREA SKILLS"})
			L.deco:push({kind = "tank", x = 90, y = 22.5}, {kind = "tank", x = 65, y = 22.5}, {kind = "pipes", y = 1}, {kind = "server", x = 97, y = 22.4})
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 68, 27, length = 3}), JS.arr({[0] = "wcrate", 69, 27, length = 3}), JS.arr({[0] = "wcrate", 68, 27, 14, length = 4}), JS.arr({[0] = "barrel", 72, 27, length = 3}), JS.arr({[0] = "barrel", 73, 27, length = 3}), JS.arr({[0] = "crate", 76, 27, length = 3}), JS.arr({[0] = "crate", 77, 27, length = 3}), JS.arr({[0] = "crate", 76, 27, 12, length = 4}), JS.arr({[0] = "sandbags", 88, 27, length = 3}), JS.arr({[0] = "barrel", 91, 27, length = 3}), JS.arr({[0] = "wcrate", 94, 27, length = 3}), JS.arr({[0] = "wcrate", 95, 27, length = 3}), JS.arr({[0] = "wcrate", 94, 27, 14, length = 4}), JS.arr({[0] = "locker", 97, 27, length = 3}), JS.arr({[0] = "crate", 77, 17, length = 3}), JS.arr({[0] = "barrel", 87, 21, length = 3}), JS.arr({[0] = "crate", 30, 6, length = 3}), (JS.arr({[0] = "table", 26, 6, length = 3})), length = 18}), -1 do
				local k, x, y, lift = _v[0], _v[1], _v[2], _v[3]
				L:prop(k, x, y, 0, (if lift ~= nil then lift else 0))
			end
			for _, x in JS.nextItem, JS.arr({[0] = 5, 12, 19, length = 3}), -1 do
				L:lamp(x, 15)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 30, 40, 50, 58, length = 4}), -1 do
				L:lamp(x, 15)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 4, 15, 27, 40, 52, length = 5}), -1 do
				L:lamp(x, 1)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 71, 82, 93, length = 3}), -1 do
				L:lamp(x, 1)
			end
			L:lamp(78, 18)
			L:lamp(88, 22)
			for _, x in JS.nextItem, JS.arr({[0] = 68, 76, 84, 92, length = 4}), -1 do
				L:lamp(x, 22, false)
			end
			-- LIVE FIRE (cols 100-136): three bays, a wall from the ceiling down between each and a door at the floor, and
			-- the shooters in a bay only start up with you in it. One fires along the floor at a plate, the same place every
			-- time; one fires down from a ledge at one spot; two fire at you, if they can see you, with cover to get behind.
			-- For the shield, deflect, the roll, taking cover. (M turns them off.)
			L:fill(99, 1, 99, 23, 1)
			L:fill(111, 1, 111, 23, 1)
			L:fill(124, 1, 124, 23, 1)
			L:fill(101, 25, 101, 26, 1)
			L:row(18, 120, 123, 2)
			L:fill(127, 25, 128, 26, 1)
			L:fill(131, 22, 131, 26, 1)
			L:row(21, 125, 129, 2)
			L:ladder(126, 21, 26)
			L:row(18, 133, 136, 2)
			L.signs:push({x = 100.5, y = 9, text = "LIVE FIRE"}, {x = 100.5, y = 11, text = "THEY SHOOT BACK"}, {x = 100.5, y = 13, text = "M - TURN THEM OFF"})
			L.signs:push({x = 102, y = 20, text = "THE SAME LINE"}, {x = 112.5, y = 20, text = "THE SAME SPOT"}, {x = 125.5, y = 16, text = "THEY AIM AT YOU"})
			L.deco:push({kind = "sign", x = 102, y = 2, text = "BAY 1"}, {kind = "sign", x = 114, y = 2, text = "BAY 2"}, {kind = "sign", x = 127, y = 2, text = "BAY 3"}, {kind = "target", x = 116, y = 25}, {kind = "monitors", x = 118, y = 5}, {kind = "server", x = 135, y = 22.4}, {kind = "vent", x = 106, y = 5})
			L.dummies:push({x = 109, y = 27, shooter = "wall", zone = JS.arr({[0] = 100, 111, length = 2}), aim = 3.141592653589793, gun = "m4a1"}, {x = 122, y = 18, shooter = "wall", zone = JS.arr({[0] = 112, 124, length = 2}), aim = 2.1207963267948964, gun = "m9"}, {x = 135, y = 18, shooter = "aim", zone = JS.arr({[0] = 125, 137, length = 2}), gun = "m4a1"}, {x = 135, y = 27, shooter = "aim", zone = JS.arr({[0] = 125, 137, length = 2}), gun = "m9"})
			for _, x in JS.nextItem, JS.arr({[0] = 105, 117, 130, length = 3}), -1 do
				L:lamp(x, 1)
			end
			for _, x in JS.nextItem, JS.arr({[0] = 105, 117, 130, length = 3}), -1 do
				L:lamp(x, 16)
			end
			-- THE LAB (underground, rows 30-62): down a ladder from the armory or from the live fire bays, a corridor the
			-- length of it, and under that five rooms to try things in - each down a ladder from the corridor.
			L:ladder(2, 27, 35)
			L:ladder(98, 27, 35)
			L:fill(1, 36, 136, 37, 1)
			for _, x in JS.nextItem, JS.arr({[0] = 27, 47, 81, 111, length = 4}), -1 do
				L:fill(x, 38, x, 61, 1)
			end
			L.deco:push({kind = "sign", x = 52, y = 31, text = "SUBLEVEL B1 - THE LAB"}, {kind = "monitors", x = 10, y = 31.5}, {kind = "monitors", x = 88, y = 31.5}, {kind = "monitors", x = 120, y = 31.5}, {kind = "server", x = 20, y = 32.4}, {kind = "server", x = 42, y = 32.4}, {kind = "server", x = 106, y = 32.4}, {kind = "server", x = 130, y = 32.4}, {kind = "reactor", x = 66, y = 30.2}, {kind = "tank", x = 30, y = 31.5}, {kind = "tank", x = 76, y = 31.5}, {kind = "pipes", y = 30}, {kind = "vent", x = 46, y = 39}, {kind = "vent", x = 96, y = 39})
			for _, x in JS.nextItem, JS.arr({[0] = 6, 18, 32, 46, 60, 74, 88, 102, 116, 130, length = 10}), -1 do
				L:lamp(x, 30)
			end
			L.signs:push({x = 3.5, y = 33, text = "B1 - THE LAB"}, {x = 94, y = 33, text = "B1 - THE LAB"})
			-- THE WARDROBE (the corridor, under the armory): every look there is, on show - E by one to put it on
			-- (twelve between the ladders at the near end, the rest further along, past the wall climb's ladder)
			for i = 0, 9 do
				L.wardrobe:push({x = 53 + i * 1.6, y = 36})
			end
			L.signs:push({x = 59, y = 31.6, text = "WARDROBE - E: WEAR"})
			-- and the wardrobe itself, past them: hair, eyes, tops and trousers, each on its own, in the colour you like
			L.deco:push({kind = "closet", x = 72.6, y = 32, w = 3, h = 4, use = "closet"})
			-- ACID RUN (cols 1-26): blocks to jump between over an acid bath - fall in and you're back at your spawn
			L:fill(1, 50, 26, 61, 1)
			L:row(50, 6, 22, 4)
			L:fill(1, 46, 5, 49, 1)
			L:fill(23, 46, 26, 49, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 46, length = 2}), JS.arr({[0] = 12, 44, length = 2}), JS.arr({[0] = 16, 47, length = 2}), (JS.arr({[0] = 20, 45, length = 2})), length = 4}), -1 do
				local x, y = _v[0], _v[1]
				L:fill(x, y, (x or 0/0) + 1, y, 1)
			end
			L:ladder(3, 36, 45)
			L:ladder(25, 36, 45)
			L.signs:push({x = 8, y = 40, text = "ACID RUN"}, {x = 7, y = 41.5, text = "SAVE YOUR SPAWN FIRST"})
			for _, x in JS.nextItem, JS.arr({[0] = 6, 20, length = 2}), -1 do
				L:lamp(x, 38)
			end
			-- WALL CLIMB (cols 28-46): a shaft to climb by jumping off its walls, out at the top through the corridor's
			-- grating; a way out at the bottom, back to the ladder
			L:fill(34, 40, 35, 59, 1)
			L:fill(40, 40, 41, 59, 1)
			L:fill(36, 36, 39, 37, 0)
			L:row(36, 36, 39, 2)
			L:fill(36, 52, 36, 52, 1)
			L:fill(39, 46, 39, 46, 1)
			L:ladder(29, 36, 61)
			L.signs:push({x = 36, y = 33.5, text = "WALL CLIMB"}, {x = 29.5, y = 39, text = "JUMP OFF THE WALLS"})
			L:lamp(37, 38)
			L:lamp(44, 54)
			L.dummies:push({x = 44, y = 62})
			-- BOT ARENA (cols 48-80): an open pit with floors to fight across - TAB, BOTS puts them in
			L:row(56, 52, 58, 2)
			L:row(56, 70, 76, 2)
			L:row(51, 60, 68, 2)
			L:row(46, 52, 56, 2)
			L:row(46, 72, 76, 2)
			L:fill(58, 60, 59, 61, 1)
			L:fill(69, 60, 70, 61, 1)
			L:ladder(50, 36, 61)
			L:ladder(78, 36, 61)
			L:pad(64, 62)
			L.signs:push({x = 57, y = 40, text = "BOT ARENA"}, {x = 54.5, y = 41.5, text = "TAB - BOTS - ADD A BOT"})
			for _, x in JS.nextItem, JS.arr({[0] = 54, 64, 74, length = 3}), -1 do
				L:lamp(x, 38)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "wcrate", 49, 62, length = 3}), JS.arr({[0] = "barrel", 66, 62, length = 3}), JS.arr({[0] = "wcrate", 79, 62, length = 3}), JS.arr({[0] = "crate", 54, 46, length = 3}), (JS.arr({[0] = "crate", 74, 46, length = 3})), length = 5}), -1 do
				local k, x, y = _v[0], _v[1], _v[2]
				L:prop(k, x, y)
			end
			-- TARGETS (cols 82-110): dummies at every height and pace, walking, running, up on the floors
			L:row(56, 86, 92, 2)
			L:row(50, 96, 102, 2)
			L:row(44, 88, 94, 2)
			L:row(56, 100, 108, 2)
			L:ladder(83, 36, 61)
			L.dummies:push({x = 90, y = 62, patrol = JS.arr({[0] = 86, 108, length = 2})}, {x = 89, y = 56}, {x = 99, y = 50, patrol = JS.arr({[0] = 96, 102, length = 2})}, {x = 91, y = 44}, {x = 104, y = 56, patrol = JS.arr({[0] = 100, 108, length = 2}), fast = true}, {x = 108, y = 62})
			L.signs:push({x = 92, y = 40, text = "TARGETS"}, {x = 84.5, y = 59, text = "FROM HERE"})
			for _, x in JS.nextItem, JS.arr({[0] = 90, 104, length = 2}), -1 do
				L:lamp(x, 38)
			end
			L.deco:push({kind = "target", x = 109, y = 58})
			-- VENTS (cols 112-136): ducts to crawl along, dropping from one to the next, to a room at the bottom - and a
			-- ladder up the far wall, back to the corridor
			L:fill(112, 43, 135, 61, 1)
			L:row(42, 112, 118)
			L:fill(112, 44, 133, 45, 0)
			L:row(44, 112, 133, 5)
			L:fill(119, 43, 120, 44, 0)
			L:fill(134, 44, 135, 47, 0)
			L:fill(115, 48, 135, 49, 0)
			L:row(48, 115, 133, 5)
			L:fill(115, 50, 116, 51, 0)
			L:fill(115, 52, 134, 53, 0)
			L:row(52, 117, 134, 5)
			L:fill(133, 54, 134, 55, 0)
			L:fill(113, 56, 135, 61, 0)
			L:ladder(113, 36, 41)
			L:ladder(136, 36, 61)
			L.signs:push({x = 113.5, y = 39.5, text = "VENTS"}, {x = 118, y = 57.5, text = "YOU MADE IT"})
			L:lamp(124, 56)
			L.dummies:push({x = 120, y = 62}, {x = 128, y = 62})
		end,
		}, {"name", "w", "h", "theme", "training", "areas", "build"}),
		}, {"lab", "warehouse", "office", "rooftops", "site", "reactor", "yard", "metro", "towers", "mine", "colosseum", "harbor", "pit", "canyon", "forts", "highway", "foundry", "training"})
	M.MAP_KEYS = JS.arr({[0] = "lab", "warehouse", "office", "rooftops", "site", "reactor", "yard", "metro", "towers", "mine", "colosseum", "harbor", "pit", "canyon", "forts", "highway", "foundry", length = 17})
end
return hoist, run
end
