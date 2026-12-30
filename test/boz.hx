var frame = 0; var started = false; var wait = 0.0; var shot = 0; var time = 0.0; var list = [];
var S = SCENARIO;
FlxG.autoPause = false; ClientPrefs.data.autoPause = false; ClientPrefs.data.shaders = true;
var F = Type.resolveClass('flixel.addons.display.FlxRuntimeShader');
var dalga = '#pragma header\nuniform float uTime;\nvoid main() { vec2 uv = openfl_TextureCoordv; uv.x += sin(uv.y * 25.0 + uTime * 4.0) * 0.03; gl_FragColor = flixel_texture2D(bitmap, uv); }';
var cizgi = '#pragma header\nvoid main() { vec2 uv = openfl_TextureCoordv; vec2 p = 12.0 / openfl_TextureSize.xy; vec4 c = flixel_texture2D(bitmap, uv); float a = 0.0; for (int i = 0; i < 16; i++) { float k = float(i) * 0.3927; a = max(a, flixel_texture2D(bitmap, uv + vec2(cos(k), sin(k)) * p).a); } gl_FragColor = mix(vec4(0.0, 1.0, 1.0, 1.0) * a, c, c.a); }';
var renk = '#pragma header\nvoid main() { vec2 uv = openfl_TextureCoordv; vec4 c = flixel_texture2D(bitmap, uv); gl_FragColor = vec4(mix(c.rgb, vec3(uv.x, uv.y, 0.5) * c.a, 0.7), c.a); }';
var codes = [dalga, cizgi, renk];
var agir = '#pragma header\nuniform float uTime;\nvoid main() { vec2 uv = openfl_TextureCoordv; vec4 c = vec4(0.0); for (int i = 0; i < 40; i++) { float k = float(i) * 0.157; float r = 0.0002 * float(i); c += flixel_texture2D(bitmap, uv + vec2(cos(k), sin(k)) * r); } c /= 40.0; float b = step(0.98, uv.x) + step(uv.x, 0.02) + step(0.97, uv.y) + step(uv.y, 0.03); gl_FragColor = c + vec4(0.0, 0.6, 0.0, 0.0) * min(b, 1.0); }';
var Timer = Type.resolveClass('haxe.Timer'); var n = 0; var t0 = 0.0; var ph = 0;
FlxG.updateFramerate = 1000; FlxG.drawFramerate = 1000;
function game_bmp() { var b = Reflect.field(PlayState.instance.camGame.flashSprite, '__cacheBitmapData'); return b == null ? 'yok' : b.width + 'x' + b.height + ' x=' + PlayState.instance.camGame.flashSprite.x; }
FlxG.signals.postUpdate.add(function() {
	frame++; time += FlxG.elapsed;
	if (frame == 100 && S.w > 0) FlxG.resizeWindow(S.w, S.h);
	if (frame < 400) return;
	for (s in list) s.setFloat('uTime', time);
	if (shot == 3) { n++; if (Timer.stamp() - t0 > 6) { trace('TEST HIZ ' + (Math.round((Timer.stamp() - t0) / n * 10000) / 10) + ' ms bitmap ' + (game_bmp())); t0 = Timer.stamp(); n = 0; ph++; if (ph == S.ph) { trace('SHOT2'); shot = 4; wait = 2; } } return; }
	if (shot == 4 && wait <= 0) { shot = 5; trace('TEST END'); }
	if (wait > 0) { wait -= FlxG.elapsed; return; }
	var game = PlayState.instance;
	if (!started) {
		started = true;
		FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
		WeekData.reloadWeekFiles(false);
		Mods.currentModDirectory = 'vslice-deneme';
		PlayState.isStoryMode = false; PlayState.storyWeek = 0;
		Difficulty.list = ['Easy', 'Normal', 'Hard']; PlayState.storyDifficulty = 2;
		Song.loadFromJson('vbopeebo-hard', 'vbopeebo');
		PlayState.SONG.stage = 'stage'; PlayState.SONG.player2 = 'dad'; PlayState.SONG.player1 = 'eski'; PlayState.SONG.gfVersion = 'vdad';
		LoadingState.loadAndSwitchState(new PlayState());
		wait = 1; return;
	}
	if (!Std.isOfType(FlxG.state, PlayState) || game == null) return;
	if (!game.startedCountdown) { game.startCountdown(); return; }
	game.cpuControlled = true;
	if (game.startingSong || Conductor.songPosition < 1500) return;
	game.camHUD.visible = false;
	game.isCameraOnForcedPos = true; game.camFollow.setPosition(S.lua ? 1000 : 700, 350); game.camGame.snapToTarget(); game.camGame.zoom = 0.6; game.defaultCamZoom = 0.6;
	game.dad.setPosition(-50, 0); game.gf.setPosition(S.lua ? -900 : 450, 0); game.boyfriend.setPosition(850, 500);
	if (shot == 0) { game.boyfriend.playAnim('hey', true);
		shot = 1; wait = 1.5; game.camGame.angle = S.a;
		if (S.cam) { game.camGame.filters = [Type.createInstance(Type.resolveClass('openfl.filters.ShaderFilter'), [Type.createInstance(F, [agir, null])])]; }
		for (c in [game.dad, game.boyfriend, game.gf]) { var s = Type.createInstance(F, [codes[S.sh], null]); if (!(S.lua && c == game.boyfriend)) c.shader = s; if (S.sh == 0) list.push(s); }
	} else if (shot == 1) { shot = 2; trace('SHOT'); wait = 2; for (c in [game.dad, game.boyfriend, game.gf]) trace('TEST ' + c.curCharacter + ' new=' + c.isNewAtlas + ' old=' + c.isAnimateAtlas); }
	else if (shot == 2) { shot = 3; t0 = Timer.stamp(); n = 0; FlxG.drawFramerate = 1000; FlxG.updateFramerate = 1000; }
});
