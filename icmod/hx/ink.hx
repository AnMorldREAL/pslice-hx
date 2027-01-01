// ================================================================== Bendy and the ink machine
var nm = SONGID == 'despair'; var run = SONGID == 'nightmare-run'; var ritual = SONGID == 'ritual'; var demise = SONGID == 'imminent-demise';
var machine = SONGID == 'freaky-machine';
var newReel = SONGID == 'last-reel'; var oldReel = SONGID == 'last-reel-old'; var reel = newReel || oldReel; var sin = SONGID == 'terrible-sin';
var hud = null;

function setBase(z) { baseZoom = z; game.defaultCamZoom = z; FlxG.camera.zoom = z; }
function back(s) { insert(game.members.indexOf(game.gfGroup), s); return s; }
function front(s) { add(s); return s; }
// on the HUD camera, behind the notes and the bar
function under(s) { onHud(s); insert(0, s); return s; }
function dadInFront() { remove(game.boyfriendGroup, true); insert(game.members.indexOf(game.dadGroup), game.boyfriendGroup); }
function layer(key, sc, mult) { var s = pic(key, 0, 0, mult == null ? 1 : mult); mid(s); s.scrollFactor.set(sc, sc); return s; }

function onCreate() {
	angry = nm;
	useAtk = nm || newReel;
	useDg = useAtk || ritual;
	boot();
	if (!mechanics) { useAtk = false; useDg = false; }
	prepareTouch();
	quietStart = true;
	helpSong = 'bendy-pause';
	if (sin) helpKey = 'ui/help-bendy2';
	if (reel) helpKey = 'ui/help-bendy3';
	if (run) helpKey = 'ui/help-bendy4';
	if (run) runStage();
	else if (nm) nightmareStage();
	else if (ritual) ritualStage();
	else if (demise) roomStage();
	else if (machine) machineStage();
	else factoryStage();
	dadInFront();
	inkSetup();
	if (!machine && !demise) setDark(-0.05, nm ? 0.2 : 0.5, 0.05);
	prepNotes();
	snapCam((dadPos[0] + bfPos[0]) / 2, (dadPos[1] + bfPos[1]) / 2);
	titleCard();
	events();
	deadStart = inkDeath;
}
function place(dx, dy, bx, by) {
	var d = game.dad; var b = game.boyfriend;
	d.setPosition(dx, dy); b.setPosition(bx, by);
	dadPos = [cx_(d) + 150, cy_(d) - 100];
	bfPos = [cx_(b) - 700, cy_(b) - 320];
}

