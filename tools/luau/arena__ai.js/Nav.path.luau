function(self, from, to, bias, avoid, extra)
	-- (as in the original - the same heap, so the same way found - without a list made for every step of it)
	if not from or not to then return nil end
	if from == to then return JS.arr({ length = 0 }) end
	local abs = math.abs
	local tx, ty = to.cx, to.cy
	local g, came, by, closed = { [from] = 0 }, {}, {}, {}
	local cost, node, n = { abs(from.cx - tx) * 0.9 + abs(from.cy - ty) }, { from }, 1
	while n > 0 do
		local cur = node[1]
		local lc, ln = cost[n], node[n]
		n -= 1
		if n > 0 then
			local i = 1
			while true do
				local l = i * 2
				if l > n then break end
				if l < n and cost[l + 1] < cost[l] then l += 1 end
				if cost[l] >= lc then break end
				cost[i], node[i] = cost[l], node[l]
				i = l
			end
			cost[i], node[i] = lc, ln
		end
		if closed[cur] then continue end
		if cur == to then
			local back, m = {}, 0
			local c = cur
			while came[c] do m += 1; back[m] = { node = c, edge = by[c], from = came[c] }; c = came[c] end
			local out = { length = m }
			for i = 1, m do out[m - i] = back[i] end
			return JS.arr(out)
		end
		closed[cur] = true
		local at, edges = g[cur], cur.edges
		for i = 0, edges.length - 1 do
			local e = edges[i]
			local o = e.to
			if not closed[o] then
				local c = at + e.cost + (bias and bias:get(o) or 0) + (extra and extra:get(o) or 0) + (if avoid and avoid:has(e) then 60 else 0)
				local old = g[o]
				if not old or c < old then
					g[o], came[o], by[o] = c, cur, e
					local v = c + abs(o.cx - tx) * 0.9 + abs(o.cy - ty)
					n += 1
					local k = n
					while k > 1 do
						local p = k // 2
						if cost[p] <= v then break end
						cost[k], node[k] = cost[p], node[p]
						k = p
					end
					cost[k], node[k] = v, o
				end
			end
		end
	end
	return nil
end
