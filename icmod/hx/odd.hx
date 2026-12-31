// ================================================================== the goose and the other skeleton
var gooseBg = null;
function onCreate() {
	boot();
	var d = game.dad; var b = game.boyfriend;
	var goose = STAGE == 'gose';
	var z = goose ? 0.75 : 0.9;
	baseZoom = z; game.defaultCamZoom = z; FlxG.camera.zoom = z;
	if (goose) {
		gooseBg = ani('gose/bg', 0, 0);
		an(gooseBg, 'bop', 'BG instance 1', 24, false);
		mid(gooseBg);
		insert(game.members.indexOf(game.gfGroup), gooseBg);
		beat(function(n) { gooseBg.animation.play('bop', true); });
		d.setPosition(100, 100); b.setPosition(770, 290);
		at(112, function() { act(d, 'mlg'); });
	}
	else {
		// the first stage of the game
		for (q in [['stageback', -600, -200, 0.9, 1], ['stagefront', -650, 600, 0.9, 1.1], ['stagecurtains', -500, -300, 1.3, 0.9]]) {
			var w = new FlxSprite(q[1], q[2]);
			w.loadGraphic(Paths.image(q[0], 'week1'));
			w.antialiasing = AA;
			w.scale.set(q[4], q[4]);
			w.updateHitbox();
			w.scrollFactor.set(q[3], q[3]);
			insert(game.members.indexOf(game.gfGroup), w);
		}
		d.setPosition(-20, 315); b.setPosition(770, 450);
	}
	remove(game.boyfriendGroup, true);
	insert(game.members.indexOf(game.dadGroup), game.boyfriendGroup);
	dadPos = [cx_(d) + 150, cy_(d) - 100];
	bfPos = [cx_(b) - 700, cy_(b) - 100];
	prepNotes();
	snapCam((dadPos[0] + bfPos[0]) / 2, (dadPos[1] + bfPos[1]) / 2);
	// the end of the recording is silence
	at(SONGID == 'saness' ? 2764 : (SONGID == 'gose' ? 1695 : 1648), function() { game.endSong(); });
}
function onCreatePost() { buildBar(); }