// ---------------------------------------------------------------- stages
var sammy = null; var jack = null; var gang = null; var box_ = null; var boi = null; var pillar = null; var glow = null; var after = null;
function factoryStage() {
	setBase(0.5);
	var far = layer('bendy/far', 0.8); far.x -= 200; far.y -= 160; back(far);
	if (reel) {
		jack = ani('bendy/jack', -350, 190);
		sizeC(jack, 'bendy/jack', 0.9);
		an(jack, 'run', 'Jack Copper Walk by instance 1', 24, false);
		jack.visible = false;
		back(jack);
	}
	back(layer('bendy/wall', 0.91));
	sammy = ani('bendy/sammybg', 225, 180);
	sizeC(sammy, 'bendy/sammybg', 1.1);
	an(sammy, 'sam', 'Sam instance', 24, false);
	back(sammy);
	back(layer('bendy/mid', 0.95));
	var ch = layer('bendy/chain', 1); ch.x -= 1500; ch.y -= 700; back(ch);
	var pi = layer('bendy/pipes', 1); pi.y -= 900; back(pi);
	if (sin) { place(-425, 155, 935, 720); bfPos[0] = cx_(game.boyfriend) - 400; }
	else place(-425, 155, 720, 690);
	dadPos = [cx_(game.dad) + 425, cy_(game.dad) - 125];
	var fg = layer('bendy/front', 1.1); fg.x += 1000; front(fg);
	if (reel) {
		gang = ani('bendy/gang', -1450, 655, 3);
		an(gang, 'dance', 'Symbol 1 instance 1', 24, false);
		gang.scrollFactor.set(0.95, 0.95);
		front(gang);
	}
	beat(function(b) { sammy.animation.play('sam', true); if (gang != null && newReel) gang.animation.play('dance', true); });
}
function roomStage() {
	setBase(0.55);
	var bg = layer('bendy/room', 0.9); bg.x -= 300; back(bg);
	box_ = ani('bendy/musicbox', 0, 0); an(box_, 'bump', 'Music box thingy instance 1', 24, false); mid(box_); box_.x -= 400; box_.y += 80; box_.scrollFactor.set(0.95, 0.95); back(box_);
	boi = layer('bendy/cardboard', 1); boi.x -= 875; boi.y += 50; back(boi);
	after = pic('bendy/postdemise', -1280, -845); back(later(after));
	place(-645, -45, 760, 450);
	dadPos = [cx_(game.dad) + 425, cy_(game.dad)];
	bfPos[0] = cx_(game.boyfriend) - 250;
	game.dad.alpha = 0.0001;
	castChar('ic-bf-demise', false);
	if (!calm) {
		glow = ani('bendy/light', 0, 0); an(glow, 'flash', 'fezt instance 1', 24, true); glow.animation.play('flash'); mid(glow); glow.x += 700; glow.y += 50; glow.scrollFactor.set(0.9, 0.9); blend(glow, 'add'); front(glow);
	}
	pillar = layer('bendy/pillar', 1.2); pillar.x += 650; front(pillar);
	beat(function(b) { if (b % 2 == 0 && box_.visible) box_.animation.play('bump', true); });
}
var axe = null;
function ritualStage() {
	setBase(0.375);
	back(layer('bendy/ritualbg', 0.8));
	place(-100, 130, 1070, 670);
	for (c in [game.dad, game.boyfriend]) c.scrollFactor.set(0.8, 0.8);
	axe = ani('bendy/axe', cx_(game.dad) + 200, cy_(game.dad) - 120);
	an(axe, 'throw', 'Axe attack instance 1', 24, false);
	sizeC(axe, 'bendy/axe', 1.75);
	axe.scrollFactor.set(0.8, 0.8);
	front(later(axe));
	for (c in [['candles', 'Candless instance 1', 345, 1300], ['lights', 'Lights instance 1', 100, 1050]]) {
		var s = ani('bendy/candles', c[2], c[3]);
		an(s, c[0], c[1], 24, true);
		sizeC(s, 'bendy/candles', 3);
		s.scrollFactor.set(0.95, 0.95);
		s.animation.play(c[0]);
		if (c[0] == 'lights') blend(s, 'add');
		front(s);
	}
}
var curL = null; var curR = null; var film = null; var floatY = 0; var floating = false;
function machineStage() {
	setBase(0.85);
	back(pic('bendy/machine', -500, 50, 1.6));
	curL = pic('bendy/curtain1', -403, -50, 1.6); back(curL);
	curR = pic('bendy/curtain2', 1900, -50, 1.6); curR.x -= curR.width; back(curR);
	place(250, 505, 920, 670);
	bfPos[1] = cy_(game.boyfriend) - 100;
}
function rawVideo(name, loop) {
	// only the picture of the engine's video player, so that it can stand anywhere in the scene
	var h = new VideoSprite(Paths.video(name), true, false, loop);
	var v = h.videoSprite;
	h.remove(v, true);
	v.antialiasing = AA;
	players.push(h);
	h.play();
	return v;
}
var players = [];
function startFilm() {
	// the film on the wall; without it the stage works the same
	if (calm || ClientPrefs.data.lowQuality) return;
	try {
		film = rawVideo('indiecross-bendy-bgscene', true);
		film.cameras = [game.camGame];
		film.scrollFactor.set(1, 1);
		blend(film, 'add');
		insert(game.members.indexOf(curL), film);
		each(function(e) {
			if (film == null || film.frameWidth < 10) return;
			if (film.scale.x != 1920 / film.frameWidth) { film.scale.set(1920 / film.frameWidth, 1920 / film.frameWidth); film.updateHitbox(); }
			film.setPosition(-120, 20);
		});
	}
	catch (err:Dynamic) { film = null; }
}
var fireS = null; var depths = null; var scare = null; var noise = null;
function nightmareStage() {
	setBase(0.65);
	depths = layer('bendy/inkydepths', 0.6, 2); depths.x -= 220; depths.y += 200; back(depths);
	depths.alpha = 0.0001;
	fireS = ani('bendy/fire', 0, 760, 2.3); an(fireS, 'fire', 'Penis instance 1', 24, true); fireS.x = (1280 - fireS.width) / 2; fireS.scrollFactor.set(0.8, 0.8); back(fireS);
	var g = layer('bendy/nmfront', 0.91, 2.8); g.y += 450; back(g);
	place(-800, -110, 1770, 750);
	var b = game.boyfriend;
	zoomChar(b, 1.58, 2.107);
	for (c in [game.dad, b]) c.scrollFactor.set(0.91, 0.91);
	dadPos = [cx_(game.dad) + 320, cy_(game.dad) - 40];
	bfPos = [cx_(b) - 550, cy_(b) - 320];
	game.dad.alpha = 0.0001;
	scare = ani('bendy/nmscare', 0, 0); an(scare, 'play', 'Emmi instance 1', 24, false); cover(scare); front(onTop(later(scare)));
	noise = ani('bendy/tvstatic', 0, 0); an(noise, 'static', 'static', 24, true); cover(noise); noise.visible = false; front(onTop(noise));
}

// ---------------------------------------------------------------- things all ink songs have
var inkObj = null; var inkProg = 0; var inkWait = null; var inkGone = null; var cuts = []; var scareIn = 20000;
function inkSetup() {
	inkObj = [];
	for (i in 1...5) { var s = pic('bendy/ink' + i, 0, 0); cover(s); onTop(s); s.visible = false; add(s); inkObj.push(s); }
	if (!machine && !demise) {
		var pos = [[655, 197], [41, -159], [159, -131], [-19, -378]];
		for (i in 0...4) {
			var c = ani('bendy/cutouts', pos[i][0] + OX, pos[i][1], 2.109);
			an(c, 'x', '0' + (i + 1) + ' instance 1', 24, false);
			under(later(c));
			cuts.push(c);
		}
		beat(function(b) { if (scareIn == 0) cutout(); else scareIn--; });
	}
	inkHit = splat;
	if (reel || nm) stormSetup();
	if (useAtk) { onAttack = bfAttack; freeDodge = true; onDodge = bfDodge; each(gangUpdate); GANG.on = newReel; }
	dadNote = function(n) { if (sin || reel || nm) eatHealth(n); };
}
function scareSoon() { scareIn = rnd(60, 100); }
function cutout() {
	scareSoon();
	if (!mechanics) return;
	snd('bendy/cutout');
	var c = cuts[rnd(0, 3)];
	show(c);
	c.animation.play('x', true);
	whenDone(c, function() { hide(c); });
}
function splat(n) {
	if (bot) return;
	snd('bendy/inked');
	shake(0.03, 0.05);
	if (inkProg > 4) { die(); return; }
	if (inkWait != null) inkWait.cancel();
	if (inkGone != null) { inkGone.cancel(); inkGone = null; }
	var k = Std.int(Math.min(3, inkProg));
	for (i in 0...4) { inkObj[i].visible = i == k; inkObj[i].alpha = mech == 0 ? 1 : [0.3, 0.5, 0.7, 0.8][k]; }
	inkProg += n;
	inkWait = wait(2, function() {
		inkGone = FlxTween.tween(inkObj[k], {alpha: 0}, 1.2, {onComplete: function(t) { inkProg = 0; inkObj[k].visible = false; inkGone = null; }});
	});
}
var rain = null; var flow = []; var gloom = null;
function stormSetup() {
	gloom = box(0, 0, FlxG.width, 720, 0xFF000000); under(later(gloom));
	for (i in 0...4) { var s = pic('bendy/inkscroll', 0, 0, 1280 / 762); s.x = i * s.width; blend(s, 'multiply'); under(later(s)); flow.push(s); }
	rain = ani('bendy/inkrain', 0, 0); an(rain, 'play', 'erteyd instance 1', 30, true); cover(rain); under(later(rain));
	each(function(e) {
		if (!flow[0].visible) return;
		var w = flow[0].width;
		for (s in flow) { s.x -= 600 * e; if (s.x <= -w) s.x += w * flow.length; }
	});
}
function inkStorm() {
	rain.animation.play('play', true);
	for (s in flow) { s.visible = true; tw(s, {alpha: 0.6}, 1, FlxEase.cubeInOut); }
	rain.visible = true; gloom.visible = true;
	tw(rain, {alpha: 1}, 1, FlxEase.cubeInOut);
	tw(gloom, {alpha: 0.33}, 1, FlxEase.cubeInOut);
	GANG.on = false;
	for (g in [GANG.striker, GANG.piper]) if (g != null) { if (g.tw != null) g.tw.cancel(); gangDie(g); }
}
function inkStormFade() {
	for (s in flow) fade(s);
	fade(rain); fade(gloom);
}
function fade(s) { FlxTween.tween(s, {alpha: 0}, 1, {ease: FlxEase.cubeInOut, onComplete: function(t) { s.visible = false; }}); }
function count(steps) {
	var k = ['ready', 'set', 'go'];
	for (i in 0...3) { var n = k[i]; at(steps[i], function() {
		var s = onHud(pic('bendy/' + n, 0, 0)); hudMid(s); add(s);
		FlxTween.tween(s, {y: s.y + 100, alpha: 0}, Conductor.crochet / 1000, {ease: FlxEase.cubeInOut, onComplete: function(t) { remove(s); s.destroy(); }});
	}); }
}

