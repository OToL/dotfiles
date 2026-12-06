--- @since 26.8.15
--- @sync entry

-- Hide/show the parent or preview pane. The hidden pane's share goes to the
-- current (middle) pane only, so the other side pane keeps its width.
-- Usage: plugin toggle-side parent | preview

local SIDE = { parent = 1, preview = 3 }

local function get()
	local r = rt.mgr.ratio
	return { r[1], r[2], r[3] }
end

local function same(a, b)
	return a ~= nil and a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
end

local function entry(st, job)
	local i = SIDE[job.args[1]]
	if not i then
		return ya.notify { title = "toggle-side", content = "Expected 'parent' or 'preview'", level = "error", timeout = 3 }
	end

	-- The ratio was changed elsewhere (config reload, another plugin): start over from it.
	local cur = get()
	if not same(st.applied, cur) then
		st.orig, st.hidden = cur, {}
	end

	st.hidden[i] = not st.hidden[i]

	local O = st.orig
	local N = { O[1], O[2], O[3] }
	for _, k in pairs(SIDE) do
		if st.hidden[k] then
			N[2] = N[2] + O[k]
			N[k] = 0
		end
	end

	st.applied = N
	rt.mgr.ratio = { N[1], N[2], N[3] }
	ya.emit("app:resize", {})
end

return { entry = entry }
