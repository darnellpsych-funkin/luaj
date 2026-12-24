# LuaJ

Addon de Lua por **joaquinalonso**, exclusivo para el uso de FNF. Es Lua 5.5 con una sintaxis más corta, clases, esperas y los objetos del juego directo desde el script. Un `.lua` de Psych Engine funciona igual si se le cambia la extensión a `.luaj`: todo lo nuevo es opcional.

```lua
function onSongStart()
	hastaBeat(16)                              -- espera sin frenar el juego
	FlxTween.tween(bf, {alpha: 0.5}, 1, {onComplete: t -> bf.alpha = 1})
	esperar(2)
	camGame.zoom += 0.1
	texto.text = `Beat {curBeat}, vida {health * 50, 0}%`
end
```

| Extensión | Qué es |
|---|---|
| `.luaj` | LuaJ normal: scripts de canciones, escenarios, personajes, eventos, notas y menús |
| `.luajx` | LuaJ X, expandido: además tiene `class`, `switch`, `try`/`catch` y `var` |
| `.luajxx` | LuaJ X con los modcharts y los charts listos para usar |
| `.luajg` | Global: corre en todos los menús y canciones, sin reiniciarse |
| `.luajgx` | Global, expandido |

| Engine | Estado |
|---|---|
| [Flux Engine](https://github.com/darnellpsych-funkin/FNF-FluxEngine) (Psych Engine 1.0.4) | Viene incluido |
| [Flux Slice Engine](https://github.com/darnellpsych-funkin/Flux-Slice-Engine) (P-Slice Engine 3.4) | Viene incluido |
| [basegame Flux Slice Engine](https://github.com/darnellpsych-funkin/basegame-Flux-Slice-Engine) (el juego base, V-Slice) | Viene incluido |
| Otros engines hechos en Haxe | Se puede agregar: ver [Ponerlo en otro engine](#ponerlo-en-otro-engine) |

> No tiene nada que ver con el [LuaJ de Java](https://github.com/luaj/luaj): solo se llama igual.

Los ejemplos están en [`ejemplos/`](ejemplos).

## La sintaxis de `.luaj`

Todo lo de Lua sigue valiendo. Además:

| Se escribe | Es lo mismo que |
|---|---|
| `x += 1` (también `-=` `*=` `/=` `//=` `%=` `^=` `..=` `&=` `\|=`) | `x = x + 1` |
| `x++` `x--` | `x = x + 1`, `x = x - 1` |
| `a != b`, `!a`, `a && b`, `a \|\| b` | `a ~= b`, `not a`, `a and b`, `a or b` |
| `condición ? 1 : 2` (con espacio antes de los `:`) | si se cumple es 1, si no 2 |
| `if condición then 1 else 2` | lo mismo, como valor |
| `a ?? b`, `a ??= b` | `a`, o `b` si `a` es nil |
| `a?.b`, `a?:metodo()`, `a?[1]` | si `a` es nil da nil, en vez de un error |
| `` `Hola {nombre}` `` | `"Hola " .. tostring(nombre)` |
| `` `{vida, 0}%` ``, `` `{x, "%.2f"}` `` | con esa cantidad de decimales, o con ese formato |
| `x -> x * 2` | `function(x) return x * 2 end` |
| `(a, b) -> do ... end`, `() -> ...` | funciones con más de una línea o sin parámetros |
| `function f(x, y = 5)` | si no se pasa `y`, vale 5 |
| `for i in 0...4 do` | del 0 al 3, como en Haxe |
| `for i, v in lista do` | como `ipairs` o `pairs`, y también con las listas del juego |
| `continue` | pasa a la próxima vuelta del bucle |
| `local {x, alto = h} = tabla`, `local [a, b] = lista` | `x` es `tabla.x` y `h` es `tabla.alto`; `a` y `b` son los dos primeros de la lista |
| `{x: 1, y: 2}` | `{x = 1, y = 2}` |
| `new FlxSprite(0, 0)` | `FlxSprite(0, 0)` |
| `import flixel.FlxSprite` | `local FlxSprite = import('flixel.FlxSprite')` |
| `1_000_000`, `0b1010`, `/* comentario */` | |
| `tamaño = 5`, `año = 2026` | los nombres pueden tener ñ y acentos |

`+` también une textos (`'Puntos: ' + 10`) y las palabras reservadas sirven como nombre de un campo (`tabla.end`).

## Esperar sin frenar el juego

Cualquier función del script puede esperar, también `onCreate` y `onUpdate`. Lo demás sigue corriendo.

| Función | Hace |
|---|---|
| `esperar(segundos)` / `wait` | Espera ese tiempo |
| `esperarBeat(n)` / `waitBeat`, `esperarStep(n)` / `waitStep` | Espera esa cantidad de beats o steps |
| `hastaBeat(n)` / `untilBeat`, `hastaStep(n)` / `untilStep` | Espera a que llegue ese beat o step |
| `esperarEvento('onSongStart')` / `waitFor` | Espera a que pase eso |
| `despues(segundos, función)` / `after` | La llama más tarde |
| `cada(segundos, función)` / `every` | La llama todo el tiempo, cada tantos segundos |
| `alMismoTiempo(función)` / `spawn` | La corre aparte |
| `cancelar(tarea)` / `cancel` | Corta lo que devolvieron las tres de arriba |

También están las de Luau: `task.wait`, `task.spawn`, `task.delay`, `task.defer` y `task.cancel`.

`on('beatHit', función)` agrega una función a un evento sin pisar `onBeatHit` (puede haber varias), y `off` la saca.

## Los objetos del juego

- **Los campos del juego** se usan directo: `health += 0.1`, `camHUD.angle = 5`, `boyfriend` (o `bf`), `dad`, `gf`...
- **Los métodos** se pueden llamar con `:` o con `.`: `bf:playAnim('hey')` y `bf.playAnim('hey')` son lo mismo.
- **Lo que se crea con un nombre** queda como variable: después de `makeLuaSprite('fondo', ...)` se puede usar `fondo.alpha = 0.5`.
- **Las clases** no necesitan `import`: `FlxSprite`, `FlxTween`, `FlxColor.RED`, `HealthIcon`, `Conductor.songPosition`...
- **Las listas del juego** empiezan en 1, como en Lua: `for i, nota in unspawnNotes do`, `strumLineNotes.members[1]`.
- **Las funciones de Lua** sirven como callbacks de Haxe: `{onComplete: t -> print('listo')}`.
- Una variable del script con el nombre de un campo del juego no lo cambia (avisa una vez). Para cambiarlo se usa `game.`: `game.health = 2`.

## LuaJ X (`.luajx`)

```lua
class Jefe extends FlxSprite
	static cuantos = 0
	vida = 100

	function new(x, y)
		super(x, y)
		this.loadGraphic(Paths.image('jefe'))
		Jefe.cuantos++
	end

	function golpear(daño = 10)
		this.vida -= daño
	end

	get muerto -> this.vida <= 0
	set brillo(valor) this.alpha = valor / 100 end
end

switch curStage do
case 'stage', 'spooky' then
	print('semana 1 o 2')
default
	print('otra')
end

try
	cargarAlgo()
catch e
	print(e)
finally
	print('siempre')
end
```

Las clases pueden extender a otra del script o a una del juego. `is(objeto, Clase)` dice si es de esa clase.

Sus métodos también se llaman con `.` o con `:` (`jefe.golpear(5)`), y se pueden pasar como cualquier función: `FlxG.signals.postUpdate.add(this.actualizar)`.

## Modcharts y charts (`.luajxx`)

Usa [FunkinModchart](https://github.com/TheoDevelops/FunkinModchart): valen todos sus modificadores. Se escribe suelto en el script, sin esperar a que estén las flechas:

```lua
ease {8, 4, 'quadOut', 1, 'drunk'}                     -- en el beat 8, "drunk" llega a 1 en 4 beats
ease {16, 2, 'expoOut', 1, 'reverse', player = 1}      -- 0 es el oponente y 1 el jugador
set {32, 0, 'drunk', 0.5, 'tipsy'}                     -- de golpe, y varios juntos
add {32, 1, 'linear', 360, 'confusionOffset'}          -- lo suma al valor que tiene
func {40, () -> cameraFlash('game', 'FFFFFF', 1)}
func {40, 8, beat -> camHUD.angle = math.sin(beat) * 5} -- en cada cuadro durante 8 beats
reset {64, 2, 'quadOut'}                               -- todo vuelve a como estaba
```

También están `mod('drunk')` (el valor que tiene ahora), `mod('drunk', 0.5)` (lo cambia ya), `alias {'drunk', 'borracho'}` y `playfield()` (otro grupo de flechas, se usa con `field = 1`).

`chart()` devuelve las notas de la canción, y `chart('archivo.sm', 'Hard')` las de un archivo (los que lee [Moonchart](https://github.com/MaybeMaru/moonchart): `.osu`, `.sm`, `.ssc`, `.qua` y los `.json` de Psych): `{bpm, speed, notes}`, y cada nota tiene `time`, `beat`, `lane`, `length`, `player` y `type`.

En los `.luaj` y `.luajx` también se pueden usar los modcharts, con las funciones de cada engine (`startModchart`, `easeModifier`...).

## 3D

En los engines que tienen [FoxLite](https://github.com/dwdvIl/foxlite) (Flux Engine, Flux Slice Engine y su versión del juego base) un mundo en 3D se arma así:

```lua
local mundo, casa

function onCreate()
	mundo = escena3D {fondo = '182848', camara = {0, 3, 9, mira = {0, 1, 0}}}  -- queda atrás de los personajes
	mundo:luz {'sol', angulo = {-50, 30}, sombra = true}
	mundo:piso {ancho = 30, largo = 30, imagen = 'pasto', repetir = 8}         -- images/pasto.png
	casa = mundo:modelo {'casa', 4, 0, -2, escala = 2}                         -- models/casa.glb (o .gltf, .obj)
	mundo:cubo {-4, 0.5, 0, color = 'FF4040'}
	mundo:sprite {'gf', 0, 0, -4, alto = 3}                                    -- un personaje, adentro del mundo
	mundo:texto {'¡Hola!', 0, 4, -4, color = 'FFFF40'}
end

function onUpdate(elapsed)
	casa.angleY += 30 * elapsed
end

function onBeatHit()
	if curBeat == 32 then mundo:camara {z = 4, mira = casa, tiempo = 1, ease = 'quadOut'} end
end
```

**Lo que se crea** (en la escena o en un grupo): `cubo`, `piso`, `pared`, `esfera` (o `pelota`), `cilindro`, `cono`, `dona`, `capsula`, `modelo`, `sprite`, `texto`, `luz` (`'sol'`, `'foco'`, `'reflector'` o `'area'`) y `grupo` (lo que se crea en él se mueve con él).

**Las opciones**, en el orden que sea: los números sueltos son `x`, `y`, `z`, y además `ancho`, `alto`, `largo`, `tamaño`, `color`, `imagen`, `repetir`, `angulo` (un número, o `{x, y, z}`), `escala`, `visible`, `animacion`, `nombre` (para usarlo desde otro script) y, en las luces, `fuerza` y `sombra`. En `escena3D`: `fondo` (un color o una imagen panorámica), `ambiente`, `niebla = {color, desde, hasta}`, `camara`, `ancho` y `alto` (con cuántos píxeles se dibuja), y `delante = true` para que quede adelante de todo. Una opción mal escrita da un error.

**Cada cosa** tiene `x`, `y`, `z`, `angleX`, `angleY`, `angleZ`, `visible`, `color`, `imagen` y `escala`, y:

```lua
casa:mover({x = 3, angleY = 90}, 1, 'quadOut')   -- un tween
casa:animar('Abrir', {loop = false})             -- las animaciones del modelo; casa:animaciones() dice cuáles hay
casa:mirar(pelota)
letrero.texto = 'Chau'
casa:quitar()
```

**Física**: con `masa` o `rebote` se cae y choca. Con `masa = 0` queda fijo, y los demás chocan con él.

```lua
local pelota = mundo:pelota {0, 6, 0, masa = 1, rebote = 0.8}
pelota:empujar(0, 5, 0)
pelota:velocidad(2)                              -- vx, vy, vz (lo que no se pone queda como estaba)
pelota:alChocar(otro -> print(otro or 'el piso'))
mundo:gravedad(20, 0)                            -- cuánto cae todo, y la altura del piso (false: sin piso)
```

**Sin escena**, un personaje o cualquier sprite se gira en 3D con perspectiva:

```lua
local giro = girar3D(bf, {angulo = {0, 40}, sombra = 0.5})
giro:mover({angleY = 360}, 2)
```

Todo tiene también su nombre en inglés (`scene3D`, `world:floor {width = 30}`, `ball:push(0, 5)`, `turn3D`), y las funciones 3D del engine (`make3DCube`, `set3DColor`...) devuelven y reciben estos mismos objetos. Hay un ejemplo completo en [`ejemplos/mundo3d.luaj`](ejemplos/mundo3d.luaj).

## Módulos

`require('utiles')` busca `utiles.luajx`, `.luaj`, `.lua`, `.luau`, `.luauc` y `.tss` al lado del script, en `scripts/` y en la carpeta del mod. Lo que devuelve el archivo con `return` es el módulo. Los `.lua` se leen con la sintaxis de Lua de siempre.

Los de otros lenguajes (`.luau`, `.tss`, `.flux`, `.hxs`...) funcionan si el engine los tiene. Si no devuelven nada se usan sus funciones: `require('viejo.tss').sumar(1, 2)`.

`loadfile`, `dofile` e `importScript` buscan los archivos igual.

## Errores

Salen en la pantalla y en español (en inglés si la computadora no está en español), con el archivo y la línea:

```
mods/MiMod/scripts/algo.luaj:12: la función 'setPropery' no existe (¿quisiste decir 'setProperty'?)
```

Un bucle que no termina se corta a los 10 segundos, en vez de colgar el juego. Los scripts no pueden abrir archivos de afuera de la carpeta del juego ni ejecutar programas.

## Lo que se agregó a la biblioteca de Lua

- `math.clamp`, `lerp`, `round`, `sign`, `map`
- `table.find`, `contains`, `clear`, `clone`, `map`, `filter`, `shuffle`, `random`
- `string.split`, `trim`, `startsWith`, `endsWith`, `contains`
- Lo de Lua 5.1 y LuaJIT que usan los scripts de Psych: `unpack`, `loadstring`, `setfenv`, `bit`, `table.getn`, `math.pow`...

## Ponerlo en otro engine

LuaJ se compila adentro del juego con hxcpp (Windows, Linux, Mac, Android...), no hace falta ninguna DLL.

```
haxelib git luaj https://github.com/darnellpsych-funkin/luaj
```

En `Project.xml`: `<haxelib name="luaj" />`. En el código:

```haxe
import luaj.LuaJ;

LuaJ.onError = (script, mensaje) -> trace(mensaje);
LuaJ.fileFinder = (script, nombre) -> FileSystem.exists('mods/$nombre') ? 'mods/$nombre' : null; // require

var script = new LuaJ('mods/algo.luaj', File.getContent('mods/algo.luaj'));
script.contexts.push(() -> PlayState.instance);  // sus campos se usan directo
script.shortcuts.set('bf', 'boyfriend');
script.set('curBeat', 0);
script.execute();
script.call('onCreate');

// en cada cuadro (mueve esperar, cada...)
script.update(elapsed);
script.call('onUpdate', [elapsed]);

// cuando pasa algo
script.signal('beat', curBeat);                  // para esperarBeat y hastaBeat
script.call('onBeatHit');

script.destroy();
```

Todo lo que se puede cambiar (cómo se buscan las clases, los archivos, los mensajes, otros lenguajes para `require`) está explicado en [`src/luaj/LuaJ.hx`](src/luaj/LuaJ.hx). Las escenas 3D usan las funciones que devuelve `LuaJ.function3D(nombre)`: las de Flux están en [`Flux3D.hx`](https://github.com/darnellpsych-funkin/FNF-FluxEngine/blob/main/source/flux/foxlite/Flux3D.hx). Para un engine con las funciones de Lua de Psych, mira cómo lo hace Flux Engine en [`FluxLuaJPsych.hx`](https://github.com/darnellpsych-funkin/FNF-FluxEngine/blob/main/source/flux/scripting/FluxLuaJPsych.hx).

En HTML5 la VM va en un archivo aparte: `herramientas/web.sh` crea `luaj_web.js` (hace falta Emscripten) y la página lo tiene que cargar antes que el juego.

## Probarlo sin el juego

```
make luaj
./luaj script.luajx
./luaj -e "print(`2 + 2 = {2 + 2}`)"
```

Las pruebas: `./luaj pruebas/sintaxis.luaj` (y las demás de `pruebas/`), y las de la librería de Haxe con `cd pruebas/haxe && haxe build.hxml && ./out/PruebaHaxe`.

`ljprelude.lua` y `haxe/preludio.lua` van adentro del programa: después de cambiarlos hay que correr `./luaj herramientas/incrustar.lua`.

## Créditos

- [Lua](https://www.lua.org), de Roberto Ierusalimschy, Waldemar Celes y Luiz Henrique de Figueiredo (PUC-Rio). LuaJ es un fork de [su repositorio](https://github.com/lua/lua) (ver [`LUA.md`](LUA.md)). Lo que cambia en sus archivos está marcado con `LuaJ`.
- El 3D es de [FoxLite](https://github.com/dwdvIl/foxlite), de dwdvIl (con ayuda de Kuru-Bot).
- Ideas de la sintaxis: [Luau](https://luau.org), Haxe y JavaScript. Los modcharts se escriben como los de [Mirin Template](https://github.com/XeroOl/notitg-mirin).
- El código de LuaJ está hecho con IA (Claude).

Licencia MIT, igual que Lua ([`LICENSE`](LICENSE)).
