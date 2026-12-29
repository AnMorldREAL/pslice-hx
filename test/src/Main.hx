import psychlua.hxc.HxcParser;
class Main {
	static function main() {
		var ok = 0, bad = 0;
		for (dir in Sys.args()) walk(dir, p -> {
			try {
				var f = HxcParser.parse(sys.io.File.getContent(p), p, ['hscript', 'desktop']);
				if (f.classes.length == 0) throw 'no class';
				ok++;
				for (c in f.classes) Sys.println('OK ' + p.split('/').pop() + ' ' + c.name + ' < ' + c.parent + ' fields ' + c.fields.length + ' funcs ' + [for (k in c.functions.keys()) k].join(','));
			} catch (e:Dynamic) { bad++; Sys.println('BAD ' + p + ' :: ' + Std.string(e)); }
		});
		Sys.println('SUM ok=$ok bad=$bad');
	}
	static function walk(d:String, f:String->Void) for (n in sys.FileSystem.readDirectory(d)) {
		var p = d + '/' + n;
		if (sys.FileSystem.isDirectory(p)) walk(p, f) else if (StringTools.endsWith(n, '.hxc')) f(p);
	}
}
