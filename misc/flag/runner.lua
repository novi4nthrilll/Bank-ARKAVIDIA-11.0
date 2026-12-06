local path = arg[1]
local fh = assert(io.open(path, "rb"))
local src = fh:read("a")
fh:close()

local env = {}
for _, k in ipairs{"assert","error","ipairs","next","pairs","pcall","print",
                   "rawequal","rawget","rawlen","rawset","select","setmetatable",
                   "getmetatable","tonumber","tostring","type","xpcall","_VERSION"} do
  env[k] = _G[k]
end
for _, lib in ipairs{"string","math","table","utf8","coroutine"} do
  local t = {}
  for k, v in pairs(_G[lib]) do t[k] = v end
  env[lib] = t
end
env.string.dump = nil
env.io = {
  read  = io.read,
  write = io.write,
  lines = function() return io.lines() end,
}
local real_load = load
env.load = function(s, name, _, e) return real_load(s, name, "t", e or env) end
env._G = env

local fn, err = real_load(src, "=sub", "t", env)
if not fn then
  io.stderr:write("syntax error: ", tostring(err), "\n")
  os.exit(3)
end
local ok, e = pcall(fn)
if not ok then
  io.stderr:write("runtime error: ", tostring(e), "\n")
  os.exit(4)
end
