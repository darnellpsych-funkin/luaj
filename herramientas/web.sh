#!/bin/sh
# web.sh: compila la VM para los juegos que corren en el navegador (HTML5).
# Necesita Emscripten (emcc). Deja luaj_web.js, que se carga antes que el juego:
#
#   herramientas/web.sh [carpeta]
#   <script src="luaj_web.js"></script>
set -e
cd "$(dirname "$0")/.."
out="${1:-.}"
funcs=$(grep -oE '\bluaj_[a-z]+ \(' haxe/luaj_haxe.h | sed 's/ (//' | sort -u | grep -v '^luaj_haxe' \
	| sed "s/.*/'_&'/" | tr '\n' ',' | sed 's/,$//')
emcc -O2 -std=gnu99 haxe/luaj_haxe.c -o "$out/luaj_web.js" \
	-s SINGLE_FILE=1 -s WASM_ASYNC_COMPILATION=0 -s MODULARIZE=0 \
	-s EXPORT_NAME=LuaJModule -s ALLOW_MEMORY_GROWTH=1 -s ALLOW_TABLE_GROWTH=1 \
	-s TOTAL_STACK=5MB -s ENVIRONMENT=web,node -s FILESYSTEM=0 \
	-s EXPORTED_FUNCTIONS="[$funcs,'_malloc','_free']" \
	-s EXPORTED_RUNTIME_METHODS="['addFunction','UTF8ToString','stringToUTF8','lengthBytesUTF8','getValue']"
echo 'var LuaJModule = Module; if (typeof globalThis !== "undefined") globalThis.LuaJModule = Module;' >> "$out/luaj_web.js"
echo "$out/luaj_web.js"
