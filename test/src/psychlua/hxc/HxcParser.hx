package psychlua.hxc;

#if HSCRIPT_ALLOWED
import crowplexus.hscript.Expr;
import crowplexus.hscript.Parser;
import crowplexus.hscript.Tools;
import psychlua.SourceText;

using StringTools;

typedef HxcFunction =
{
	var name:String;
	var args:Array<Argument>;
	var body:Expr;
	var isStatic:Bool;
}

typedef HxcField =
{
	var name:String;
	var value:Null<Expr>;
	var isStatic:Bool;
}

typedef HxcClassData =
{
	var name:String;
	var parent:Null<String>;
	var fields:Array<HxcField>;
	var functions:Map<String, HxcFunction>;
	var file:HxcFile;
}

typedef HxcFile =
{
	var path:String;

	/** Kısa ad => tam ad. **/
	var imports:Map<String, String>;

	/** `enum` tanımları, dosya yüklenirken bir kez çalıştırılır. **/
	var enums:Array<Expr>;

	var classes:Array<HxcClassData>;
}

/**
	V-Slice'ın `.hxc` dosyalarını okur. HScript sınıf tanımını bilmediği için dosya önce parçalarına ayrılır,
	sınıfın içi ise sıradan bir script gibi okunur.
**/
class HxcParser
{
	static final WORD:EReg = ~/[A-Za-z_][A-Za-z0-9_]*/;
	static final ACCESSOR:EReg = ~/\bvar(\s+[A-Za-z_][A-Za-z0-9_]*)\s*\(\s*(?:get|default|null|never|dynamic)\s*,\s*(?:set|null|never|dynamic|default)\s*\)/g;
	static final STATIC:EReg = ~/\bstatic\b((?:\s+(?:public|private|inline|override|final))*)\s+(?:(?:var|final|function)\s+)?([A-Za-z_][A-Za-z0-9_]*)/;

	public static function parse(code:String, path:String, defines:Array<String>):HxcFile
	{
		var file:HxcFile = {
			path: path,
			imports: new Map<String, String>(),
			enums: [],
			classes: []
		};
		if (code == null)
			return file;
		if (code.charCodeAt(0) == 0xFEFF)
			code = code.substr(1);
		code = code.replace('\r\n', '\n');
		var clean:String = blank(code); // yorumlar ve metinler boşlukla dolu, yerler aynı

		var i:Int = 0;
		while (i < clean.length)
		{
			if (!WORD.matchSub(clean, i))
				break;
			var at:Int = WORD.matchedPos().pos;
			var word:String = WORD.matched(0);
			i = at + word.length;
			// #if, @:meta gibi satırlar
			var before:String = at > 0 ? clean.charAt(at - 1) : '';
			if (before == '#' || before == '@' || before == ':')
			{
				if (before == '#' && word != 'if' && word != 'elseif')
					continue;
				i = lineEnd(clean, i);
				continue;
			}
			switch (word)
			{
				case 'package', 'using':
					i = after(clean, ';', i);
				case 'import':
					var end:Int = after(clean, ';', i);
					addImport(file.imports, clean.substring(i, end - 1));
					i = end;
				case 'typedef', 'interface', 'abstract':
					i = skipDefinition(clean, i);
				case 'enum':
					var open:Int = clean.indexOf('{', i);
					var end:Int = closing(clean, open);
					var head:String = clean.substring(i, open).trim();
					if (head.startsWith('abstract'))
					{
						// değerleri olan enum: sabit alanlı bir sınıf gibi
						var name:String = word2(head.substr(8));
						var body:String = code.substring(open + 1, end - 1);
						var data:HxcClassData = readClass(name, null, body, lines(code, open + 1), file, defines);
						for (field in data.fields)
							field.isStatic = true;
						file.classes.push(data);
					}
					else
					{
						var text:String = SourceText.convert(code.substring(at, end));
						file.enums.push(read(text, lines(code, at), path, defines));
					}
					i = end;
				case 'class':
					var open:Int = clean.indexOf('{', i);
					if (open == -1)
						throw '$path: sınıf eksik';
					var head:String = clean.substring(i, open);
					var end:Int = closing(clean, open);
					var parent:String = null;
					var found:EReg = ~/\bextends\s+([A-Za-z0-9_.]+)/;
					if (found.match(head))
					{
						parent = found.matched(1);
						if (parent.indexOf('.') != -1)
						{
							addImport(file.imports, parent);
							parent = parent.split('.').pop();
						}
					}
					file.classes.push(readClass(word2(head), parent, code.substring(open + 1, end - 1), lines(code, open + 1), file, defines));
					i = end;
				default:
			}
		}
		return file;
	}