// ---------------------------------------------------------------- the Butcher Gang
var GANG = {on: false, piper: null, striker: null, pSpawn: 0, sSpawn: 0, pAtt: 0, sAtt: 0, pAdd: 0, sAdd: 0, init: false};
var OFFS = {
	piper: {walk: [0, 0], idle: [-110, -10], hit: [-30, 140], ded: [-50, 140], preAttack: [-40, 30], attack: [220, 200]},
	striker: {walk: [0, 0], idle: [-20, -10], hit: [110, 70], ded: [210, 70], preAttack: [0, 0], attack: [-22, -4]}
};
function gangPlay(g, a) {
	g.s.animation.play(a, true);
	var o = Reflect.field(Reflect.field(OFFS, g.type), a);
	var f = f_(g.key);
	g.s.offset.set(o[0] / 1.7 * g.z + g.s.origin.x * (1 - 1 / f), o[1] / 1.7 * g.z + g.s.origin.y * (1 - 1 / f));
	g.name = a;
}
function gangNew(type, x, y, toX, t) {
	var key = 'bendy/' + type + (nm ? '-nm' : '');
	var s = ani(key, x - 50, y - 50);
	var p = type == 'piper';
	an(s, 'walk', p ? 'pip walk instance 1' : 'Str walk instance 1', 24, true);
	an(s, 'idle', p ? 'Piperr instance 1' : 'strrr instance 1', 24, true);
	an(s, 'hit', p ? 'Piper gets Hit instance 1' : 'Sticker  instance 1', 24, false);
	an(s, 'ded', p ? 'Piper ded instance 1' : 'I ded instance 1', 24, false);
	an(s, 'preAttack', p ? 'PipAttack instance 1' : 'PunchAttack_container instance 1', 24, false);
	an(s, 'attack', p ? 'PeepAttack instance 1' : 'regeg instance 1', 24, false);
	var z = nm ? 2.21 : 1.87;
	s.scale.set(z / f_(key), z / f_(key));
	if (nm) s.scrollFactor.set(0.91, 0.91);
	insert(game.members.indexOf(game.dadGroup) + 1, s);
	var g = {s: s, type: type, key: key, z: z, hp: 2, att: false, swing: false, name: '', tw: null, dead: false};
	gangPlay(g, 'walk');
	g.tw = FlxTween.tween(s, {x: toX}, t, {onComplete: function(q) {
		var now = Conductor.songPosition;
		if (p) GANG.pSpawn = now; else GANG.sSpawn = now;
		g.att = true;
		gangPlay(g, 'idle');
		if (game.boyfriend.getAnimationName() == (p ? 'attackRight' : 'attackLeft')) gangHit(g);
	}});
	return g;
}
function gangSound(n) { snd('bendy/butcherSounds/' + n); }
function gangDie(g) { if (g.dead) return; g.dead = true; gangSound('Ded'); g.hp = 0; g.att = false; gangPlay(g, 'ded'); }
function gangHit(g) {
	if (g.dead) return;
	var now = Conductor.songPosition;
	if (g.type == 'piper') GANG.pSpawn = now; else GANG.sSpawn = now;
	g.swing = false;
	g.hp--;
	if (g.hp <= 0) gangDie(g); else { gangSound('Hurt0' + rnd(1, 2)); gangPlay(g, 'hit'); }
}
function gangUpdate(e) {
	if (dodgeCool > 0) dodgeCool -= e;
	if (!songOn || game.endingSong) return;
	var now = Conductor.songPosition; var b = game.boyfriend; var d = game.dad;
	if (!GANG.init) { GANG.init = true; GANG.pAdd = mech == 0 ? 0 : 6000; GANG.sAdd = mech == 0 ? 0 : -8000; }
	if (GANG.on && mechanics) {
		if (GANG.piper == null && now > GANG.pSpawn + 6000 + GANG.pAdd)
			GANG.piper = nm ? gangNew('piper', b.x + 1110, b.y + 165, b.x + 355, 4) : gangNew('piper', b.x + 1100, b.y + 120, b.x + 485, 4);
		if (GANG.striker == null && now > GANG.sSpawn + 6000 + GANG.sAdd) {
			if (mech != 0) GANG.sAdd = 3000;
			GANG.striker = nm ? gangNew('striker', d.x - 1400, b.y + 170, b.x - 550, 8) : gangNew('striker', d.x - 1400, b.y + 130, b.x - 280, 8);
		}
	}
	for (g in [GANG.piper, GANG.striker]) if (g != null) {
		var c = g.s.animation.curAnim;
		if (c != null && c.finished && g.name != 'walk' && g.name != 'idle') gangNext(g, now);
		if (g.att && !g.swing && !g.dead) {
			var last = g.type == 'piper' ? GANG.pAtt : GANG.sAtt;
			if (now > last + 7000) {
				if (g.type == 'piper') GANG.pAtt = now; else GANG.sAtt = now;
				g.swing = true;
				gangPlay(g, 'preAttack');
				if (reel) { locked = true; focus = 'bf'; camTo(bfPos[0], bfPos[1], 0.5); zoomTo(baseZoom + 0.075, 0.5, FlxEase.quadOut); }
			}
		}
		if (bot && g.att && atkCool == 0 && !g.dead) bfAttack();
	}
}
function gangNext(g, now) {
	if (reel && locked) { locked = false; focus = ''; checkFocus(); zoomTo(baseZoom, 0.3, FlxEase.quadOut); }
	switch (g.name) {
		case 'ded':
			remove(g.s); g.s.destroy();
			if (g.type == 'piper') GANG.piper = null; else GANG.striker = null;
		case 'attack': g.swing = false; gangPlay(g, 'idle');
		case 'preAttack':
			gangSound('Attack0' + rnd(1, 4));
			gangPlay(g, 'attack');
			var b = game.boyfriend;
			if (bot) { act(b, 'dodge'); flashHud(dgHud, 'fuck'); }
			else if (b.getAnimationName() != 'dodge') wait(0.1, function() {
				if (b.getAnimationName() != 'dodge') { splat(2); act(b, 'ouchy'); }
			});
		case 'hit':
			if (g.type == 'piper') GANG.pAtt = now; else GANG.sAtt = now;
			g.swing = false;
			gangPlay(g, 'idle');
	}
}
function bfAttack() {
	if (atkCool > 0) return;
	// one button: hits the side where somebody stands
	var s = GANG.striker; var p = GANG.piper; var g = null;
	if (s != null && s.att) g = s;
	if (p != null && p.att && (g == null || (p.swing && !g.swing))) g = p;
	var left = g == null ? !(s == null && p != null) : g == s;
	coolAttack(mech == 0 ? 5 : 3);
	act(game.boyfriend, left ? 'attackLeft' : 'attackRight');
	if (g != null) gangHit(g);
}
function bfDodge() { dodgeCool = 1; flashHud(dgHud, 'fuck'); act(game.boyfriend, 'dodge'); }

