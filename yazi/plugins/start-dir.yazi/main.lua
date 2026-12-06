-- Remembers the directory Yazi was started in; the entry cds back to it
local get_dir = ya.sync(function(st) return st.dir end)

local function setup(st)
	local cwd = fs.cwd()
	st.dir = cwd and tostring(cwd) or nil
end

local function entry()
	local dir = get_dir()
	if dir then
		ya.emit("cd", { dir })
	end
end

return { setup = setup, entry = entry }