	static function readClass(name:String, parent:String, body:String, line:Int, file:HxcFile, defines:Array<String>):HxcClassData
	{
		var data:HxcClassData = {
			name: name,
			parent: parent,
			fields: [],
			functions: new Map<String, HxcFunction>(),
			file: file
		};
		var statics:Array<String> = [];
		var clean:String = blank(body);
		var at:Int = 0;
		while (STATIC.matchSub(clean, at))
		{
			statics.push(STATIC.matched(2));
			var pos = STATIC.matchedPos();
			at = pos.pos + pos.len;
		}

		body = ACCESSOR.replace(body, "var$1");
		var tree:Expr = read(SourceText.convert(body), line, file.path, defines);
		var list:Array<Expr> = switch (tree.e)
		{
			case EBlock(items): items;
			default: [tree];
		}
		for (item in list)
		{
			while (true)
			{
				switch (item.e)
				{
					case EMeta(_, _, inner), EParent(inner):
						item = inner;
						continue;
					default:
				}
				break;
			}
			switch (item.e)
			{
				case EVar(field, _, value, _):
					data.fields.push({name: field, value: value, isStatic: statics.contains(field)});
				case EFunction(args, inner, func, _):
					if (func != null)
						data.functions.set(func, {
							name: func,
							args: args,
							body: inner,
							isStatic: statics.contains(func)
						});
				default:
			}
		}
		return data;
	}

	static function read(code:String, line:Int, path:String, defines:Array<String>):Expr
	{
		var parser:Parser = new Parser();
		parser.allowTypes = true;
		parser.allowJSON = true;
		parser.allowMetadata = true;
		for (name in defines)
			parser.preprocesorValues.set(name, true);
		// hata satırı dosyadakiyle aynı olsun
		var start:StringBuf = new StringBuf();
		for (i in 1...line)
			start.add('\n');
		var tree:Expr = parser.parseString(start.toString() + code, path);
		SourceText.prepare(tree);
		return tree;
	}

	// ---------------- metin yardımcıları

	/** Yorumları ve tırnak içini boşluğa çevirir, konumları bozmaz. **/
	public static function blank(code:String):String
	{
		var out:StringBuf = new StringBuf();
		var i:Int = 0;
		var length:Int = code.length;
		while (i < length)
		{
			var c:Int = StringTools.fastCodeAt(code, i);
			var end:Int = i;
			if (c == '/'.code && code.charCodeAt(i + 1) == '/'.code)
			{
				end = code.indexOf('\n', i);
				if (end == -1)
					end = length;
			}
			else if (c == '/'.code && code.charCodeAt(i + 1) == '*'.code)
			{
				end = code.indexOf('*/', i + 2);
				end = end == -1 ? length : end + 2;
			}
			else if (c == '"'.code || c == "'".code)
				end = SourceText.stringEnd(code, i);

			if (end == i)
			{
				out.addChar(c);
				i++;
				continue;
			}
			while (i < end)
			{
				out.addChar(StringTools.fastCodeAt(code, i) == '\n'.code ? '\n'.code : ' '.code);
				i++;
			}
		}
		return out.toString();
	}

	static function addImport(imports:Map<String, String>, text:String):Void
	{
		text = text.trim();
		var parts:Array<String> = ~/\s+(?:as|in)\s+/.split(text);
		var full:String = parts[0].trim();
		var name:String = parts.length > 1 ? parts[1].trim() : full.split('.').pop();
		if (name != '*')
			imports.set(name, full);
	}

	static function word2(text:String):String
	{
		return WORD.match(text) ? WORD.matched(0) : '';
	}

	static function lineEnd(code:String, from:Int):Int
	{
		var end:Int = code.indexOf('\n', from);
		return end == -1 ? code.length : end;
	}

	static function after(code:String, what:String, from:Int):Int
	{
		var end:Int = code.indexOf(what, from);
		return end == -1 ? code.length : end + what.length;
	}

	static function skipDefinition(code:String, from:Int):Int
	{
		var open:Int = code.indexOf('{', from);
		var semi:Int = code.indexOf(';', from);
		if (open == -1 || (semi != -1 && semi < open))
			return semi == -1 ? code.length : semi + 1;
		return closing(code, open);
	}

	/** Verilen `{` işaretinin kapanışından sonraki yer. **/
	static function closing(code:String, open:Int):Int
	{
		var depth:Int = 0;
		for (i in open...code.length)
		{
			var c:Int = StringTools.fastCodeAt(code, i);
			if (c == '{'.code)
				depth++;
			else if (c == '}'.code && --depth == 0)
				return i + 1;
		}
		return code.length;
	}

	static function lines(code:String, end:Int):Int
	{
		var count:Int = 1;
		for (i in 0...end)
			if (StringTools.fastCodeAt(code, i) == '\n'.code)
				count++;
		return count;
	}
}
#end