// the fisherman that runs through (despair)
var fish = null;
function fisherman() {
	var s = ani('bendy/fisher', -9000, game.boyfriend.y - 230);
	an(s, 'right', 'WalkingFish instance 1', 24, true);
	an(s, 'left', 'WalkingFish from the Right instance 1', 24, true);
	s.offset.x += 50;
	s.scrollFactor.set(0.91, 0.91);
	add(s);
	s.visible = false;
	fish = {s: s, dir: 0, hit: false, cool: 0};
	beat(function(b) {
		if (b % 24 != 0 || !GANG.on || fish.dir != 0) return;
		fish.dir = FlxG.random.bool() ? 1 : -1;
		fish.hit = false; fish.cool = 0;
		s.visible = true;
		s.animation.play(fish.dir > 0 ? 'right' : 'left', true);
		s.x = fish.dir > 0 ? -3100 : 4380;
	});
	each(function(e) {
		if (fish.dir == 0) return;
		s.x += 1200 * e * fish.dir;
		var b = game.boyfriend;
		if (!fish.hit && s.x < b.x + 128 && s.x > b.x - 256) {
			fish.cool += e;
			if (fish.cool > 0.13 || e > 0.05) {
				if (b.getAnimationName() == 'dodge') fish.cool = -0.2;
				else if (bot) { fish.cool = -0.2; act(b, 'dodge'); }
				else { act(b, 'hurt'); shake(0.05, 0.5); healthChange(mech == 0 ? -1 : -0.7); fish.hit = true; }
			}
		}
		if (s.x > 4400 || s.x < -3200) { fish.dir = 0; s.visible = false; }
	});
}
// and the one that walks in front of the screen (last reel)
function fishWalk() {
	var s = ani('bendy/scare-fisher', 0, 0);
	an(s, 'walk', 'WalkinFhis instance 1', 24, true);
	s.y = (720 - s.height) / 2;
	var ox = s.offset.x; var x = -1280; var a = 180; var out = 0; var t = 0; var dead = false;
	s.animation.play('walk');
	under(s);
	each(function(e) {
		if (dead) return;
		t += e;
		x += ((OX + 640 + Math.cos(a * Math.PI / 180) * 640 - x) / 10) * e * 60;
		a += e * 40;
		var c = s.animation.curAnim;
		if (c.curFrame > 75) c.curFrame = 0;
		s.offset.x = ox + c.curFrame * 17 + 250;
		if (t > 6) out += e * 45;
		s.x = x + out;
		if (out > 325) { s.alpha -= e * 2; if (s.alpha <= 0) { dead = true; remove(s); s.destroy(); } }
	});
}

