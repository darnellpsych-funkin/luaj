-- incrustar.lua
-- Pasa las bibliotecas que están en Lua a texto de C. Se usa después de
-- cambiarlas, desde la carpeta del repositorio (con cualquier Lua):
--
--   ./luaj herramientas/incrustar.lua

local files = {
	{"ljprelude.lua", "ljprelude.h"},
	{"haxe/preludio.lua", "haxe/preludio.h"},
}

for _, names in ipairs(files) do
	local input, output = names[1], names[2]
	local out = {
		"/* " .. output:match("[^/]*$") .. ": es " .. input:match("[^/]*$") ..
		". No se edita: se genera con\n   herramientas/incrustar.lua */\n"
	}
	for text in io.lines(input) do
		-- sin los comentarios que ocupan toda la línea ni los espacios del
		-- principio (deja la línea vacía, para que los números no cambien)
		local line = text:gsub("^%s*%-%-.*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
		line = line:gsub("%s+%-%-%s[^\"']*$", "")  -- comentario al final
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
end
