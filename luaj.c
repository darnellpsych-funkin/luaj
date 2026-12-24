/*
** luaj.c
** Programa de consola: ejecuta un script de LuaJ.
**
**   luaj script.luaj [valores...]     (tambien .luajx, .lua, etc.)
**   luaj -e "codigo"                  (con la sintaxis de los .luajx)
**
** Se compila con todo lo demas en un solo archivo (ver onelua.c):
**   gcc -O2 -std=gnu99 -DLUA_USE_LINUX -DMAKE_LUAJ -o luaj onelua.c -lm -ldl
*/

#define luaj_c

#include "lprefix.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "lua.h"

#include "lauxlib.h"
#include "lualib.h"
#include "luaj.h"


/* agrega de donde viene el error y lo traduce (LuaJ.translate) */
static int msghandler (lua_State *L) {
  const char *msg = luaL_tolstring(L, 1, NULL);
  if (lua_getglobal(L, "LuaJ") == LUA_TTABLE &&
      lua_getfield(L, -1, "translate") == LUA_TFUNCTION) {
    lua_pushstring(L, msg);
    if (lua_pcall(L, 1, 1, 0) == LUA_OK && lua_isstring(L, -1))
      msg = lua_tostring(L, -1);
  }
  luaL_traceback(L, L, msg, 1);
  return 1;
}


static int run (lua_State *L, int status, int nargs) {
  if (status == LUA_OK) {
    int base = lua_gettop(L) - nargs;
    lua_pushcfunction(L, msghandler);
    lua_insert(L, base);
    status = lua_pcall(L, nargs, 0, base);
  }
  else {  /* error al compilar */
    lua_pushcfunction(L, msghandler);
    lua_insert(L, -2);
    lua_call(L, 1, 1);
  }
  if (status != LUA_OK) {
    fprintf(stderr, "luaj: %s\n", lua_tostring(L, -1));
    return 1;
  }
  return 0;
}


int main (int argc, char **argv) {
  lua_State *L;
  int result = 1;
  if (argc < 2) {
    printf("%s (%s)\nuso: %s script.luaj [valores...]\n", LUAJ_RELEASE,
           LUA_VERSION, argv[0]);
    return 1;
  }
  L = luaL_newstate();
  if (L == NULL) {
    fprintf(stderr, "luaj: no hay memoria\n");
    return 1;
  }
  luaL_openlibs(L);
  if (strcmp(argv[1], "-e") == 0 && argc > 2) {
    luaL_openluaj(L, LUAJ_EXPANDED);
    result = run(L, luaL_loadbufferx(L, argv[2], strlen(argv[2]), "=-e",
                                     "tx"), 0);
  }
  else {
    int dialect = luaL_jdialectof(argv[1]);
    int i, status;
    luaL_openluaj(L, (dialect < 0) ? LUAJ_EXPANDED : dialect);
    lua_createtable(L, argc - 2, 2);
    for (i = 0; i < argc; i++) {
      lua_pushstring(L, argv[i]);
      lua_rawseti(L, -2, i - 1);
    }
    lua_setglobal(L, "arg");
    status = luaL_loadfilex(L, argv[1], "bt");
    if (status == LUA_OK) {
      for (i = 2; i < argc; i++) lua_pushstring(L, argv[i]);
      result = run(L, status, argc - 2);
    }
    else
      result = run(L, status, 0);
  }
  lua_close(L);
  return result;
}
