var frame = 0; var started = false; var wait = 0.0; var step = 0; var n = 0; var t0 = 0.0;
var S = SCENARIO;
FlxG.autoPause = false; ClientPrefs.data.autoPause = false; ClientPrefs.data.shaders = true;
var F = Type.resolveClass('flixel.addons.display.FlxRuntimeShader');
var Timer = Type.resolveClass('haxe.Timer');
var File = Type.resolveClass('sys.io.File');
var Rad = 3.14159265 / 180;
function sendFrame(s, c) {
	var f = c.frame; if (f == null) return;
	if (S.sh == 'dropShadow') s.setFloatArray('uFrame', [f.frame.x, f.frame.y, f.frame.width, f.frame.height]);
	if (S.sh == 'Light_Shader') s.setFloatArray('uFrameBounds', [f.uv.x, f.uv.y, f.uv.width, f.uv.height]);
}
function make(dir, c) {
	var s = Type.createInstance(F, [File.getContent('test_shaders/' + dir + '/' + S.sh + '.frag'), null]);
	// lua'nın yaptığı gibi: atlas karakterin frame'i yok, değer gönderilemiyor
	var f = c.frame;
	if (S.sh != 'dropShadow') { s.setFloat('hue', S.h); s.setFloat('saturation', S.s); s.setFloat('brightness', S.b); s.setFloat('contrast', S.c); }
	if (S.sh == 'dropShadow') {
		if (f != null) s.setFloatArray('uFrame', [f.frame.x, f.frame.y, f.frame.width, f.frame.height]);
		s.setFloatArray('uDir', [0.0, -1.0]); s.setFloatArray('uColor', [1.0, 1.0, 1.0]);
		s.setFloat('uDist', 45); s.setFloat('uStrength', 0.9); s.setFloat('uThreshold', 0.1); s.setFloat('uFalloff', 0.6); s.setFloat('uDarken', 0.35);
	}
	if (S.sh == 'Light_Shader') {
		if (f != null) s.setFloatArray('uFrameBounds', [f.uv.x, f.uv.y, f.uv.width, f.uv.height]);
		s.setFloatArray('dropColor', [1.0, 1.0, 1.0]); s.setFloat('ang', 90 * Rad); s.setFloat('angOffset', f != null ? f.angle * Rad : 0); s.setFloat('dist', 15);
		s.setFloat('str', 1); s.setFloat('thr', 0.1); s.setFloat('lightOpacity', 0.9); s.setFloat('AA_STAGES', 2);
	}
	return s;
}
FlxG.signals.postUpdate.add(function() {
	frame++;
	if (frame < 400) return;
	var game = PlayState.instance;
	if (started && game != null && step > 0) {
		game.isCameraOnForcedPos = true; game.camFollow.setPosition(700, 350); game.camGame.snapToTarget(); game.camGame.zoom = 0.8; game.defaultCamZoom = 0.8; game.camGame.targetOffset.set(0, 0); game.timeTxt.visible = false;
	}
	if (started && game != null && step > 0) for (c in [game.dad, game.boyfriend, game.gf]) {
		c.playAnim('idle', true);
		if (c.isAnimateAtlas) c.atlas.anim.curFrame = 0;
		if (c.shader != null) sendFrame(c.shader, c);
	}
	if (wait > 0) { wait -= FlxG.elapsed; return; }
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
	var chars = [game.dad, game.boyfriend, game.gf];
	if (step == 0) {
		step = 1; wait = 1;
		game.camHUD.visible = false; game.persistentUpdate = false;
		game.dad.setPosition(150, 0); game.gf.setPosition(500, 0); game.boyfriend.setPosition(760, 560);
		for (c in chars) { c.playAnim('idle', true); c.active = false; if (c.newAtlas != null) c.newAtlas.active = false; }
		if (game.boyfriend.isAnimateAtlas) { game.boyfriend.atlas.anim.curFrame = 2; game.boyfriend.atlas.anim.pause(); }
		game.notes.visible = false; game.canPause = false; 
		for (c in chars) c.shader = make('eski', c);
	} else if (step == 1 || step == 4) {
		step++; trace(step == 2 ? 'SHOT' : 'SHOT2'); wait = 2;
		for (c in chars) trace('TEST ' + c.curCharacter + ' kare=' + (c.frame == null ? 'yok' : c.frame.frame.x + ',' + c.frame.frame.y + ' ' + c.frame.frame.width + 'x' + c.frame.frame.height + ' ' + c.frame.name) + ' new=' + c.isNewAtlas + ' old=' + c.isAnimateAtlas);
	} else if (step == 2 || step == 5) {
		step++; FlxG.updateFramerate = 1000; FlxG.drawFramerate = 1000; t0 = Timer.stamp(); n = 0; wait = 0.0;
	} else if (step == 3 || step == 6) {
		n++;
		if (Timer.stamp() - t0 > 5) {
			trace('TEST HIZ ' + (step == 3 ? 'eski' : 'yeni') + ' ' + (Math.round((Timer.stamp() - t0) / n * 10000) / 10) + ' ms');
			step++;
			if (step == 4) { for (c in chars) c.shader = make('yeni', c); wait = 1; }
		}
	} else if (step == 7) { step = 8; for (c in chars) c.shader = null; t0 = Timer.stamp(); n = 0; }
	else if (step == 8) { n++; if (Timer.stamp() - t0 > 4) { trace('TEST HIZ yok ' + (Math.round((Timer.stamp() - t0) / n * 10000) / 10) + ' ms'); trace('TEST END'); step = 9; } }
});
