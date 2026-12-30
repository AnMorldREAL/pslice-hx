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
	if (shot < 2 && Conductor.songPosition > 5000) {
		shot = 2;
		for (c in [game.dad, game.boyfriend, game.gf]) trace('TEST char ' + c.curCharacter + ' new=' + c.isNewAtlas + ' old=' + c.isAnimateAtlas + ' shader=' + (c.shader != null) + ' missing=' + c.missingCharacter + ' ' + c.x + ',' + c.y + ' ' + c.width + 'x' + c.height + ' ' + c.getAnimationName());
		trace('SHOT'); wait = 2;
	} else if (shot == 2) {
		shot = 3; wait = 3;
		game.triggerEvent('Change Character', 'dad', 'yeni', Conductor.songPosition);
		game.triggerEvent('Change Character', 'gf', 'eski', Conductor.songPosition);
		game.triggerEvent('Change Character', 'bf', 'vbf', Conductor.songPosition);
		trace('TEST changed');
	} else if (shot == 3) {
		shot = 4; wait = 2; game.cpuControlled = false; game.practiceMode = false; game.health = -1; trace('TEST dying');
	} else if (shot == 4) { shot = 5; trace('TEST over sub=' + (game.subState != null)); trace('TEST END'); }
});
