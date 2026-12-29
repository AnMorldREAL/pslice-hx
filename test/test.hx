var frame = 0;
var bad = 0;
var Stack = Type.resolveClass('haxe.CallStack');
var Impl = Type.resolveClass('haxe._CallStack.CallStack_Impl_');
Type.resolveClass('openfl.Lib').current.loaderInfo.uncaughtErrorEvents.addEventListener('uncaughtError', function(e) {
	bad++;
	if (bad > 3) return;
	trace('TEST ERROR ' + e.error);
	trace(Impl.toString(Impl.exceptionStack(true)));
}, false, 100);
FlxG.autoPause = false;
ClientPrefs.data.autoPause = false;
var clock = Type.createInstance(Type.resolveClass('haxe.Timer'), [60000]);
clock.run = function() {
	trace('TEST clock frame=' + frame + ' state=' + Type.getClassName(Type.getClass(FlxG.state)) + ' game=' + (PlayState.instance != null ? PlayState.instance.members.length + ' paused ' + PlayState.instance.paused : '-') + ' ticks=' + FlxG.game.ticks + ' lost=' + FlxG.game._lostFocus + ' autoPause=' + FlxG.autoPause + ' pos=' + Conductor.songPosition);
};
var step = 0;
var wait = 0;
var songs = SONGS;
function info(c, n) {
	trace('TEST char ' + n + ' ' + c.curCharacter + ' new=' + c.isNewAtlas + ' missing=' + c.missingCharacter + ' pos=' + c.x + ',' + c.y + ' size=' + c.width + 'x' + c.height + ' off=' + c.offset.x + ',' + c.offset.y + ' anims=' + c.animationsArray.length + ' cur=' + c.getAnimationName());
}
function play(name, diff) {
	FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
	WeekData.reloadWeekFiles(false);
	Mods.currentModDirectory = 'vslice-deneme';
	PlayState.isStoryMode = false;
	PlayState.storyWeek = 0;
	Difficulty.list = ['Easy', 'Normal', 'Hard'];
	PlayState.storyDifficulty = 2;
	Song.loadFromJson(name + diff, name);
	trace('TEST song ' + PlayState.SONG.song + ' ' + PlayState.SONG.player1 + ' ' + PlayState.SONG.player2 + ' ' + PlayState.SONG.stage + ' sections ' + PlayState.SONG.notes.length);
	LoadingState.loadAndSwitchState(new PlayState());
}
FlxG.signals.postUpdate.add(function() {
	frame++;
	if (frame < 200) return;
	var game = PlayState.instance;
	var inSong = Std.isOfType(FlxG.state, PlayState);
	if (frame % 1200 == 0) trace('TEST tick state=' + Type.getClassName(Type.getClass(FlxG.state)) + ' sub=' + (FlxG.state.subState != null) + ' pos=' + Conductor.songPosition + ' step=' + step + (inSong && game != null ? ' countdown=' + game.startedCountdown + ' starting=' + game.startingSong + ' members=' + game.members.length : ''));
	if (wait > 0) { wait -= FlxG.elapsed; return; }
	if (step < songs.length * 2) {
		if (step % 2 == 0) {
			step++;
			wait = 3;
			play(songs[Std.int(step / 2)][0], songs[Std.int(step / 2)][1]);
		} else if (inSong && !game.startingSong && Conductor.songPosition > 7000) {
			info(game.boyfriend, 'bf'); info(game.dad, 'dad'); if (game.gf != null) info(game.gf, 'gf');
			trace('TEST vocals ' + game.vocals.length + ' ' + game.opponentVocals.length + ' inst ' + FlxG.sound.music.length + ' misses ' + game.songMisses + ' objects ' + FlxG.state.members.length + ' zoom ' + game.defaultCamZoom + ' cam ' + game.camFollow.x + ',' + game.camFollow.y);
			trace('SHOT song' + Std.int(step / 2));
			step++;
			wait = 4;
		} else if (inSong && !game.cpuControlled) game.cpuControlled = true;
	} else if (step == songs.length * 2) {
		step++; wait = 8; WeekData.reloadWeekFiles(true);
		trace('TEST weeks ' + WeekData.weeksList.filter(function(w) return w.indexOf('v') == 0));
		FlxG.switchState(new StoryMenuState());
	} else if (step == songs.length * 2 + 1) {
		trace('SHOT story'); step++; wait = 4;
	} else if (step == songs.length * 2 + 2) {
		step++; wait = 9; PlayState.isStoryMode = false; WeekData.reloadWeekFiles(false);
		trace('TEST free ' + WeekData.weeksList.filter(function(w) return w.indexOf('v') == 0));
		FlxG.switchState(Type.createInstance(Type.resolveClass('mikolka.vslice.freeplay.FreeplayState'), []));
	} else if (step == songs.length * 2 + 3) { trace('SHOT freeplay'); step++; wait = 4;
	} else if (step == songs.length * 2 + 4) { trace('TEST END'); step++; }
});
