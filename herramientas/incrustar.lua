-- incrustar.lua
-- Pasa ljprelude.lua a ljprelude.h, como texto de C. Se usa después de
-- cambiar ljprelude.lua, desde la carpeta del repositorio:
--
--   ./luaj herramientas/incrustar.lua        (o con cualquier Lua)

local input, output = "ljprelude.lua", "ljprelude.h"

local out = {
	"/* ljprelude.h: es ljprelude.lua. No se edita: se genera con\n" ..
	"   herramientas/incrustar.lua */\n"
}
for text in io.lines(input) do
	-- sin los comentarios que ocupan toda la línea ni los espacios del
	-- principio (deja la línea vacía, para que los números no cambien)
	local line = text:gsub("^%s*%-%-.*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
	line = line:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("%?%?", "?\\?")
	line = line:gsub("[\128-\255]", function(c)
		return string.format("\\%03o", c:byte())
	end)
	out[#out + 1] = '"' .. line .. '\\n"\n'
end

local f = assert(io.open(output, "wb"))
f:write(table.concat(out))
f:close()
print(output .. ": " .. #out - 1 .. " líneas")
