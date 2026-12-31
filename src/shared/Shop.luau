-- The game's own money: what each skill costs, what everyone starts with, what a match pays. Both the server (who has the
-- say) and the shop's screen go by this: change a number here and it's changed.
return {
	start = 500,                                                 -- coins, for someone new
	-- a present, once to each player, whenever they next come in (every skill there is comes to 22800). For another one later:
	-- another id. For none: take the line out.
	gift = { id = "gift1", coins = 25000 },
	free = { "grapple", "cloak", "decoy", "blaze" },             -- everyone's
	price = {
		archery = 300, lock = 300, shield = 300, cards = 400, fang = 400,
		vampire = 600, deflect = 600, chidori = 700, jumper = 600, hack = 600, steal = 600, octo = 700,
		murasaki = 1000, galaxy = 1000, demon = 900, sande = 1100, roar = 900, aurum = 1000, adapt = 900,
		truck = 1500, judge = 1500, reap = 1500, guanyin = 1800, excal = 1800, ea = 1800,
	},
	-- a match: for playing it, for each one put down, for winning. No more at once than `most`, nor than so much for each
	-- second since the last time: a match runs on the players' own machines, so what one says of itself goes only so far.
	play = 20, kill = 5, win = 40, most = 150, aSecond = 0.6,
	alone = 0.5,                                                 -- against bots: this much of it
}