// ---------------------------------------------------------------- nightmare run
var halls = []; var hallNow = 0; var tunnel = null; var trans = null; var inDark = false; var onStairs = false; var bridge = false; var zoomFree = false;
var stairPic = null; var stairRolls = []; var brBack = []; var brFront = []; var dust = []; var fps = 75;
function runStage() {
	setBase(0.45);
	for (i in 0...6) {
		var s = ani('bendy/hallway', 0, 0, i < 5 ? 3 : 2.3);
		an(s, 'x', i < 5 ? 'Loop0' + (i + 1) + ' instance 1' : 'Tunnel instance 1', fps, false);
		mid(s);
		if (i < 5) s.y -= 50; else s.x -= 200;
		s.scrollFactor.set(0.8, 0.8);
		s.visible = false;
		back(s);
		if (i < 5) halls.push(s); else tunnel = s;
	}
	place(-600, 330, 1070, 650);
	dadPos[0] = cx_(game.dad) + 430;
	castChar('ic-bf-run-dark', false);
	castChar('ic-bendy-run-dark', true);
	hallNow = rnd(0, 4);
	halls[hallNow].visible = true;
	halls[hallNow].animation.play('x', true, false, 6);
	// stairs
	stairPic = layer('bendy/stairs', 1);
	for (r in [['stairs-bg', 0, 240], ['stairs-l', -500, 1000], ['stairs-r', 520, 1510]]) for (k in 0...2) {
		var s = pic('bendy/' + r[0], 0, 0);
		if (r[1] == 0) { var m = Math.max(1, FlxG.width / s.width); s.scale.set(m, 1); s.updateHitbox(); }
		s.x = (FlxG.width - s.width) / 2 + r[1];
		s.y = -s.height * k;
		s.scrollFactor.set(0, 0);
		stairRolls.push({s: s, v: r[2], h: s.height});
	}
	for (r in stairRolls) { r.s.visible = false; if (r.v == 240) back(r.s); }
	stairPic.visible = false;
	// the bridge
	for (k in ['br0', 'br4', 'br3', 'br2', 'br6']) { var s = wide(k); if (k == 'br6') blend(s, 'add'); if (k != 'br0') s.x += 300; back(s); brBack.push(s); }
	for (i in 0...3) { var s = wide('br1'); s.x += i * FlxG.width * 1.815; brFront.push(s); }
	brFront.push(wide('br5')); brFront.push(wide('br7'));
	for (i in 0...26) {
		var s = pic('bendy/dust' + (i % 3), 0, 0, 1.4);
		s.scrollFactor.set(0, 0); s.visible = false;
		dust.push({s: s, vx: 0, vy: 0, t: 0, l: 0.01});
	}
	trans = ani('bendy/trans', 0, 0);
	an(trans, 'x', 'beb instance 1', 24, false);
	each(runUpdate);
	onReady(function() {
		add(stairPic);
		for (r in stairRolls) if (r.v != 240) add(r.s);
		var sh = pic('bendy/stairs-shade', 0, 0); sh.scale.set(FlxG.width / sh.frameWidth, 760 / sh.frameHeight); sh.updateHitbox(); hudMid(sh); sh.scrollFactor.set(0, 0); sh.visible = false; blend(sh, 'multiply'); add(sh); stairShade = sh;
		for (d in dust) add(d.s);
		for (s in brFront) add(s);
		cover(trans); trans.scale.set(trans.scale.x * 1.05, trans.scale.y * 1.05);
		under(trans); trans.visible = false;
		FlxG.camera.zoom = 1.4;
	});
}
var stairShade = null;
function wide(k) { var s = pic('bendy/' + k, 0, 0); var m = FlxG.width * 1.815 / s.frameWidth; s.scale.set(m, m); s.updateHitbox(); hudMid(s); s.scrollFactor.set(0, 0); s.visible = false; return s; }
function cut(t, fn) {
	trans.visible = true; trans.alpha = 1;
	trans.animation.play('x', true);
	whenDone(trans, function() { trans.visible = false; });
	wait(t, fn);
}
function glowLines(on) {
	wait(0.7, function() { for (g in [game.playerStrums, game.opponentStrums]) for (s in g.members) {
		// the glowing arrows have bigger pictures: keep the box, so that the middle stays where it was
		var w = s.width; var h = s.height;
		s.texture = PRE + 'notes/' + (on ? 'nightmare' : 'normal');
		if (vsl) { var k = g == game.playerStrums ? STRUMS : MINI; s.scale.set(k, k); }
		s.width = w; s.height = h;
		s.playAnim('static', true);
	} });
}
function darkTunnel() {
	inDark = !inDark;
	var now = inDark;
	glowLines(now);
	cut(0.6, function() {
		var f = now ? halls[hallNow] : tunnel; var t = now ? tunnel : halls[hallNow];
		var n = f.animation.curAnim == null ? 0 : f.animation.curAnim.curFrame;
		f.visible = false; t.visible = true;
		t.animation.play('x', true, false, Std.int(Math.max(10, Math.min(230, n))));
		if (bridge) endBridge();
		zoomFree = now;
		if (now) wait(1, function() { zoomTo(0.4, 0.7, FlxEase.smoothStepOut); }); else { setZoom(0.55); FlxG.camera.zoom = 0.55; }
		swap(false, now ? 'ic-bf-run-dark' : 'ic-bf-run', 1070, 650);
		swap(true, now ? 'ic-bendy-run-dark' : 'ic-bendy-run', -600, 330);
		zoomChar(game.boyfriend, 1, 1); zoomChar(game.dad, 1, 1);
	});
}
function stairs() {
	cut(0.6, function() {
		onStairs = true;
		camMove = false;
		setDark(0, 0, 0);
		for (h in halls) h.visible = false;
		tunnel.visible = false;
		stairPic.visible = true; stairShade.visible = true;
		for (r in stairRolls) r.s.visible = true;
		var b = game.boyfriend; var d = game.dad;
		b.angle = -15; d.angle = -15;
		charZoom(b, 0.6); charZoom(d, 0.85);
		setZoom(1); FlxG.camera.zoom = 1;
		camTo(500, 500, 0); FlxG.camera.snapToTarget();
	});
}
function charZoom(c, z) { var t = CH.get(c.curCharacter); zoomChar(c, z, t[4]); }
var stairClock = 0;
function toBridge() {
	glowLines(true);
	cut(0.65, function() {
		onStairs = false; bridge = true;
		stairPic.visible = false; stairShade.visible = false;
		for (r in stairRolls) r.s.visible = false;
		for (s in brBack) s.visible = true;
		for (s in brFront) s.visible = true;
		for (d in dust) d.s.visible = true;
		var d = swap(true, 'ic-bendy-run-dark', 0, 0); var b = swap(false, 'ic-bf-run-dark', 0, 0);
		var t = CH.get('ic-bendy-run-dark'); var u = CH.get('ic-bf-run-dark');
		d.setPosition(640 - t[0] - 445, 360 - t[1] + 375);
		b.setPosition(640 - u[0] + 130, 360 - u[1] + 420);
		charZoom(b, 0.75); charZoom(d, 1);
		setZoom(1); FlxG.camera.zoom = 1;
		camMove = false;
		camTo(500, 500, 0); FlxG.camera.snapToTarget();
		inDark = true;
	});
}
function endBridge() {
	bridge = false;
	for (s in brBack) s.visible = false;
	for (s in brFront) s.visible = false;
	for (d in dust) d.s.visible = false;
	camMove = true; focus = '';
	setDark(-0.05, 0.5, 0.05);
	setZoom(0.4);
	checkFocus();
}
function runUpdate(e) {
	var b = game.boyfriend; var d = game.dad; var h = game.health;
	b.idleSuffix = (h > 1 || bridge) ? '' : '2';
	if (b.getAnimationName().indexOf('idle') == 0 && b.getAnimationName() != 'idle' + b.idleSuffix) b.dance();
	if (onStairs) {
		stairClock = (stairClock + e) % 2.3;
		var k = stairClock / 2.3;
		stairPic.y = -1139 + (1120 + 1139) * k;
		d.setPosition(-1080 + 2160 * k, -320 + 1200 * k);
		b.setPosition(-160 + 2160 * k, -520 + 1400 * k);
		for (r in stairRolls) { r.s.y += r.v * e; if (r.s.y >= r.h) r.s.y -= r.h * 2; }
		return;
	}
	if (bridge) {
		brBack[1].x -= 35 * e; brBack[4].x -= 35 * e; brBack[3].x -= 30 * e; brBack[2].x -= 30 * e;
		var w = FlxG.width * 1.815;
		for (i in 0...3) { var s = brFront[i]; s.x -= 1450 * e; }
		for (i in 0...3) if (brFront[i].x <= -w) brFront[i].x += w * 3 - 6;
		for (p in dust) {
			p.t += e;
			if (p.t >= p.l) { p.t = 0; p.l = FlxG.random.float(2, 5); p.s.x = FlxG.random.float(-100, FlxG.width + 200); p.s.y = FlxG.random.float(500, 800); p.vx = FlxG.random.float(-250, 20); p.vy = FlxG.random.float(-300, -90); }
			p.s.x += p.vx * e; p.s.y += p.vy * e;
			p.s.alpha = 1 - p.t / p.l;
		}
		return;
	}
	var cur = inDark ? tunnel : halls[hallNow];
	// the first and the last pictures of a round do not fill the screen
	var ca = cur.animation.curAnim;
	if (cur.visible && ca != null && (ca.finished || ca.curFrame >= (inDark ? 237 : 248))) {
		if (!inDark && !ClientPrefs.data.lowQuality) {
			cur.visible = false;
			hallNow = (hallNow + rnd(1, 4)) % 5;
			cur = halls[hallNow];
			cur.visible = true;
		}
		cur.animation.play('x', true, false, inDark ? 10 : 6);
	}
	var k = Math.min(1, 0.07 * e * 60);
	b.x += (1040 + h * 100 - b.x) * k;
	d.x += (-400 - h * 300 - d.x) * k;
	if (!zoomFree && songOn && game.curStep >= 1) {
		if (h < 0.99) { game.defaultCamZoom = 0.85 - h * 0.35; focus = 'near'; if (camTween != null) camTween.cancel(); game.camFollow.setPosition(bfPos[0] + 100, bfPos[1] + 25); }
		else { game.defaultCamZoom = 0.55; if (focus == 'near') { focus = ''; checkFocus(); } }
	}
}

