-- entities/rig.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["entities/rig.js"]
local function hoist()
	-- Leg pose for walk frame f: [[dxL, liftL], [dxR, liftR]]; `side` (0..1) is
	-- how sideways the movement is - walking up/down the screen shortens the stride.
	M.walkLegs = function(self, f, side)
		local stride = function(_, dx) return math.sign((dx or 0/0)) * math.floor(math.abs((dx or 0/0)) * (0.5 + 0.5 * (side or 0/0)) + 0.5) end
		local rx, rl
		do
			local _t1 = M.FOOT_CYCLE[f]
			rx = _t1[0]
			rl = _t1[1]
		end
		local lx, ll
		do
			local _t2 = M.FOOT_CYCLE[math.fmod(((f or 0/0) + 4 or 0/0), 8)]
			lx = _t2[0]
			ll = _t2[1]
		end
		return JS.arr({[0] = JS.arr({[0] = stride(nil, lx), ll, length = 2}), (JS.arr({[0] = stride(nil, rx), rl, length = 2})), length = 2})
	end

	-- Translate + mirror so local coords have the feet at (0, 0), facing +x.
	M.enterFacing = function(self, ctx, x, y, facing)
		ctx:save()
		-- +1 when mirrored keeps the body's centre column in place
		ctx:translate((if (facing or 0/0) < 0 then (x or 0/0) + 1 else x), y)
		if (facing or 0/0) < 0 then
			ctx:scale(-1, 1)
		end
	end
end
local function run()
	-- Shared bits for layered characters (player + zombies): all parts live on
	-- one 32x32 canvas with the feet at (16, 32), and are animated by moving
	-- whole parts a pixel or two (no stretching).
	M.ORIGIN_X = 16
	M.ORIGIN_Y = 32
	-- Walk: 8 frames, two steps. The body (and head with it) rises a pixel while
	-- the feet pass each other and drops back when a foot lands. Each foot is
	-- planted for half the cycle sliding backward, then swings forward through
	-- the air: [dx, lift] per frame.
	M.WALK_BODY = JS.arr({[0] = 0, -1, -1, 0, 0, -1, -1, 0, length = 8})
	-- The head rides a pixel higher than the body at the top of each step.
	M.WALK_HEAD = JS.arr({[0] = 0, -1, -2, -1, 0, -1, -2, -1, length = 8})
	M.FOOT_CYCLE = JS.arr({[0] = JS.arr({[0] = 2, 0, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = -2, 0, length = 2}), JS.arr({[0] = -1, 1, length = 2}), JS.arr({[0] = 0, 2, length = 2}), JS.arr({[0] = 1, 2, length = 2}), (JS.arr({[0] = 1, 1, length = 2})), length = 8})
	M.STEP_FRAMES = JS.ordered({[0] = "R", [4] = "L"}, {0, 4})
end
return hoist, run
end
