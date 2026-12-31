import backend.Song;
import states.LoadingState;
import backend.Mods;
import backend.Difficulty;
import backend.Highscore;
import Reflect;
D = buildTarget == 'android' ? '/storage/emulated/0/.PSliceEngine/' : '/home/claude/oyun/';
F = D + 'cmd.txt';
n = 0; fc = 0; ft = 0; LOG = '';
function log(t) { LOG += t + '\n'; File.saveContent(D + 't.log', LOG); }
function val(v) {
	if (v == 'true') return true;
	if (v == 'false') return false;
	if (v.indexOf(',') >= 0) return v;
	var k = Std.parseFloat(v);
	return Math.isNaN(k) ? v : k;
}
function onUpdate(e) {
	try { step(e); } catch (err:Dynamic) { log('HATA ' + err); }
}
function step(e) {
	fc += 1; ft += e; n += 1;
	if (n % 5 != 0 || !FileSystem.exists(F)) return;
	var t = File.getContent(F);
	FileSystem.deleteFile(F);
	log('CMD ' + t);
	var song = null; var diff = 2; var story = false; var list = null; var seen = false;
	for (q in t.split('\n')[0].split('|')) {
		var i = q.indexOf('=');
		var k = q.substr(0, i);
		var v = val(q.substr(i + 1));
		if (k == 'bot') game.cpuControlled = v;
		else if (k == 'health') game.health = v;
		else if (k == 'practice') game.practiceMode = v;
		else if (k == 'fps') { log('FPS ' + (fc / ft) + ' step ' + game.curStep + ' health ' + game.health + ' zoom ' + FlxG.camera.zoom + '/' + game.defaultCamZoom + ' cam ' + game.camFollow.x + ',' + game.camFollow.y + ' members ' + game.members.length + ' pos ' + Conductor.songPosition + ' dad ' + game.dad.x + ',' + game.dad.y + ' ' + game.dad.getAnimationName() + ' bf ' + game.boyfriend.x + ',' + game.boyfriend.y + ' ' + game.boyfriend.getAnimationName()); fc = 0; ft = 0; }
		else if (k == 'time') { game.clearNotesBefore(v); game.setSongTime(v); }
		else if (k == 'step') { var ms = v * Conductor.stepCrochet; game.clearNotesBefore(ms); game.setSongTime(ms); }
		else if (k == 'mech') { var s = FlxG.save.data.modSettings; if (s != null && s.exists('Indie Cross')) s.get('Indie Cross').set('mechanics', v); else log('no settings'); }
		else if (k.indexOf('set.') == 0) Reflect.setProperty(ClientPrefs.data, k.substr(4), v);
		else if (k == 'end') game.endSong();
		else if (k == 'pause') { game.paused = true; FlxG.sound.music.pause(); game.vocals.pause(); }
		else if (k == 'notes') { var q = 0; for (nn in game.notes.members) if (nn != null && nn.mustPress && q < 8) { q += 1; log(nn.noteType + ' IGN ' + nn.ignoreNote + ' BLK ' + nn.blockHit + ' CAN ' + nn.canBeHit + ' LATE ' + nn.tooLate + ' GOOD ' + nn.wasGoodHit + ' T ' + nn.strumTime + ' miss ' + nn.missed + ' spawned ' + nn.spawned + ' ehm ' + nn.earlyHitMult + ' d' + nn.noteData + ' sus ' + nn.isSustainNote + ' w ' + nn.width + ' h ' + nn.height + ' fw ' + nn.frameWidth + ' sc ' + nn.scale.x + ' offX ' + nn.offsetX + ' x ' + nn.x + ' off ' + nn.offset.x + ' org ' + nn.origin.x + ' strum ' + game.playerStrums.members[nn.noteData].x + ' w ' + game.playerStrums.members[nn.noteData].width); } }
		else if (k == 'song') song = v;
		else if (k == 'diff') diff = Std.int(v);
		else if (k == 'story') story = v;
		else if (k == 'seen') seen = v;
		else if (k == 'list') list = v.split(',');
	}
	if (song == null) return;
	Mods.currentModDirectory = 'Indie Cross';
	Difficulty.resetList();
	PlayState.isStoryMode = story;
	PlayState.storyDifficulty = diff;
	PlayState.storyWeek = 0;
	PlayState.storyPlaylist = list != null ? list : [song];
	PlayState.seenCutscene = !story || seen;
	log('load ' + Highscore.formatSong(song, diff));
	Song.loadFromJson(Highscore.formatSong(song, diff), song);
	game.paused = true;
	FlxG.sound.music.volume = 0;
	LoadingState.loadAndSwitchState(new PlayState());
}
function onPause() { return Function_Stop; }
function onDestroy() {}