// ---------------------------------------------------------------- what happens when
function roar(on) {
	var d = game.dad;
	if (on) { d.playAnim('roar', true); d.skipDance = true; roaring = true; }
	else { roaring = false; d.skipDance = false; d.dance(); }
}
var roaring = false;
dadSing = function(n, alt) { if (!roaring && !frozen) sing(game.dad, n.noteData, alt, n.isSustainNote ? 3 : 0); };
var frozen = false;
function freeze(v) { frozen = v; game.dad.skipDance = v; }
function speedUp() { if (game.songSpeedType != 'constant') FlxTween.tween(game, {songSpeed: PlayState.SONG.speed + 0.2}, 0.2); }
function hudFade(a) { for (s in [atkHud, dgHud]) if (s != null) tw(s, {alpha: a}, 1, FlxEase.quartInOut); }
function events() {
	each(function(e) { if (roaring && !calm) FlxG.camera.shake(0.03, 0.02); });
	if (sin) {
		at(192, function() { zoomTo(baseZoom + 0.05, 5, FlxEase.quadInOut); });
		atAll([384, 960, 1722], function() { setZoom(baseZoom); });
		atAll([576, 672], function() { setZoom(baseZoom); zoomTo(baseZoom + 0.05, 5, FlxEase.quadInOut); });
		at(576, function() { punch(0.15); scareSoon(); });
		at(768, function() { punch(0.25); zoomTo(baseZoom + 0.1, 5, FlxEase.quadInOut); setBump(1); });
		at(865, function() { punch(0.25); });
		atAll([935, 1920], function() { setBump(4); });
		at(960, function() { punch(0.15); });
		atAll([1343, 1920], function() { punch(0.3); });
		at(1552, function() { zoomTo(baseZoom + 0.2, 9.5, FlxEase.quadInOut); });
		at(1728, function() { setBump(1); });
	}
	if (newReel) {
		at(111, function() { roar(true); });
		at(127, function() { roar(false); });
		at(986, function() { jack.visible = true; jack.animation.play('run'); whenDone(jack, function() { jack.visible = false; }); });
		var pj = ani('bendy/scare-piper', 0, 0); an(pj, 'x', 'Fuck uuuu instance 1', 24, false); cover(pj); add(onTop(later(pj)));
		at(1024, function() { if (calm) return; show(pj); pj.animation.play('x', true); snd('bendy/boo'); whenDone(pj, function() { hide(pj); }); });
		at(1128, scareSoon);
		at(1664, function() {
			roar(true); inkStorm();
			for (s in [atkHud, dgHud]) if (s != null) s.visible = false;
			healthSlide(0.02, 10);
			tw(gang, {y: gang.y + 300, alpha: 0}, 1.5, FlxEase.quadOut);
		});
		at(1680, function() { roar(false); });
		count([1781, 1784, 1789]);
		at(1808, inkStormFade);
		at(2000, function() { if (mechanics) fishWalk(); });
	}
	if (oldReel) {
		at(48, function() { roar(true); });
		at(64, function() { roar(false); });
		at(960, scareSoon);
		count([1715, 1720, 1724]);
	}
	if (nm) nightmareEvents();
	if (demise) {
		at(940, function() { midVideo(); if (glow != null) glow.visible = false; });
		at(1088, function() {
			setBase(0.45);
			var b = swap(false, 'ic-bf-demise', 720, 465); var d = game.dad;
			dadPos = [cx_(d) + 460, cy_(d) - 240];
			bfPos = [cx_(b) - 630, bfPos[1]];
			show(d); boi.visible = false; box_.visible = false; pillar.visible = false;
			show(after);
			focus = ''; checkFocus();
		});
		at(1209, function() { setDark(-0.05, 0.5, 0.05); });
	}
	if (machine) machineEvents();
	if (ritual) {
		var d = game.dad;
		at(1, function() { freeze(true); d.playAnim('Intro', true); saySong("It's time...", 1.2); });
		at(17, function() { saySong("We've all been waiting...", 1.4); });
		at(40, function() { saySong('But now...', 0.6); });
		at(48, function() { tw(game.camHUD, {alpha: 0}, 2); tw(FlxG.camera, {alpha: 0}, 2); });
		at(50, function() { saySong('the wait is over.', 2.5); });
		at(80, function() { freeze(false); d.dance(); tw(game.camHUD, {alpha: 1}, 2); tw(FlxG.camera, {alpha: 1}, 2); });
		at(384, scareSoon);
		at(1258, function() { if (dgHud != null) dgHud.visible = true; });
		at(1266, function() {
			if (mechanics) axeAttack();
			wait(2, function() { tw(game.camHUD, {alpha: 0}, 3); tw(FlxG.camera, {alpha: 0}, 3); });
		});
	}
	if (run) {
		atAll([164, 415, 671, 863, 1439, 1567, 1952], function() { setBump(1); });
		atAll([287, 607, 799, 1311, 1503, 1632, 1696], function() { setBump(2); });
		atAll([543, 735, 1664, 2080], function() { setBump(4); });
		atAll([411, 539, 1303, 1659, 1930], darkTunnel);
		at(768, stairs);
		atAll([799, 1439], scareSoon);
		atAll([927, 1567], function() { scareIn = 200000; });
		at(1050, toBridge);
	}
}
function axeAttack() {
	var d = game.dad;
	freeze(true);
	d.playAnim('End1', true);
	whenDone(d, function() { d.playAnim('End2', true); });
	snd('sammyAxeThrow');
	wait(0.6, function() { show(axe); axe.animation.play('throw', true); });
	askDodge(0.7, function(ok) {
		if (ok) {
			act(game.boyfriend, 'dodge');
			wait(0.08, function() { snd('sammyAxeGround'); });
		}
		else if (mech == 0) die();
		else { healthChange(-1); act(game.boyfriend, 'damage'); shake(0.02, 0.2); wait(0.08, function() { snd('sammyAxeGround'); }); }
	});
}
function machineEvents() {
	var d = game.dad;
	at(281, function() { act(d, "you've got this"); saySong("You've got this!", 0.8); });
	at(670, function() {
		freeze(true); d.playAnim('bendyIsTrans', true);
		wait(2, function() { if (game.curStep < 700) FlxTween.tween(curtainOf(), {alpha: 1}, 1); });
	});
	at(696, startFilm);
	at(704, function() {
		FlxTween.cancelTweensOf(curtainOf());
		black.alpha = 0;
		floatY = d.y - 250; floating = true; d.y = floatY; dadPos[1] -= 350; bfPos[1] -= 150;
		forceAlt = true; freeze(false);
		bopChars(); d.dance();
		focus = ''; checkFocus();
		zoomTo(0.75, 0.5, FlxEase.sineOut);
		tw(curL, {x: curL.x - 900}, 0.8, FlxEase.quadOut); tw(curR, {x: curR.x + 900}, 0.8, FlxEase.quadOut);
	});
	at(1113, function() { act(d, 'ugh'); saySong('Ugh! Low blow!', 0.8); });
	each(function(e) { if (floating) d.y = floatY + Math.sin((Conductor.songPosition / 1000) * (Conductor.bpm / 60) * 2) * 10; });
}
var black = null;
function curtainOf() { if (black == null) { black = onHud(box(-50, -50, FlxG.width + 100, 820, 0xFF000000)); black.alpha = 0; add(black); } return black; }
function nightmareEvents() {
	var d = game.dad; var b = game.boyfriend;
	if (mechanics) fisherman();
	each(function(e) { if (dodgeCool > 0) dodgeCool -= 0; });
	dadNote = function(n) { eatHealth(n); shake(0.015, 0.1); chrom(0.004 + FlxG.random.float(0, 0.004), 0, 0.1); };
	at(1, function() { hudFade(0); });
	at(48, function() {
		show(d); freeze(true); d.playAnim('fall', true); snd('bendy/nmbendy_land');
		wait(0.1, function() { shake(0.1, 0.05); });
		wait(0.66, function() { freeze(false); });
		zoomTo(baseZoom - 0.2, 4); scareSoon();
	});
	atAll([1296, 2064], function() { bfPos = [cx_(b) - 630, cy_(b) - 520]; depths.visible = true; tw(depths, {alpha: 1}, 1.5, FlxEase.expoOut); zoomTo(baseZoom - 0.25, 4); });
	at(1296, speedUp);
	atAll([1350, 2128], function() { GANG.on = true; hudFade(0.6); });
	at(3248, function() { GANG.on = true; });
	atAll([1680, 3024, 3912], inkStorm);
	atAll([1680, 3912], function() { scareIn = 200000; });
	atAll([1856, 3216, 3965], inkStormFade);
	at(1856, function() { bfPos = [cx_(b) - 280, cy_(b) - 250]; hudFade(0); tw(depths, {alpha: 0}, 2, FlxEase.quartInOut); zoomTo(baseZoom, 2); });
	at(2128, scareSoon);
	at(3216, function() { fireS.animation.play('fire', true); tw(fireS, {y: -227}, 7.68, FlxEase.sineOut); });
	at(3965, function() { dadPos[1] = cy_(d) - 160; focus = ''; checkFocus(); });
	at(3968, function() { freeze(true); d.playAnim('ink', true); });
	at(3984, function() {
		snd('Lights_Turn_On');
		if (calm) { curtainOf().alpha = 1; game.camGame.visible = false; return; }
		show(scare); scare.animation.play('play', true); snd('scare_bendy');
		wait(0.66, function() { hide(scare); noise.visible = true; noise.animation.play('static'); FlxTween.color(noise, 1.85, 0xFFFFFFFF, 0xFF000000, {ease: FlxEase.quadOut}); });
	});
}
var mv = null;
function midVideo() {
	// the short film in the middle of the first song: the music keeps playing
	var name = 'indiecross-bendy-1_5';
	curtainOf().alpha = 1;
	try {
		mv = rawVideo(name, false);
		onTop(mv);
		add(mv);
	}
	catch (err:Dynamic) { mv = null; }
	at(1088, function() { black.alpha = 0; if (mv != null) { mv.visible = false; try { mv.stop(); } catch (err:Dynamic) {} remove(mv); mv = null; } });
}
function onPause() { for (v in [film, mv]) if (v != null) v.pause(); }
function onResume() { for (v in [film, mv]) if (v != null) v.resume(); }

