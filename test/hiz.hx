var frame = 0; var started = false; var wait = 0.0; var phase = 0; var n = 0; var t0 = 0.0; var saved = [];
var S = SCENARIO;
FlxG.autoPause = false; ClientPrefs.data.autoPause = false; ClientPrefs.data.shaders = S.on;
FlxG.updateFramerate = 1000; FlxG.drawFramerate = 1000;
var Timer = Type.resolveClass('haxe.Timer');
FlxG.signals.postUpdate.add(function() {
	frame++;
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
		LoadingState.loadAndSwitchState(new PlayState());
		wait = 1; return;
	}
	if (!Std.isOfType(FlxG.state, PlayState) || game == null) return;
	if (!game.startedCountdown) { game.startCountdown(); return; }
	game.cpuControlled = true;
	if (game.startingSong || Conductor.songPosition < 2000) return;
	game.isCameraOnForcedPos = true;
	game.camFollow.setPosition(640 + S.cx, 400 + S.cy); game.camGame.snapToTarget();
	var now = Timer.stamp();
	if (t0 == 0) { FlxG.updateFramerate = 1000; FlxG.drawFramerate = 1000; t0 = now; n = 0; return; }
	n++;
	if (now - t0 > 6) {
		var names = ['hepsi', 'karakter shaderi yok', 'hud da yok'];
		trace('TEST HIZ ' + names[phase] + ' ' + (Math.round((now - t0) / n * 10000) / 10) + ' ms');
		if (phase == 0) { trace('SHOT'); wait = 2; for (c in [game.dad, game.boyfriend, game.gf]) if (c != null) c.shader = null; }
		if (phase == 1) { game.camHUD.visible = false; }
		phase++; t0 = 0;
		if (phase == 3) { trace('TEST END'); phase = 99; }
	}
});
