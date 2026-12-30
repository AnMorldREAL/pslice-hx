var frame = 0; var started = false; var shot = 0; var wait = 0.0;
var S = SCENARIO;
FlxG.autoPause = false; ClientPrefs.data.autoPause = false; ClientPrefs.data.shaders = true;
var F = Type.resolveClass('flixel.addons.display.FlxRuntimeShader');
var code = '#pragma header\nuniform float uTime;\nvoid main() { vec4 c = flixel_texture2D(bitmap, openfl_TextureCoordv); gl_FragColor = vec4(c.r, c.g * 0.4, c.b, 1.0) * c.a; }';
FlxG.signals.postUpdate.add(function() {
	frame++;
	if (frame % 600 == 0) trace('TEST tick ' + Type.getClassName(Type.getClass(FlxG.state)) + ' pos=' + Conductor.songPosition + (PlayState.instance != null ? ' cd=' + PlayState.instance.startedCountdown + ' start=' + PlayState.instance.startingSong : ''));
	if (frame < 400) return;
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
		PlayState.SONG.stage = S.stage; PlayState.SONG.player2 = S.dad; PlayState.SONG.player1 = S.bf; PlayState.SONG.gfVersion = S.gf;
		Type.resolveClass('backend.StageData').loadDirectory(PlayState.SONG);
		trace('TEST start ' + S.id + ' ' + S.stage);
		LoadingState.loadAndSwitchState(new PlayState());
		wait = 1; return;
	}
	if (!Std.isOfType(FlxG.state, PlayState) || game == null) return;
	if (S.look && shot < 3 && !game.startingSong) { game.isCameraOnForcedPos = true; game.camFollow.setPosition(game.dad.x + 350, game.dad.y + 350); }
	if (!game.startedCountdown) { game.startCountdown(); return; }
	if (shot < 4) game.cpuControlled = true;
	if (game.startingSong) return;
	if (shot == 0 && S.rt && Conductor.songPosition > 500) {
		shot = 1;
		for (c in [game.dad, game.boyfriend]) c.shader = Type.createInstance(F, [code, null]);
		var cam = Type.createInstance(F, [code, null]);
		game.camGame.filters = [Type.createInstance(Type.resolveClass('openfl.filters.ShaderFilter'), [cam])];
		trace('TEST shaders on');
	}
	if (Conductor.songPosition < 3500) return;
	game.isCameraOnForcedPos = true; game.camHUD.visible = false;
	game.camFollow.setPosition(game.dad.x + 200, game.dad.y + 100); game.camGame.snapToTarget(); game.camGame.zoom = 0.6; game.defaultCamZoom = 0.6;
	game.gf.visible = false; game.boyfriend.visible = false;
	game.dad.skipDance = true; 
	if (game.dad.isAnimateAtlas) { game.dad.atlas.anim.curFrame = 2; game.dad.atlas.anim.pause(); }
	if (shot == 0) { shot = 1; game.dad.playAnim('idle', true); wait = 0.3; game.dad.specialAnim = true; }
	else if (shot == 1) { shot = 2; trace('SHOT'); wait = 2; trace('TEST old=' + game.dad.isAnimateAtlas); }
	else if (shot == 2) { shot = 3; trace('TEST flat ' + game.dad.flattenAtlas()); wait = 0.3; }
	else if (shot == 3) { shot = 4; game.dad.newAtlas.animation.curAnim.curFrame = 2; game.dad.animPaused = true; trace('SHOT2'); wait = 2; }
	else if (shot == 4) { shot = 5; trace('TEST END'); }
	game.dad.holdTimer = 0;
});
