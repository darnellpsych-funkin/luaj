import luaj.LuaJ;
import luaj.LuaJTable;

/** Prueba luaj.LuaJ: los objetos de Haxe desde el script y las funciones del script desde Haxe. */
class PruebaHaxe
{
	static var bien:Int = 0;
	static var mal:Int = 0;
	static var errores:Array<String> = [];
	static var textos:Array<String> = [];
	static var modulos:Map<String, String> = [];

	static function decir(texto:String):Void
		#if sys Sys.println(texto) #else js.Syntax.code('console.log({0})', texto) #end;

	static function igual(a:Dynamic, b:Dynamic, que:String):Void
	{
		if (a == b || Std.string(a) == Std.string(b))
			bien++;
		else
		{
			mal++;
			decir('MAL $que: salió "$a" y tenía que ser "$b"');
		}
	}

	static function tiene(texto:String, parte:String, que:String):Void
	{
		if (texto != null && texto.indexOf(parte) >= 0)
			bien++;
		else
		{
			mal++;
			decir('MAL $que: salió "$texto" y tenía que decir "$parte"');
		}
	}

	static function script(code:String, name:String = 'prueba.luajx', run:Bool = true):LuaJ
	{
		errores = [];
		textos = [];
		var s:LuaJ = new LuaJ(name, code);
		s.contexts.push(() -> Juego.instance);
		s.shortcuts.set('bf', 'boyfriend');
		if (run)
			s.execute();
		return s;
	}

	static function main():Void
	{
		LuaJ.onPrint = (s, t) -> textos.push(t);
		LuaJ.onError = (s, e) -> errores.push(e);
		LuaJ.onWarning = (s, e) -> textos.push('AVISO ' + e);
		LuaJ.importer = function(name:String):Dynamic {
			return switch (name)
			{
				case 'Sprite' | 'juego.Sprite': (Sprite : Dynamic);
				case 'Lado': (Lado : Dynamic);
				case 'Tween': (Tween : Dynamic);
				case 'FlxTween': (Mueve : Dynamic);
				default: LuaJ.resolveType(name);
			}
		};
		LuaJ.fileFinder = (s, name) -> modulos.exists(name) ? name : null;
		LuaJ.fileReader = path -> modulos.get(path);
		Juego.instance = new Juego();

		basico();
		objetos();
		funciones();
		tareas();
		fallas();
		clases();
		otros();
		tresD();
		memoria();

		decir('PruebaHaxe: $bien bien, $mal mal (LuaJ ${LuaJ.version()})');
		#if sys Sys.exit(mal == 0 ? 0 : 1); #end
	}

