function haxe_json(x) { return Type.resolveClass('haxe.format.JsonPrinter').print(x, null, null); }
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
ClientPrefs.data.strumBackground = 0.6;
ClientPrefs.data.subtitles = true;
var clock = Type.createInstance(Type.resolveClass('haxe.Timer'), [60000]);
clock.run = function() {
	trace('TEST clock frame=' + frame + ' state=' + Type.getClassName(Type.getClass(FlxG.state)) + ' game=' + (PlayState.instance != null ? PlayState.instance.members.length + ' paused ' + PlayState.instance.paused : '-') + ' ticks=' + FlxG.game.ticks + ' lost=' + FlxG.game._lostFocus + ' autoPause=' + FlxG.autoPause + ' pos=' + Conductor.songPosition);
};
var step = 0;
try {
	var V = Type.resolveClass('backend.VSliceMods');
	var a = Reflect.callMethod(V, Reflect.field(V, 'timed'), [5, [['a','b','c']]]);
	trace('PROBE timed ' + a + ' json ' + haxe_json(a) + ' len ' + a.length + ' 1 ' + a[1] + ' type ' + Type.typeof(a[1]));
	var J = Type.resolveClass('haxe.format.JsonParser');
	var J2 = Type.resolveClass('haxe.format.JsonPrinter');
	var src = [{t: 100, e: 'SetTargetBopSpeed', v: {target: 'dad', rate: 2}}, {t: 50, e: 'FocusCamera', v: 1}, {t: 70, e: 'SetHealthIcon', v: {char: 1, id: 'gf', scale: 1.4}}];
	var r = Reflect.callMethod(V, Reflect.field(V, 'convertEvents'), [src, 'vbopeebo', 'stage', 100, 1]);
	trace('PROBE conv ' + r + ' json ' + haxe_json({song: {events: r}}));
	var one = Reflect.callMethod(V, Reflect.field(V, 'convertEvents'), [[src[0]], 'vbopeebo', 'stage', 100, 1]);
	trace('PROBE one ' + one + ' json ' + haxe_json(one));
} catch (e) { trace('PROBE HATA ' + e); }
var dead = -1;
var went = false;
var cutscene = 0;
var deaths = [];
var wait = 0;
var songs = SONGS;
function info(c, n) {
	trace('TEST char ' + n + ' ' + c.curCharacter + ' new=' + c.isNewAtlas + ' missing=' + c.missingCharacter + ' pos=' + c.x + ',' + c.y + ' size=' + c.width + 'x' + c.height + ' off=' + c.offset.x + ',' + c.offset.y + ' anims=' + c.animationsArray.length + ' cur=' + c.getAnimationName());
}
function play(name, diff) {
	FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
	WeekData.reloadWeekFiles(false);
	Mods.currentModDirectory = name == 'spaghetti' ? 'V-Slice' : 'vslice-deneme';
	cutscene = 0;
	PlayState.isStoryMode = false;
	PlayState.storyWeek = 0;
	Difficulty.list = ['Easy', 'Normal', 'Hard'];
	PlayState.storyDifficulty = 2;
	if (songs[Std.int(step / 2)] != null && songs[Std.int(step / 2)][2] == 1) { Mods.currentModDirectory = ''; Mods.getGlobalMods().splice(0, 99); }
	Song.loadFromJson(name + diff, name);
	var ev = Song.getChart('events', name);
	trace('TEST events ' + Paths.json(name + '/events') + ' ' + (ev == null ? 'null' : ev.events.length + ' ' + ev.format + ' ' + ev.events[0] + ' len ' + ev.events[0].length + ' ' + haxe_json(ev.events[1])) + ' mod ' + Mods.currentModDirectory);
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
	if (inSong && game != null && !game.startedCountdown && cutscene >= 0) { cutscene += FlxG.elapsed; if (cutscene > 14) { cutscene = -1; trace('SHOT cutscene'); } }
	if (wait > 0) { wait -= FlxG.elapsed; return; }
	if (step < songs.length * 2) {
		if (step % 2 == 0) {
			step++;
			wait = 3;
			play(songs[Std.int(step / 2)][0], songs[Std.int(step / 2)][1]);
		} else if (inSong && !game.startingSong && Conductor.songPosition > (PlayState.SONG.stage == 'sserafim' ? 21000 : 7000)) {
			info(game.boyfriend, 'bf'); info(game.dad, 'dad'); if (game.gf != null) info(game.gf, 'gf');
			trace('TEST mid ' + game.dad.getMidpoint().x + ',' + game.dad.getMidpoint().y + ' ' + game.gf.getMidpoint().x + ',' + game.gf.getMidpoint().y + ' atlas ' + game.dad.isAnimateAtlas + ' frame ' + game.dad.frameWidth + 'x' + game.dad.frameHeight);
			trace('TEST icon ' + game.iconP2.getCharacter() + ' ' + game.iconP2.baseScale + ' gfevery ' + (game.gf != null ? game.gf.danceEveryNumBeats : 0) + ' events left ' + game.eventNotes.length + ' hud ' + game.camHUD.visible + ' bridge ' + (Type.resolveClass('psychlua.hxc.HxcBridge').instance != null));
			trace('TEST vocals ' + game.vocals.length + ' ' + game.opponentVocals.length + ' inst ' + FlxG.sound.music.length + ' misses ' + game.songMisses + ' objects ' + FlxG.state.members.length + ' zoom ' + game.defaultCamZoom + ' cam ' + game.camFollow.x + ',' + game.camFollow.y);
			trace('SHOT song' + Std.int(step / 2));
			step++;
			wait = 4;
		} else if (inSong && !game.cpuControlled) game.cpuControlled = true;
	} else if (step == songs.length * 2) {
		if (dead < 0) { dead = 0; wait = 1; }
		if (dead < deaths.length * 2) {
			if (dead % 2 == 0) { play(deaths[Std.int(dead / 2)][0], deaths[Std.int(dead / 2)][1]); dead++; wait = 3; }
			else if (inSong && !game.startingSong && Conductor.songPosition > 1500) {
				if (FlxG.state.subState == null) { game.cpuControlled = false; game.practiceMode = false; game.health = -1; wait = 1.2; }
				else {
					var over = Type.resolveClass('substates.GameOverSubstate').instance;
					if (over != null) info(over.boyfriend, 'dead');
					trace('SHOT death' + Std.int(dead / 2)); dead++; wait = 4;
				}
			} else if (inSong) game.cpuControlled = true;
			return;
		}
		step++; wait = 8; PlayState.isStoryMode = true; WeekData.reloadWeekFiles(true);
		Type.resolveClass('mikolka.vslice.ui.StoryMenuState').curWeek = WeekData.weeksList.indexOf('vweek');
		trace('TEST weeks ' + WeekData.weeksList.filter(function(w) return w.indexOf('v') == 0));
		FlxG.switchState(new StoryMenuState());
	} else if (step == songs.length * 2 + 1) {
		if (!went) { went = true; FlxG.state.changeWeek(99); wait = 3; return; }
		trace('SHOT story'); step++; wait = 4;
	} else if (step == songs.length * 2 + 2) {
		step++; wait = 9; PlayState.isStoryMode = false; WeekData.reloadWeekFiles(false);
		trace('TEST free ' + WeekData.weeksList.filter(function(w) return w.indexOf('v') == 0));
		FlxG.switchState(Type.createInstance(Type.resolveClass('mikolka.vslice.freeplay.FreeplayState'), []));
	} else if (step == songs.length * 2 + 3) { 
		var free = Type.resolveClass('mikolka.vslice.freeplay.FreeplayState').instance;
		if (free == null) free = FlxG.state.subState;
		if (free != null) { trace('TEST capsules ' + [for (c in free.grpCapsules.members) c.songText != null ? c.songText.text : '?'].join(' | ')); free.changeSelection(free.grpCapsules.members.length - 4); }
		step++; wait = 3;
	} else if (step == songs.length * 2 + 4) { trace('SHOT freeplay'); step++; wait = 4;
	} else if (step == songs.length * 2 + 5) { trace('TEST END'); step++; }
});
