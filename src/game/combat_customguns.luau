-- combat/customguns.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["combat/customguns.js"]
local function hoist()
	-- Guns made (or redrawn) in the gun editor (editor.html). Each is a JSON file
	-- in assets/guns/, listed in assets/guns/index.json; they're loaded before the
	-- gun art and stats are built, so a custom gun is a gun like any other - and
	-- one with the key of a built-in gun replaces it.
	--
	-- File format (what the editor saves):
	--   key, name, cls ('pistol' | 'smg' | 'rifle' | 'sniper' | 'shotgun' | 'lmg'), base (gun it started from)
	--   stats: { damage, fireInterval, magSize, reloadTime, shellTime, auto, burst, pellets, spread, recoil, climb, caliber }
	--   reload: 'mag' | 'shells' | 'steps' (steps: the base gun's break-open / revolver timeline)
	--   action: 'none' | 'pump' | 'bolt' | 'lever'   what has to be worked after each shot
	--   loadFrom: 'below' | 'top'                    where shells go in (shell reloads)
	--   rack: whether a mag reload ends by pulling the charging handle
	--   pal: extra colours { char: '#rrggbb' } on top of the gun palette
	--   art: { parts: { name: { x, y, rows } }, order, points, slots, bolt, slide, pump, ... }
	--        (the same as a hand-drawn gun in gunart.js)
	M.load = function(self) return JS.arr({length = 0}) end
end
local function run()
	M.CUSTOM_GUNS = M.load(nil)
end
return hoist, run
end
