package psychlua;

#if HSCRIPT_ALLOWED
import crowplexus.hscript.Expr;
import crowplexus.hscript.Tools;

using StringTools;

/** Haxe kaynak kodunu HScript'in anlayacağı hale getirir. Oyunun geri kalanına bağlı değildir. **/
class SourceText
{
	// ---------------------------------------------------------------- metin

	static final MODIFIERS:EReg = ~/\b(?:(?:public|private|override|static|inline|extern|dynamic)\s+)+(?=(?:function|var|final)\b)/g;
	static final NEW_GENERIC:EReg = ~/\bnew\s+([A-Za-z_][A-Za-z0-9_.]*)\s*<[^()=;{}]*>\s*\(/g;
	static final PLAIN_CAST:EReg = ~/\b(?:cast|untyped)\s+(?=[A-Za-z_\[])/g;
	static final KEY_VALUE:EReg = ~/\bfor\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*=>\s*([A-Za-z_][A-Za-z0-9_]*)\s+in\b/g;
	static final IS_TYPE:EReg = ~/([A-Za-z_][A-Za-z0-9_.?]*)\s+is\s+([A-Z][A-Za-z0-9_.]*)/g;
	static final CATCH_ALL:EReg = ~/\bcatch\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)/g;

	/** `for (a => b in liste)` döngüsünün iki adını tek adda taşır, `prepare` geri açar. **/
	static inline var PAIR:String = '__pair__';

	/**
	 * Oyunun kaynak kodundan kopyalanan fonksiyonlar çalışsın diye HScript'in tanımadığı yazımları düzeltir:
	 * `override public function` -> `function`, `new Array<Int>()` -> `new Array()`,
	 * `cast x` -> `x`, `x is FlxSprite` -> `Std.isOfType(x, FlxSprite)`, `'skor: $score'` -> `'skor: ' + score`.
	 * Satır sayısı değişmez, böylece hata mesajlarındaki satır numaraları doğru kalır.
	 */
	public static function convert(code:String):String
	{
		if (code == null)
			return '';
		if (code.charCodeAt(0) == 0xFEFF)
			code = code.substr(1); // Not Defteri'nin dosya başına koyduğu görünmez işaret

		var out:StringBuf = new StringBuf();
		var plain:Int = 0; // henüz yazılmamış normal kodun başlangıcı
		var i:Int = 0;
		while (i < code.length)
		{
			var c:Int = code.charCodeAt(i);
			var end:Int = -1;
			if (c == '/'.code && code.charCodeAt(i + 1) == '/'.code)
			{
				end = code.indexOf('\n', i);
				if (end == -1)
					end = code.length;
			}
			else if (c == '/'.code && code.charCodeAt(i + 1) == '*'.code)
			{
				end = code.indexOf('*/', i + 2);
				end = end == -1 ? code.length : end + 2;
			}
			else if (c == '"'.code || c == "'".code)
				end = stringEnd(code, i);

			if (end == -1)
			{
				i++;
				continue;
			}

			out.add(convertPlain(code.substring(plain, i)));
			var part:String = code.substring(i, end);
			out.add(c == "'".code ? interpolate(part) : part);
			i = plain = end;
		}
		out.add(convertPlain(code.substring(plain)));
		return out.toString();
	}

	static function convertPlain(code:String):String
	{
		code = MODIFIERS.replace(code, '');
		code = NEW_GENERIC.replace(code, "new $1(");
		code = PLAIN_CAST.replace(code, '');
		code = KEY_VALUE.replace(code, "for (__pair__$1__pair__$2 in");
		code = IS_TYPE.replace(code, "Std.isOfType($1, $2)");
		return CATCH_ALL.replace(code, "catch ($1:Dynamic)");
	}

	/** Metnin kapanış tırnağından sonraki konumu verir; `'${...}'` içindeki tırnakları atlar. **/
	public static function stringEnd(code:String, start:Int):Int
	{
		var quote:Int = code.charCodeAt(start);
		var i:Int = start + 1;
		while (i < code.length)
		{
			var c:Int = code.charCodeAt(i);
			if (c == '\\'.code)
				i += 2;
			else if (c == quote)
				return i + 1;
			else if (quote == "'".code && c == "$".code && code.charCodeAt(i + 1) == "$".code)
				i += 2;
			else if (quote == "'".code && c == "$".code && code.charCodeAt(i + 1) == '{'.code)
				i = braceEnd(code, i + 1);
			else
				i++;
		}
		return code.length;
	}

	/** `{` ile başlayan bölümün kapanışından sonraki konum. **/
	static function braceEnd(code:String, start:Int):Int
	{
		var depth:Int = 0;
		var i:Int = start;
		while (i < code.length)
		{
			var c:Int = code.charCodeAt(i);
			if (c == '"'.code || c == "'".code)
			{
				i = stringEnd(code, i);
				continue;
			}
			i++;
			if (c == '{'.code)
				depth++;
			else if (c == '}'.code)
			{
				depth--;
				if (depth == 0)
					return i;
			}
		}
		return code.length;
	}

	/** `'a $b ${c}'` -> `('a ' + b + ' ' + (c))` **/
	static function interpolate(text:String):String
	{
		if (text.indexOf("$") == -1)
			return text;

		var parts:Array<String> = ["''"];
		var plain:StringBuf = new StringBuf();
		var last:Int = text.length - 1;
		var i:Int = 1;

		function flush():Void
		{
			var value:String = plain.toString();
			if (value.length > 0)
				parts.push("'" + value + "'");
			plain = new StringBuf();
		}

		while (i < last)
		{
			var c:Int = text.charCodeAt(i);
			var next:Int = i + 1 < last ? text.charCodeAt(i + 1) : 0;
			if (c == '\\'.code)
			{
				plain.add(text.substr(i, 2));
				i += 2;
			}
			else if (c == "$".code && next == "$".code)
			{
				plain.add("$");
				i += 2;
			}
			else if (c == "$".code && next == '{'.code)
			{
				var end:Int = braceEnd(text, i + 1);
				flush();
				parts.push('(' + convert(text.substring(i + 2, end - 1)) + ')');
				i = end;
			}
			else if (c == "$".code && isIdentifier(next, true))
			{
				var end:Int = i + 1;
				while (end < last && isIdentifier(text.charCodeAt(end), false))
					end++;
				flush();
				parts.push(text.substring(i + 1, end));
				i = end;
			}
			else
			{
				plain.add(text.charAt(i));
				i++;
			}
		}
		flush();
		return '(' + parts.join(' + ') + ')';
	}

	static function isIdentifier(c:Int, first:Bool):Bool
	{
		if ((c >= 'a'.code && c <= 'z'.code) || (c >= 'A'.code && c <= 'Z'.code) || c == '_'.code)
			return true;
		return !first && c >= '0'.code && c <= '9'.code;
	}

	// ---------------------------------------------------------------- ifade ağacı

	/** Varsayılan parametreleri, `cast(x, Tip)`, `case a | b:` ve `for (a => b in c)` yazımlarını HScript'e uygun hale getirir. **/
	public static function prepare(e:Expr):Void
	{
		if (e == null)
			return;

		Tools.iter(e, prepare);
		switch (e.e)
		{
			case EFunction(args, body, _, _):
				addDefaults(args, body);
			case ECall(target, params):
				if (params.length > 0 && isIdent(target, 'cast'))
					e.e = EParent(params[0]);
			case ESwitch(_, cases, _):
				for (entry in cases)
				{
					var values:Array<Expr> = [];
					for (value in entry.values)
						splitOr(value, values);
					entry.values = values;
				}
			case EFor(name, list, body):
				var names:Array<String> = name.split(PAIR);
				if (names.length == 3)
				{
					var pair:Expr = make(EIdent(name), body);
					var block:Array<Expr> = [
						make(EVar(names[1], null, make(EField(pair, 'key', false), body), false), body),
						make(EVar(names[2], null, make(EField(pair, 'value', false), body), false), body),
						make(body.e, body)
					];
					e.e = EFor(name, make(ECall(make(EIdent('pairs'), list), [list]), list), make(EBlock(block), body));
				}
			default:
		}
	}

	static function addDefaults(args:Array<Argument>, body:Expr):Void
	{
		var block:Array<Expr> = [];
		for (arg in args)
		{
			if (arg.value == null)
				continue;
			arg.opt = true;
			var missing:Expr = make(EBinop('==', make(EIdent(arg.name), body), make(EIdent('null'), body)), body);
			var assign:Expr = make(EBinop('=', make(EIdent(arg.name), body), arg.value), body);
			block.push(make(EIf(missing, assign), body));
		}
		if (block.length > 0)
		{
			block.push(make(body.e, body));
			body.e = EBlock(block);
		}
	}

	static function splitOr(e:Expr, into:Array<Expr>):Void
	{
		switch (e.e)
		{
			case EBinop('|', left, right):
				splitOr(left, into);
				splitOr(right, into);
			default:
				into.push(e);
		}
	}

	static function isIdent(e:Expr, name:String):Bool
	{
		return switch (e.e)
		{
			case EIdent(id): id == name;
			default: false;
		}
	}

	/** Aynı satır bilgisini taşıyan yeni bir ifade. **/
	public static function make(def:ExprDef, at:Expr):Expr
	{
		return {
			e: def,
			pmin: at.pmin,
			pmax: at.pmax,
			origin: at.origin,
			line: at.line
		};
	}
}
#end