	static function basico():Void
	{
		var s = script("
			x = 5
			nombre = `Hola {x}`
			function suma(a, b = 10) return a + b end
			function varios() return 1, 2 end
			function lista() return {1, 2, 3} end
			function tabla() return {a = 1, b = {c = 'd'}} end
			print('hola', x, nil, true, 2.5)
			return 'fin'
		");
		igual(errores.length, 0, 'sin errores ' + errores);
		igual(s.returnValue, 'fin', 'return');
		igual(textos[0], 'hola  5  nil  true  2.5', 'print');
		igual(s.get('x'), 5, 'get');
		igual(s.get('nombre'), 'Hola 5', 'texto');
		igual(s.call('suma', [1, 2]), 3, 'call');
		igual(s.call('suma', [1]), 11, 'valor por defecto');
		igual(s.call('varios'), 1, 'varios');
		igual((s.call('lista') : Array<Dynamic>).length, 3, 'lista');
		igual(s.call('tabla').b.c, 'd', 'tabla');
		igual(s.exists('suma'), true, 'exists');
		igual(s.exists('nada'), false, 'exists nada');
		igual(s.call('nada'), null, 'call nada');
		s.set('y', [1, 2]);
		s.set('acentos', 'ñandú ¿qué?');
		s.runCode("z = #y + y[2]; a2 = acentos .. '!' ; largo = utf8.len(acentos)");
		igual(s.get('z'), 4, 'lista de Haxe');
		igual(s.get('a2'), 'ñandú ¿qué?!', 'acentos');
		igual(s.get('largo'), 11, 'acentos (largo)');
		igual(s.get('0'), null, 'nil');
		igual(Type.typeof(s.call('suma', [1.5, 1])).getName(), 'TFloat', 'decimal');
		igual(Type.typeof(s.call('suma', [1, 1])).getName(), 'TInt', 'entero');
		s.runCode('color = 0xFFFF0000');
		igual(s.get('color'), 0xFFFF0000, 'color');
		s.destroy();
		igual(s.call('suma', [1, 2]), null, 'después de destroy');
		s.set('x', 1);
		igual(s.get('x'), null, 'get después de destroy');
	}

	static function objetos():Void
	{
		var j = Juego.instance;
		var s = script("
			bf.alpha = 0.5
			bf.x += 10
			bf:jugar('hey', true)
			boyfriend.jugar('dot')
			local f = bf.jugar
			f('suelta')
			f(bf, 'con self')
			vida = health
			game.health = 2
			nuevo = Sprite(3, 4)
			nuevo.nombre = 'hecho en lua'
			agregar(nuevo)
			otro = new Sprite(5, 6)
			tercero = Sprite.new(7, 8)
			igual1 = nuevo == otro
			igual2 = sprites[1] == nuevo
			cantidad = #sprites
			suma = 0
			for i, spr in sprites do suma += spr.x * i end
			for k, v in opciones do suma += v end
			for i in 0...#lista do suma += lista[i + 1] end
			texto = 'spr: ' .. nuevo
			lado = Lado.IZQUIERDA
			esIzq = lado == Lado.IZQUIERDA
			lado2 = Lado.OTRO(5)
			estatica = Sprite.cuantos
			Sprite.cuantos = 100
			opciones.uno = 11
			uno = opciones.uno
			lista[1] = 50
			lista[4] = 4
			table.insert(lista, 5)
			ultima = lista[#lista]
			prop = nuevo.doble
			nuevo.doble = 50
			nada = bf.noexiste
			con = anonimo.a + anonimo.b.c
			anonimo.nueva = 3
			lista:push(9)
			copia = [[x]]
			mapa = opciones:get('uno')
		");
		igual(errores.length, 0, 'objetos sin errores ' + errores);
		igual(j.boyfriend.alpha, 0.5, 'bf.alpha');
		igual(j.boyfriend.x, 110, 'bf.x +=');
		igual(j.boyfriend.jugadas.join(','), 'hey true,dot false,suelta false,con self false', 'métodos');
		igual(s.get('vida'), 1, 'health');
		igual(j.health, 2, 'game.health');
		igual(j.sprites.length, 1, 'agregar');
		igual(j.sprites[0].nombre, 'hecho en lua', 'nombre');
		igual(s.get('otro').x, 5, 'new');
		igual(s.get('tercero').y, 8, '.new');
		igual(s.get('igual1'), false, '== distinto');
		igual(s.get('igual2'), true, '== igual');
		igual(s.get('cantidad'), 1, '#');
		igual(s.get('suma'), 3 + 1 + 2 + 10 + 20 + 30, 'for');
		igual(s.get('texto'), 'spr: Sprite(hecho en lua)', '..');
		igual(s.get('esIzq'), true, 'enum');
		igual(Type.enumParameters(s.get('lado2'))[0], 5, 'enum con parámetros');
		igual(s.get('estatica') >= 3, true, 'static');
		igual(Sprite.cuantos, 100, 'static =');
		igual(s.get('uno'), 11, 'map');
		igual(j.lista.join(','), '50,20,30,4,5,9', 'lista');
		igual(s.get('ultima'), 5, 'última');
		igual(s.get('prop'), 6, 'get');
		igual(j.sprites[0].x, 25, 'set');
		igual(s.get('nada'), null, 'campo que no existe');
		igual(s.get('con'), 3, 'anónimo');
		igual(j.anonimo.nueva, 3, 'anónimo =');
		igual(s.get('mapa'), 11, 'map:get');
		s.runCode("health = 50 health = 60 local health = 5 paused = nil");
		igual(j.health, 2, 'no cambia la del juego');
		igual(textos.length, 1, 'avisa una vez ' + textos);
		tiene(textos[0], 'game.health', 'aviso');
		igual(s.get('health'), 60, 'variable del script');
		s.destroy();
	}

	static function funciones():Void
	{
		var j = Juego.instance;
		var s = script("
			local n = 0
			Tween.tween(bf, {x = 300, y: 5}, 1, {ease: Tween.lineal, onComplete: function(t) n += 1 termino = t.nombre .. n end})
			local function f() return 'f' end
			Tween.guardada = f
			misma = Tween.guardada == f
			function usar(cb) return cb(2, 3) end
			j2 = usar((a, b) -> a * b)
			ordenar = {3, 1, 2}
			table.sort(ordenar, (a, b) -> a > b)
			orden = table.concat(ordenar, ',')
		");
		igual(errores.length, 0, 'funciones sin errores ' + errores);
		igual(j.boyfriend.x, 300, 'tween');
		igual(s.get('termino'), 'tween1', 'onComplete');
		Tween.repetir();
		igual(s.get('termino'), 'tween2', 'onComplete otra vez');
		igual(Reflect.callMethod(null, Tween.guardada, []), 'f', 'función guardada');
		igual(s.get('misma'), true, 'la misma función');
		igual(s.call('usar', [(a:Int, b:Int) -> a + b]), 5, 'función de Haxe');
		igual(s.get('j2'), 6, 'flecha');
		igual(s.get('orden'), '3,2,1', 'sort');
		s.destroy();
		Tween.repetir(); // no hace nada
		igual(errores.length, 0, 'después de destroy');
	}

	static function tareas():Void
	{
		var s = script("
			s = ''
			function onCreate() s ..= 'a' esperar(0.5) s ..= 'b' hastaBeat(4) s ..= 'c' end
			function devolver() esperar(1) return 5 end
			cada(0.25, -> s ..= '.', 2)
			esperar(0.1)
			s ..= 'x'
		");
		s.call('onCreate');
		igual(s.get('s'), 'a', 'antes');
		for (i in 0...4) s.update(0.1);
		igual(s.get('s'), 'ax.', 'cada');
		for (i in 0...4) s.update(0.1);
		igual(s.get('s'), 'ax.b.', 'esperar');
		s.signal('beat', 3);
		igual(s.get('s'), 'ax.b.', 'beat 3');
		s.signal('beat', 4);
		igual(s.get('s'), 'ax.b.c', 'beat 4');
		igual(s.call('devolver'), null, 'la que espera no devuelve');
		igual(errores.length, 0, 'tareas sin errores ' + errores);
		s.destroy();

		// on() y off()
		s = script("
			r = ''
			function onBeatHit(b) r ..= 'f' .. b end
			local g = on('beatHit', b -> r ..= 'g' .. b)
			on('onBeatHit', function(b) r ..= 'h' .. b return 'h' end)
			on('goodNoteHit', (a, b) -> r ..= a + b)
			function quitar() off('beatHit', g) end
			function quitarTodas() off('beatHit') end
			on('onUpdate', -> error('mal', 0))
		");
		igual(s.call('onBeatHit', [1]), 'h', 'on devuelve');
		igual(s.get('r'), 'f1g1h1', 'on');
		s.call('quitar'); s.call('onBeatHit', [2]);
		igual(s.get('r'), 'f1g1h1f2h2', 'off');
		s.call('quitarTodas'); s.call('onBeatHit', [3]); s.call('goodNoteHit', [4, 5]);
		igual(s.get('r'), 'f1g1h1f2h2f39', 'off todas');
		igual(s.exists('goodNoteHit'), true, 'exists con on'); igual(s.exists('onCreate'), false, 'exists sin on');
		igual(errores.length, 0, 'on sin errores ' + errores);
		s.call('onUpdate', [0.1]); igual(errores[0], 'mal', 'error en on');
		s.destroy();

		// se cierra desde adentro
		var c:LuaJ = null;
		c = new LuaJ('cerrar.luaj', "function f() cerrar() return x end x = 5");
		c.set('cerrar', () -> c.destroy());
		c.execute();
		c.call('f');
		igual(c.destroyed, true, 'cerrar desde adentro');
	}

	static function fallas():Void
	{
		var s = script("local x =\n\n = 5");
		igual(errores.length, 1, 'error al compilar');
		tiene(errores[0], 'prueba.luajx:3: algo está mal escrito', 'mensaje al compilar');
		s.destroy();
		s = script("
function a() noexiste() end
function b() bf:nada() end
function c() bf.x = {} .. 1 end
function d() Tween.falla() end
function e()
	try Tween.falla() catch m texto = m end
end
function f() error({}) end
function g() while true do end end
function h() esperar(0.1) d() end
function i() local l = lista l[99] = 1 end
function j() bf() end
function k() for a in bf do end end
function l() Sprite.nada() end
function m() agregra(1) end
");
		igual(errores.length, 0, 'compila ' + errores);
		s.call('a'); tiene(errores[0], "prueba.luajx:2: la función 'noexiste' no existe", 'función');
		s.call('b'); tiene(errores[1], 'prueba.luajx:3: el método "nada" no existe en Sprite', 'método');
		s.call('c'); tiene(errores[2], 'prueba.luajx:4: no se puede unir una tabla con un texto', 'unir');
		s.call('d'); tiene(errores[3], 'prueba.luajx:5: explotó', 'error de Haxe');
		s.call('e'); tiene(s.get('texto'), 'explotó', 'try'); igual(errores.length, 4, 'el try lo atrapa');
		s.call('f'); igual(errores.length, 5, 'error con una tabla');
		LuaJ.timeout = 0.5;
		s.destroy();
		s = script("function g() while true do end end function i() local l = lista l[99] = 1 end function j() bf() end
function k() for a in bf do end end
function l() Sprite.nada() end
function h() esperar(0.1) Tween.falla() end
function m() usra() end function usar() end function esperra() end
function n() local t = {} t.x.y = 1 end");
		LuaJ.timeout = 10;
		var t = haxe.Timer.stamp();
		s.call('g'); tiene(errores[0], 'el script tardó demasiado', 'bucle infinito');
		igual(haxe.Timer.stamp() - t < 3, true, 'tiempo');
		s.call('i'); tiene(errores[1], 'la posición 99 no está en la lista', 'posición');
		s.call('j'); tiene(errores[2], 'no se puede llamar como una función', 'llamar objeto');
		s.call('k'); tiene(errores[3], 'no se puede recorrer con for Sprite', 'recorrer');
		s.call('l'); tiene(errores[4], "la función 'nada' no existe", 'función de clase');
		s.call('h'); igual(errores.length, 5, 'esperando');
		s.update(0.2); tiene(errores[5], 'explotó', 'error en una tarea');
		s.call('m'); tiene(errores[6], "¿quisiste decir 'usar'?", 'parecida');
		s.call('n'); tiene(errores[7], "no se puede leer ni cambiar un campo del campo 'x', porque es nil", 'campo nil');
		igual(s.call('noexiste'), null, 'sigue andando');
		s.destroy();
	}

	static function clases():Void
	{
		var j = Juego.instance;
		j.sprites = [];
		var s = script("
			class Estrella extends Sprite
				brillo = 1
				alpha = 0.25
				function new(x, y)
					super(x, y)
					self.nombre = 'estrella'
					self.brillo = 5
				end
				function mover(dx) self.x += dx return self end
				function jugar(a) return 'antes ' .. a .. super.jugar(a) end
			end
			e = Estrella(10, 20)
			e:mover(5)
			agregar(e)
			dentro = sprites[1].nombre
			brillo = e.brillo
			juega = e:jugar('z')
			xx, yy = e.x, e.y
			class Dato
				v = 1
				function new(v) self.v = v end
			end
			datos:push(Dato(7))
			dato = datos[1]
			vuelve = dato.v
			esDato = is(dato, Dato)
			import juego.Sprite as S2
			mismo = S2 == Sprite
		");
		igual(errores.length, 0, 'clases sin errores ' + errores);
		igual(j.sprites.length, 1, 'agregar una estrella');
		igual(Std.isOfType(j.sprites[0], Sprite), true, 'es un Sprite');
		igual(j.sprites[0].x, 15, 'mover');
		igual(s.get('dentro'), 'estrella', 'nombre');
		igual(s.get('brillo'), 5, 'campo de Lua');
		igual(j.sprites[0].alpha, 0.25, 'campo de la clase que es del Sprite');
		s.runCode("class Doble extends Estrella function jugar(a) return '2' .. super.jugar(a) end function otro() return super.toString() end end
			local d = Doble(1, 2) j2 = d:jugar('q') t2 = d:otro() x2 = d.x t3 = tostring(d)");
		igual(s.get('j2'), '2antes qnada', 'super de super'); igual(s.get('t2'), 'Sprite(estrella)', 'super.toString');
		igual(s.get('x2'), 1, 'x heredada'); igual(s.get('t3'), 'Sprite(estrella)', 'tostring');
		igual(s.get('juega'), 'antes znada', 'super.metodo');
		igual(s.get('xx'), 15, 'x'); igual(s.get('yy'), 20, 'y');
		igual(s.get('vuelve'), 7, 'objeto de Lua guardado en Haxe');
		igual(s.get('esDato'), true, 'is');
		igual(s.get('mismo'), true, 'import');
		igual(Std.isOfType(j.datos[0], LuaJTable), true, 'LuaJTable');
		igual((j.datos[0] : LuaJTable).get('v'), 7, 'LuaJTable.get');

		// los métodos se llaman con ':' o con '.', y se pueden pasar como una función
		j.datos = [];
		s.runCode("
			class Luz extends Sprite
				veces = 0
				function prender(n = 1) this.veces += n this.x = this.veces return this end
				function listo(t) this.prender(10) visto = t end
				function todo() this.prender() this.prender() return this.jugar('w') end
			end
			luz = Luz(0, 0)
			luz.prender(2).prender()
			luzTodo = luz.todo()
			luzX = luz.x
			datos.push(luz.listo)
			datos.push(luz.listo)
		");
		igual(errores.length, 0, 'métodos con un punto ' + errores);
		igual(s.get('luzTodo'), 'nada', 'método de Haxe con this.'); igual(s.get('luzX'), 5, 'this.metodo()');
		igual(j.datos[0] == j.datos[1], true, 'el mismo método');
		j.datos[0]('algo');
		igual(s.get('visto'), 'algo', 'método llamado desde Haxe');
		s.runCode('luzX = luz.x');
		igual(s.get('luzX'), 15, 'método llamado desde Haxe con su objeto');
		// con muchos textos distintos el código usa otras instrucciones
		j.boyfriend.jugadas = [];
		s.runCode([for (i in 0...400) 'v$i = "t$i"'].join('\n') + "
			bf:jugar('muchos')
			bf.jugar('más')
			luz:prender(1)
			luz.prender(1)
			luzX = luz.x
		");
		igual(errores.length, 0, 'muchos textos ' + errores);
		igual(j.boyfriend.jugadas.join(','), 'muchos false,más false', 'métodos con muchos textos');
		igual(s.get('luzX'), 17, 'métodos de una clase con muchos textos');
		s.destroy();
	}

	static function otros():Void
	{
		modulos = [
			'util.luaj' => "local m = {} function m.doble(x) return x * 2 end m.veces = (m.veces ?? 0) + 1 return m",
			'vieja.lua' => "local continue = 1 return {n = continue, t = 10 / 2 .. ''}",
			'mal.luaj' => "return = 5",
			'carpeta/otro.luajx' => "class A end return A",
			'algo.luau' => "???"
		];
		LuaJ.otherModule = (s, path) -> path == 'algo.luau' ? {saludo: (n:String) -> 'hola $n desde luau'} : null;
		var s = script("
			local util = require('util')
			d = util.doble(4)
			mismo = require('util') == util && require('util.luaj') == util
			local v = require 'vieja'
			n = v.n t = v.t
			A = require('carpeta.otro')
			a = tostring(A)
			l = require('algo').saludo('bf')
			local bien, e = pcall(require, 'mal') malo = e
			local bien2, e2 = pcall(require, 'noestá') falta = e2
			abre = io.open('/etc/passwd') abre2 = io.open('../x') peligro = os.execute popen = io.popen
			nombreClase = tostring(Sprite)
		");
		igual(errores.length, 0, 'módulos sin errores ' + errores);
		igual(s.get('d'), 8, 'require');
		igual(s.get('mismo'), true, 'require dos veces');
		igual(s.get('n'), 1, 'un .lua usa la sintaxis de Lua');
		igual(s.get('t'), '5', 'un .lua se comporta como Lua 5.1');
		igual(s.get('a'), 'class A', 'carpeta.archivo');
		igual(s.get('l'), 'hola bf desde luau', 'otro lenguaje');
		tiene(s.get('malo'), 'mal.luaj:1: unexpected symbol', 'error en un módulo');
		tiene(s.get('falta'), 'not found', 'módulo que no está');
		igual(s.get('abre'), null, 'io.open afuera'); igual(s.get('abre2'), null, 'io.open afuera 2');
		igual(s.get('peligro'), null, 'os.execute'); igual(s.get('popen'), null, 'io.popen');
		igual(s.get('nombreClase'), 'Sprite', 'nombre de la clase');
		s.destroy();

		// una clase que extiende a otra no se confunde con ella, y los nombres pueden tener acentos
		s = script("local a = Sprite(1, 2) local señal = Texto(3, 4) x = a.x + señal.x y = `{señal} {Texto}`", 'a.luaj');
		igual(s.get('x'), 4, 'clase y subclase'); igual(s.get('y'), 'Texto Texto', 'subclase');
		s.destroy();

		// los modcharts de .luajxx
		var flechas:Chart = null;
		var listo:Chart = new Chart();
		LuaJ.modchart = _ -> flechas;
		LuaJ.easeOf = nombre -> nombre == 'quadOut' ? listo.facil : null;
		LuaJ.chartReader = (_, archivo, dificultad) -> {bpm: 150, notes: [{time: 100, lane: 2}, {time: 200, lane: 3}], archivo: archivo};
		s = script("
ease {8, 4, 'outQuad', 1, 'drunk', 0.5, 'tipsyX', player = 1}
func {10, () -> do dijo = 'hola' end}
set {1, 1, 'drnk'}
agregado = add('spr')
local c = chart('x.osu') bpm = c.bpm n = #c.notes carril = c.notes[2].lane archivo = c.archivo
", 'a.luajxx', false);
		s.contexts.push(() -> listo);
		s.execute();
		igual(listo.pedidos.length, 0, 'antes de tener flechas');
		igual(s.get('agregado'), 'juego spr', 'la función del juego');
		igual(s.get('bpm'), 150, 'chart()'); igual(s.get('n'), 2, 'chart().notes'); igual(s.get('carril'), 3, 'nota'); igual(s.get('archivo'), 'x.osu', 'archivo');
		flechas = listo;
		s.call('onCreatePost');
		igual(listo.pedidos.join('|'), 'mod drunk|ease drunk 8 4 1 true 1 -1|mod tipsy|ease tipsyX 8 4 0.5 true 1 -1|callback 10', 'modchart');
		igual(errores.length, 1, 'modificador que no existe');
		tiene(errores[0], "a.luajxx:4: no existe el modificador 'drnk' (¿quisiste decir 'drunk'?)", 'su error');
		listo.guardada(null);
		igual(s.get('dijo'), 'hola', 'func');
		s.runCode("reset {20} antes = mod('drunk') mod('drunk', 0.25)");
		igual(listo.pedidos.slice(5).join('|').indexOf('set drunk 20 0 -1 -1') >= 0, true, 'reset');
		igual(listo.pedidos.pop(), 'percent drunk 0.25 -1 -1', 'mod()');
		s.destroy();
		LuaJ.modchart = null;

		// dialectos
		igual(LuaJ.isLuaJ('a/B.LUAJX'), true, 'isLuaJ'); igual(LuaJ.isLuaJ('a.lua'), false, 'isLuaJ lua');
		s = script("x = 1 x += 1", 'a.lua');
		igual(errores.length, 1, 'un .lua no tiene +=');
		s.destroy();
		s = script("switch = 5 class = 3 y = switch + class", 'a.luaj');
		igual(s.get('y'), 8, 'en un .luaj switch es un nombre');
		s.destroy();
		LuaJ.language = 'en';
		s = script("noexiste()");
		tiene(errores[0], "attempt to call a nil value (global 'noexiste')", 'en inglés');
		s.destroy();
		LuaJ.language = 'es';

		// resultados como tablas y varios resultados
		s = new LuaJ('t.luaj', "a, b, c = varios() t = type(datos())");
		s.set('varios', () -> new luaj.LuaJValues([1, 'dos', [3]]));
		s.set('datos', () -> [1, 2]);
		s.execute();
		igual(s.get('a') + s.get('b'), '1dos', 'varios resultados');
		igual(s.get('t'), 'userdata', 'una lista');
		s.destroy();
	}

	/** Las escenas 3D (haxe/escena3d.luajx), con unas funciones 3D de mentira. */
	static function tresD():Void
	{
		var hecho:Array<String> = [];
		var funciones:Map<String, Dynamic> = [
			'make3DScene' => function(tag:String, w:Int, h:Int) {
				hecho.push('escena $tag $w $h');
				var e = new Cosa('escena');
				e.view = new Cosa('camara');
				return e;
			},
			'add3DScene' => function(e:Cosa, front:Bool) hecho.push('agregar ${e.nombre} $front'),
			'set3DSky' => function(e:Cosa, v:String) hecho.push('cielo $v'),
			'make3DCube' => function(tag:String, e:Cosa, w:Float, h:Float, d:Float, paint:Dynamic, repeat:Float) {
				hecho.push('cubo en ${e.nombre} $w $h $d $paint $repeat');
				return new Cosa('cubo');
			},
			'make3DPlane' => function(tag:String, e:Cosa, w:Float, h:Float, paint:Dynamic, repeat:Float, facing:String) {
				hecho.push('plano $w $h $paint $repeat $facing');
				return new Cosa('plano');
			},
			'make3DShape' => function(tag:String, e:Cosa, shape:String, w:Float, h:Null<Float>, paint:Dynamic, repeat:Float, sides:Int) {
				hecho.push('forma $shape $w $paint');
				return new Cosa(shape);
			},
			'make3DGroup' => function(tag:String, e:Cosa) return new Cosa('grupo'),
			'set3DPosition' => function(o:Cosa, ?x:Float, ?y:Float, ?z:Float) {
				if (x != null) o.x = x;
				if (y != null) o.y = y;
				if (z != null) o.z = z;
			},
			'set3DAngle' => function(o:Cosa, ?x:Float, ?y:Float, ?z:Float) hecho.push('girar $x $y $z'),
			'set3DColor' => function(o:Cosa, c:Dynamic) hecho.push('pintar ${o.nombre} $c'),
			'add3DBody' => function(o:Cosa, mass:Float, ?bounce:Float, ?shape:String) {
				hecho.push('cuerpo ${o.nombre} $mass $bounce $shape');
				var cuerpo = new Cosa('cuerpo');
				cuerpo.object = o;
				Juego.cuerpo = cuerpo;
				return cuerpo;
			},
			'tilt3D' => function(tag:String, o:Dynamic) {
				hecho.push('inclinar $o');
				return new Cosa('giro');
			}
		];
		LuaJ.function3D = name -> funciones.get(name);
		var idioma:String = LuaJ.language;
		LuaJ.language = 'en';

		var s = script("
			mundo = escena3D {'mundo', fondo = '101830', ancho = 640, alto = 360, camara = {0, 2, 8, mira = {8, 2, 0}, fov = 60}}
			caja = mundo:cubo {1, 2, 3, color = 'FF0000', tamaño = 2}
			caja.x += 5
			caja.y = caja.y * 2
			caja.color = '00FF00'
			lugar = `{caja.x} {caja.y} {caja.z}`
			camara = `{mundo.camara.z} {mundo.camara.fov} {math.round(mundo.camara.angleY)}`
			mundo:piso {ancho = 30, largo = 20, imagen = 'pasto', repetir = 4}
			mundo:pelota {ancho = 3, color = '0000FF'}
			saludo = caja:saludar('todos')
			local grupo = mundo:grupo()
			grupo:cube {size = 3, image = 'ladrillos', tile = 2}
			mundo.fondo = 'FFFFFF'
			mundo:camara {x = 4, tiempo = 2, ease = 'linear'}
			camarax = mundo.camara.x
			movida = caja:mover({z = 9}, 3)
			cajaz = caja.z
			misma = mundo:cubo() ~= caja and caja == caja
			giro = girar3D('bf', 10, 20)
			girada = `{giro.angleX} {giro.angleY}`
		");
		igual(errores.length, 0, 'sin errores 3D ' + errores);
		igual(hecho.join('|'),
			'escena mundo 640 360|cielo 101830|agregar escena false|cubo en escena 2 2 2 FF0000 1|pintar cubo 00FF00|plano 30 20 pasto 4 y'
			+ '|forma sphere 3 0000FF|cubo en grupo 3 3 3 ladrillos 2|cielo FFFFFF|cubo en escena 1 1 1 null 1|inclinar bf', 'lo que se creó');
		igual(s.get('lugar'), '6 4 3', 'posición');
		igual(s.get('camara'), '8 60 -45', 'cámara');
		igual(s.get('camarax'), 4, 'cámara que se mueve');
		igual(s.get('saludo'), 'cubo saluda a todos', 'método del objeto de adentro');
		igual(s.get('movida'), 'tween 3', 'mover');
		igual(s.get('cajaz'), 9, 'mover (valor)');
		igual(s.get('misma'), true, 'comparar');
		igual(s.get('girada'), '10 20', 'girar3D');
		igual(Std.isOfType(s.get('caja'), Cosa), true, 'al motor le llega el objeto');

		// la física
		hecho.resize(0);
		s = script("
			local world = scene3D {add = false}
			chocado = 'nada'
			local wall = world:cube {mass = 0}
			local ball = world:ball {x = 1, mass = 2, bounce = 0.5, onHit = other -> do chocado = other == wall and 'pared' or tostring(other) end}
			ball:push(1, 2)
			ball:empujar(0, 5, 0)
			piso = ball:grounded()
		");
		igual(errores.length, 0, 'sin errores de física ' + errores);
		igual(hecho.join('|'), 'escena null 1280 720|cubo en escena 1 1 1 null 1|cuerpo cubo 0 null null|forma sphere 1 null|cuerpo sphere 2 0.5 null', 'física');
		igual(Juego.cuerpo.empujes, '1,2,0 0,5,0 ', 'empujar');
		igual(s.get('piso'), true, 'en el piso');
		Juego.cuerpo.onHit(null);
		igual(s.get('chocado'), 'nil', 'choca con el piso');

		// los errores dicen la línea del script
		script("
			local m = escena3D {agregar = false}
			m:cubo {colr = 'FF0000'}
		");
		igual(errores[0], "prueba.luajx:3: 3D option 'colr' not found (did you mean 'color'?)", 'opción que no existe');
		LuaJ.language = 'es';
		script("
			local m = escena3D {agregar = false}
			m:cubo {
				nada = 5}
		");
		tiene(errores[0], "no existe la opción 'nada'", 'opción que no existe (es)');
		LuaJ.function3D = null;
		script("\nescena3D()");
		igual(errores[0], 'prueba.luajx:2: este engine no tiene 3D (falta la función make3DScene)', 'sin 3D');
		LuaJ.language = idioma;
	}

	static function memoria():Void
	{
		var s = script("
			function crear() for i = 1, 20000 do local x = Sprite(i, i) end end
			function campos() for i = 1, 20000 do local f = bf.jugar end end
			function numeros() local s = 0 for i = 1, 1e6 do s += i end return s end
			function metodos() for i = 1, 100000 do bf:nadaMas() end end
			function leer() local s = 0 for i = 1, 100000 do s += bf.x end return s end
		");
		s.call('crear'); s.call('campos'); s.collectGarbage();
		var vivos = 0;
		@:privateAccess for (o in s.objects) vivos++;
		igual(vivos < 200, true, 'se sueltan los objetos ($vivos)');
		var t = haxe.Timer.stamp(); s.call('metodos'); var t2 = haxe.Timer.stamp(); s.call('leer'); var t3 = haxe.Timer.stamp(); s.call('numeros'); var t4 = haxe.Timer.stamp();
		decir('100000 métodos: ${Std.int((t2 - t) * 1000)} ms, 100000 campos: ${Std.int((t3 - t2) * 1000)} ms, 1000000 vueltas: ${Std.int((t4 - t3) * 1000)} ms');
		igual(errores.length, 0, 'memoria sin errores ' + errores);
		s.destroy();
		// muchos scripts a la vez
		var todos = [for (i in 0...50) new LuaJ('s$i.luaj', 'n = $i function f() return n end')];
		var suma = 0;
		for (x in todos) { x.execute(); suma += x.call('f'); }
		igual(suma, 1225, 'muchos scripts');
		for (x in todos) x.destroy();
	}
}

@:keep
class Juego
{
	public static var instance:Juego;
	public static var cuerpo:Cosa;

	public var health:Float = 1;
	public var paused:Bool = false;
	public var boyfriend:Sprite = new Sprite(100, 0);
	public var sprites:Array<Sprite> = [];
	public var lista:Array<Int> = [10, 20, 30];
	public var opciones:Map<String, Int> = ['uno' => 1, 'dos' => 2];
	public var anonimo:Dynamic = {a: 1, b: {c: 2}};
	public var datos:Array<Dynamic> = [];
	public var game(get, never):Juego;

	function get_game():Juego
		return this;

	public function new() {}

	public function agregar(s:Sprite):Void
		sprites.push(s);
}

@:keep
class Sprite
{
	public static var cuantos:Int = 0;

	public var x:Float;
	public var y:Float;
	public var alpha:Float = 1;
	public var nombre:String = 'nada';
	public var jugadas:Array<String> = [];
	public var doble(get, set):Float;

	public function new(x:Float, y:Float)
	{
		this.x = x;
		this.y = y;
		cuantos++;
	}

	public function jugar(anim:String, ?forzar:Bool = false):String
	{
		jugadas.push('$anim $forzar');
		return 'nada';
	}

	public function nadaMas():Void {}

	function get_doble():Float
		return x * 2;

	function set_doble(v:Float):Float
	{
		x = v / 2;
		return v;
	}

	public function toString():String
		return 'Sprite($nombre)';
}

@:keep
class Texto extends Sprite
{
	override public function toString():String
		return 'Texto';
}

/** Algo de una escena 3D: la escena, un cubo, la cámara o la física de un cubo. */
@:keep
class Cosa
{
	public var nombre:String;
	public var x:Float = 0;
	public var y:Float = 0;
	public var z:Float = 0;
	public var angleX:Float = 0;
	public var angleY:Float = 0;
	public var angleZ:Float = 0;
	public var fov:Float = 45;
	public var visible:Bool = true;
	public var view:Cosa;
	public var object:Cosa;
	public var onHit:Dynamic;
	public var grounded:Bool = true;
	public var empujes:String = '';

	public function new(nombre:String)
		this.nombre = nombre;

	public function saludar(a:String):String
		return '$nombre saluda a $a';

	public function push(x:Float, y:Float, z:Float):Void
		empujes += '$x,$y,$z ';
}

/** Como FlxTween. */
@:keep
class Mueve
{
	public static function tween(obj:Dynamic, valores:Dynamic, tiempo:Float, ?opciones:Dynamic):String
	{
		for (campo in Reflect.fields(valores))
			Reflect.setProperty(obj, campo, Reflect.field(valores, campo));
		return 'tween $tiempo';
	}
}

/** Como el Manager de FunkinModchart. */
@:keep
class Chart
{
	public var pedidos:Array<String> = [];
	public var guardada:Dynamic->Void;

	public function new() {}

	public function facil(t:Float):Float
		return t;

	public function add(spr:String):String
		return 'juego $spr';

	public function addModifier(name:String, ?field:Int = -1):Void
		pedidos.push('mod $name');

	public function ease(name:String, beat:Float, length:Float, value:Float = 1, easeFunc:Float->Float, player:Int = -1, field:Int = -1):Void
		pedidos.push('ease $name $beat $length $value ${easeFunc(2) == 2} $player $field');

	public function set(name:String, beat:Float, value:Float, player:Int = -1, field:Int = -1):Void
		pedidos.push('set $name $beat $value $player $field');

	public function setPercent(name:String, value:Float, player:Int = -1, field:Int = -1):Void
		pedidos.push('percent $name $value $player $field');

	public function getPercent(name:String, player:Int = 0, field:Int = 0):Float
		return 0;

	public function callback(beat:Float, fn:Dynamic->Void, field:Int = -1):Void
	{
		guardada = fn;
		pedidos.push('callback $beat');
	}
}

@:keep
enum Lado
{
	IZQUIERDA;
	DERECHA;
	OTRO(n:Int);
}

@:keep
class Tween
{
	public static var guardada:Dynamic;

	static var ultimo:Dynamic;

	public static function lineal(t:Float):Float
		return t;

	public static function tween(obj:Dynamic, valores:Dynamic, tiempo:Float, ?opciones:Dynamic):Void
	{
		for (campo in Reflect.fields(valores))
			Reflect.setProperty(obj, campo, Reflect.field(valores, campo) * opciones.ease(1));
		ultimo = opciones.onComplete;
		repetir();
	}

	public static function repetir():Void
		ultimo({nombre: 'tween'});

	public static function falla():Void
		throw 'explotó';
}