// ---------------------------------------------------------------- title card, end, game over
function titleCard() {
	var k = switch (SONGID) { case 'imminent-demise': 1; case 'terrible-sin': 2; case 'last-reel', 'last-reel-old': 3; case 'nightmare-run': 4; case 'ritual': 5; case 'freaky-machine': 6; default: 7; };
	var over = onTop(box(0, 0, FlxG.width, 720, 0xFF000000));
	add(over);
	var t = onTop(pic('bendy/title' + k, 0, 0));
	hudMid(t);
	t.scale.set(0.75, 0.75);
	t.alpha = 0;
	add(t);
	beforeSong = function(next) {
		wait(0.25, function() { snd('bendy/whoosh'); });
		tw(t, {alpha: 1}, 1, FlxEase.quadOut);
		tw(t.scale, {x: 1.1, y: 1.1}, 6);
		wait(1, function() { tw(over, {alpha: 0}, machine ? 4 : 0.8, FlxEase.quadIn); });
		wait(3, function() { tw(t, {alpha: 0}, 2, FlxEase.quadOut); });
		wait(6, function() { remove(t); remove(over); });
		wait(1.2, next);
	};
}
function onCreatePost() {
	buildBar();
	buildButtons();
	if (nm) animatedIcon('icons/ui', 'nightmare bendy normal', null, 'nightmare bendy win', 0, 0);
	if (ritual && dgHud != null) dgHud.visible = false;
}
var endShown = false;
function onEndSong() {
	if (story && !endShown && !PlayState.chartingMode) {
		var v = run ? 'indiecross-bendy-5' : (reel && diff < 2 ? 'indiecross-bendy-4ez' : '');
		// the last song exists for the hard difficulty only
		if (reel && diff < 2 && PlayState.storyPlaylist.length > 1) PlayState.storyPlaylist = [PlayState.storyPlaylist[0]];
		if (v != '') {
			endShown = true;
			videoSubs(v);
			game.camHUD.visible = false;
			if (playVideo(v) != null) return Function_Stop;
		}
	}
	return Function_Continue;
}
function inkDeath(sub) {
	FlxG.camera.alpha = 1;
	sub.boyfriend.visible = false;
	for (s in inkObj) s.visible = false;
	if (nm) { snd('bendy/trolled'); GameOverSubstate.loopSoundName = PRE + 'bendy-laugh'; return; }
	GameOverSubstate.loopSoundName = PRE + 'bendy-pause';
	snd('bendy/jumpscare');
	var g = ani('bendy/ded', 0, 0);
	an(g, 'enter', 'Res0', 24, false);
	an(g, 'loop', 'Reset', 24, false);
	g.scrollFactor.set(); g.cameras = [game.camOther]; hudMid(g); g.alpha = 0;
	sub.add(g);
	wait(2, function() { g.alpha = 1; g.animation.play('loop', true); });
}
