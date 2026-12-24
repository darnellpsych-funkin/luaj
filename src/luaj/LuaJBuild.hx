package luaj;

#if macro
import haxe.io.Path;
import haxe.macro.Context;
import haxe.macro.Expr;
#end

/**
 * Le agrega a `LuaJNative` el `@:buildXml` que compila la VM dentro del juego.
 *
 * hxcpp necesita la ruta completa de la carpeta de LuaJ (la que tiene `luaj.xml`): se calcula desde
 * donde está este archivo, así funciona igual como librería de haxelib o copiado en un engine.
 */
class LuaJBuild
{
	#if macro
	public static function inject():Array<Field>
	{
		var file:String = Context.resolvePath('luaj/LuaJBuild.hx');
		var dir:String = Path.directory(sys.FileSystem.fullPath(file)); // .../src/luaj
		dir = Path.addTrailingSlash(Path.normalize(Path.join([dir, '..', '..'])));
		var xml:String = "<set name=\"LUAJ_PATH\" value=\"" + dir + "\" />\n<include name=\"$" + "{LUAJ_PATH}luaj.xml\" />";
		Context.getLocalClass().get().meta.add(':buildXml', [macro $v{xml}], Context.currentPos());
		return null;
	}
	#end
}
