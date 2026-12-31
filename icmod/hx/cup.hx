// ================================================================== Cuphead and the Devil
var pewMode = false; var chaserMode = false; var canShoot = true;
var pewDmg = 0.0225; var pewScale = 1; var pewHits = 0;
var card = 0; var cardFull = null; var cardEmpty = null; var cardAnim = null; var cardShown = false; var cardMode = '';
var bullets = [];
var hadoken = null; var roundabout = null; var sign = null; var mug = null; var mugAlive = false; var knock = null;
var layers = [];
var nm = SONGID == 'devils-gambit';

function onCreate() {
	useAtk = SONGID == 'technicolor-tussle' || SONGID == 'knockout' || nm;
	useDg = SONGID == 'knockout' || nm || SONGID == 'satanic-funkin';
	angry = nm;
	boot();
	if (!mechanics) { useAtk = false; useDg = false; }
	prepareTouch();
	if (STAGE == 'field') field(); else hall();
	placeChars();
	overlays();
	mechanicsSetup();
	quietStart = !nm;
	helpSong = 'cup-pause';
	if (SONGID == 'technicolor-tussle') helpKey = 'ui/help-cup1';
	if (SONGID == 'knockout') helpKey = 'ui/help-cup2';
	prepNotes();
	events();
	deadStart = cupDeath;
	deadUpdate = cupDeathUpdate;
}
function field() {
	var r = SONGID == 'knockout' ? 'r' : '';
	setBase(0.61);
	for (l in [['bg0', 2.8, 0.2, 0, 0], ['bg1', 2.8, 0.45, -75, 0], ['bg2', 3.6, 1, -100, -200]]) {
		var s = pic('cup/' + r + l[0], 0, 0, l[1]);
		mid(s);
		s.x += l[3]; s.y += l[4];
		s.scrollFactor.set(l[2], l[2]);
		addBehindDad(s);
	}
}
function hall() {
	setBase(nm ? 0.65 : 0.45);
	var s = pic(nm ? 'cup/nmbg' : 'cup/devilbg', 0, 0, 2);
	mid(s);
	s.scrollFactor.set(0.7, 0.7);
	addBehindDad(s);
}
function setBase(z) { baseZoom = z; game.defaultCamZoom = z; FlxG.camera.zoom = z; }
function placeChars() {
	var d = game.dad; var b = game.boyfriend;
	if (STAGE == 'field') {
		if (SONGID == 'knockout') d.setPosition(100 + 40 - 150, 100 + 390);
		else d.setPosition(100 - 150, 100 + 300 + 80);
		b.setPosition(770 + 175, 450);
	}
	else if (nm) { d.setPosition(100 - 200, 100 + 300 + 50); b.setPosition(770 + 190, 450 + 285); }
	else { d.setPosition(100 - 400, 0); b.setPosition(770 + 400, 450 + 325); b.scale.set(b.scale.x * 384 / 412, b.scale.y * 384 / 412); }
	if (STAGE == 'devilhall') { d.scrollFactor.set(0.7, 0.7); b.scrollFactor.set(0.7, 0.7); }
	dadPos = [cx_(d) + 150, cy_(d) + (nm ? 150 : -100)];
	bfPos = [cx_(b) - 700, cy_(b) - (STAGE == 'field' ? 170 : (nm ? 50 : 250))];
	if (nm) snapCam(bfPos[0] - 400, bfPos[1] - 1000); else snapCam(bfPos[0], bfPos[1]);
	if (nm) {
		var g = ani('cup/nmlight', d.x - 460, d.y - 370);
		an(g, 'play', 'rgrrr instance 1', 30, true);
		g.animation.play('play');
		g.scrollFactor.set(0.7, 0.7);
		addBehindDad(g);
	}
}
function overlays() {
	if (SONGID == 'knockout') for (k in ['cup/rain1', 'cup/rain2']) {
		var r = ani(k, 0, 0);
		an(r, 'play', 'RainFirstlayer instance 1', 24, true);
		r.animation.play('play');
		cover(r);
		add(onTop(r));
		layers.push(r);
	}
	// old film look: only when shaders are not switched off, it covers the whole screen
	if (!ClientPrefs.data.lowQuality) for (k in [['cup/static', 'Cupheadshit_gif instance 1'], ['cup/grain', 'Geain instance 1']]) {
		var g = ani(k[0], 0, 0);
		an(g, 'play', k[1], 24, true);
		g.animation.play('play');
		cover(g);
		if (SONGID == 'knockout' && k[0] == 'cup/static') g.alpha = 0.6;
		add(onTop(g));
		layers.push(g);
	}
	if (!nm) {
		var t = ani('cup/thing', 0, 0);
		an(t, 'start', 'BOO instance 1', 24, false);
		cover(t);
		t.scale.set(t.scale.x * 1.1, t.scale.y * 1.1);
		t.updateHitbox(); hudMid(t);
		add(onTop(later(t)));
		var w = ani('cup/wallop', 0, 0, 0.8);
		an(w, 'start', 'Ready? WALLOP!', 24, false);
		hudMid(w);
		add(onHud(later(w)));
		onReady(function() {
			show(t); t.animation.play('start', true); whenDone(t, function() { hide(t); });
			wait(1.1, function() { show(w); w.animation.play('start', true); whenDone(w, function() { remove(w); }); });
			snd(SONGID == 'knockout' ? 'cup/intros/angry/' + rnd(0, 1) : 'cup/intros/normal/' + rnd(0, 4));
		});
	}
	if (SONGID == 'snake-eyes' || (SONGID == 'technicolor-tussle' && !story)) onReady(function() { wait(0.25, function() { act(game.dad, 'intro'); }); });
	if (SONGID == 'satanic-funkin') {
		var i = ani('cup/devil-intro', -322, -283);
		an(i, 'start', 'Intro instance 1', 24, false);
		sizeC(i, 'cup/devil-intro', 1.3);
		i.scrollFactor.set(0.9, 0.9);
		add(later(i));
		onReady(function() { wait(0.25, function() {
			show(i); hide(game.dad); i.animation.play('start', true);
			whenDone(i, function() { remove(i); show(game.dad); });
		}); });
	}
	if (nm) {
		setDark(-0.05, 0.2, 0.05);
		onReady(function() { game.camHUD.alpha = 0; tw(game.camHUD, {alpha: 1}, 2, FlxEase.quadInOut); });
		beforeSong = function(next) {
			game.camHUD.alpha = 0;
			snd('Lights_Turn_On');
			game.defaultCamZoom = baseZoom + 0.3;
			FlxG.camera.zoom = baseZoom + 0.3;
			wait(0.8, function() { FlxTween.tween(FlxG.camera, {zoom: baseZoom}, 2.5, {ease: FlxEase.quadInOut, onComplete: function(t) { setZoom(baseZoom); camTo(bfPos[0], bfPos[1], 0.6); next(); }}); });
		};
	}
}

// ---------------------------------------------------------------- bullets
function bullet(key, prefix, x, y, front) {
	var s = ani(key, x, y);
	an(s, 'fire', prefix, 24, false);
	s.animation.play('fire', true);
	s.updateHitbox();
	var f = f_(key);
	s.offset.set(s.frameWidth / f / 2 + s.origin.x * (1 - 1 / f), s.frameHeight / f / 2 + s.origin.y * (1 - 1 / f));
	if (SONGID == 'knockout') blend(s, 'add');
	if (nm) s.scrollFactor.set(0.7, 0.7);
	(front == false ? addBehindBF : add)(s);
	return s;
}
function oneShot(s, frame, fn) {
	s.animation.play('fire', true);
	bullets.push({s: s, f: frame, fn: fn});
}
function updateBullets(e) {
	if (bullets.length > 0) {
		var keep = [];
		for (b in bullets) {
			var c = b.s.animation.curAnim;
			if (b.fn != null && c.curFrame >= b.f) { var fn = b.fn; b.fn = null; fn(); }
			if (c.finished) { remove(b.s); b.s.destroy(); } else keep.push(b);
		}
		bullets = keep;
	}
	var k = e * 120;
	for (b in [hadoken, roundabout]) if (b != null && b.on) {
		b.time += k;
		if (b == hadoken) b.v = nm ? 18 : 12;
		else {
			if (b.time < 10) b.v = 16;
			else if (b.time > 90 && b.time < 190) b.v -= k * 0.3;
			b.s.y += Math.sin(FlxG.game.ticks / 90) * -5;
		}
		b.s.x += b.v * k;
		if (b.s.animation.curAnim.finished) b.s.animation.play('fire', true);
		if (b.s.x > 4000 || b.s.x < -3500) { b.on = false; b.s.visible = false; }
	}
	if (hadoken != null && hadoken.on && mugAlive && mug != null && hadoken.s.x > mug.x - 120) hitMugman();
	// the machine gun
	if (pewMode && canShoot && game.dad.getAnimationName() == 'attack1') {
		canShoot = false;
		wait(0.15, function() { canShoot = true; });
		if (nm) shootLaser(); else shootPea();
	}
	if (cardMode != 'x') updateCard();
}
var peaOrder = 0;
function pewHit() {
	if (bot || !mechanics) return;
	healthTween(-pewDmg * (mech == 0 ? 1 : 0.75));
	pewHits++;
}
function pewPower(base) {
	pewDmg = base;
	if (pewHits >= 10 && SONGID != 'technicolor-tussle' && pewMode) { pewScale += nm ? 0.2 : 0.15; pewDmg *= pewScale; }
	else if (pewHits > 15 && pewMode) { pewScale += 0.01; pewDmg *= pewScale; }
}
function shootPea() {
	var d = game.dad; var tt = SONGID == 'technicolor-tussle' ? -100 : 0;
	oneShot(bullet('cup/shoot', 'BulletFlashFX instance 1', cx_(d) + 324 + tt, cy_(d) - 27), 0, null);
	var s = bullet('cup/shoot', 'BulletFX_H-Tween_02 instance 1', cx_(d) + 760 + tt, cy_(d) - 40);
	s.y -= [0, 25, -40][peaOrder];
	peaOrder = (peaOrder + 1) % 3;
	snd('cup/attacks/pea' + rnd(0, 5), 0.6);
	pewPower(SONGID == 'knockout' ? 0.0475 : 0.0225);
	oneShot(s, 6, pewHit);
}
function shootLaser() {
	var d = game.dad;
	var s = bullet('cup/nmbullet', 'Shot0' + rnd(1, 5) + ' instance 1', cx_(d) + 1000, cy_(d) + 370);
	s.scale.set(s.scale.x * 1.65, s.scale.y * 1.25);
	snd('cup/attacks/pea' + rnd(0, 5), 0.4);
	pewPower(0.075);
	oneShot(s, 6, pewHit);
}
function startShooting() {
	canHeal = false;
	chaserMode = chaserMode && false;
	pewMode = true;
	hold = true;
	game.dad.skipDance = true;
	game.dad.specialAnim = false;
	game.dad.playAnim('attack1', true);
}
function stopShooting() {
	pewMode = false;
	if (hold) { hold = false; game.dad.skipDance = false; if (game.dad.getAnimationName() == 'attack1') game.dad.dance(); }
}

// ---------------------------------------------------------------- card meter
function buildCard() {
	var x = (FlxG.width - 620) / 2 + 670; var y = down ? 50 : 648;
	cardEmpty = onHud(pic('cup/cardempty', x, y + 40));
	cardFull = onHud(pic('cup/cardfull', x, y + 40));
	cardAnim = onHud(ani('cup/card', x - 5, y - 67 - 66.7 + 5 + (down ? 65 : 0)));
	an(cardAnim, 'parry', 'PARRY Card Pop out  instance 1', 24, false);
	an(cardAnim, 'pop', 'Card Normal Pop out instance 1', 24, false);
	an(cardAnim, 'use', 'Card Used instance 1', 24, false);
	cardAnim.animation.play('pop', true);
	cardAnim.alpha = 0.0001;
	game.uiGroup.add(cardEmpty); game.uiGroup.add(cardFull); game.uiGroup.add(cardAnim);
	noteScored = function(n) {
		if (n.rating != 'sick') { }
		else addCard(1.75);
		if (n.noteType == 'IC Parry' && mechanics) {
			snd('cup/parry');
			if (card < 200) { card = 200; cardPop('parry'); }
		}
	};
}
function addCard(v) {
	if (card >= 200) return;
	card += v;
	if (card >= 200) { card = 200; cardPop('pop'); }
}
function cardPop(a) { cancelDone(cardAnim); cardMode = a; cardAnim.alpha = 1; cardAnim.animation.play(a, true); }
function updateCard() {
	if (cardFull == null) return;
	var y = (down ? 50 + 65 : 648) + 40 - card / 1.5;
	var on = cardMode == '';
	cardEmpty.visible = cardFull.visible = on && card > 1;
	cardEmpty.y = cardFull.y = y;
	if (on) { cardFull.clipRect = rect(0, 0, 97, 144 * card / 200); }
}
function rect(x, y, w, h) { return new FlxRect(x, y, w, h); }
function useCard() {
	if (card < 200) return;
	card = 0;
	cardMode = 'use';
	cardAnim.animation.play('use', true);
	whenDone(cardAnim, function() { cardMode = ''; cardAnim.alpha = 0.0001; });
	canHeal = true;
	pewScale = 1;
	stopShooting();
	flashHud(atkHud, 'fadeBack');
	act(game.boyfriend, 'attack');
	snd('sans/Throw' + rnd(1, 3));
	wait(0.3, function() {
		chrom(0.004, 0, 0.3);
		game.dad.skipDance = false;
		act(game.dad, 'hit');
		snd('cup/hurt', 0.5);
		healthChange(0.5);
		pewHits = 0;
	});
}

// ---------------------------------------------------------------- big attacks
function mechanicsSetup() {
	each(updateBullets);
	if (STAGE == 'field' || nm) {
		var h = bullet(nm ? 'cup/nmattack' : 'cup/hadoken', nm ? 'DeathBlast instance 1' : 'Hadolen instance 1', -3000, 0);
		h.animation.play('fire'); h.visible = false;
		hadoken = {s: h, on: false, time: 0, v: 0};
	}
	if (SONGID == 'knockout') {
		var r = bullet('cup/roundabout', 'Roundabout instance 1', -3000, 0, false);
		r.scale.set(1.5, 1.5);
		r.animation.play('fire'); r.visible = false;
		roundabout = {s: r, on: false, time: 0, v: 0};
		mug = ani('cup/mugman', game.boyfriend.x + 500, game.boyfriend.y);
		an(mug, 'Dead', 'MUGMANDEAD', 24, false);
		an(mug, 'Stroll', 'Mugman instance', 24, true);
		mug.animation.play('Stroll');
		add(mug);
		knock = onHud(ani('cup/knock', 0, 0));
		an(knock, 'start', 'A KNOCKOUT!', 24, false);
		hudMid(knock);
		add(later(knock));
	}
	if (SONGID == 'knockout' || nm) {
		var k = down ? 'cup/sign-down' : 'cup/sign';
		sign = onHud(ani(k, 0, down ? 62 : 343));
		an(sign, 'play', 'YTJT instance 1', 24, false);
		sign.x = 540 + OX;
		add(later(sign));
	}
	if (useAtk) buildCard();
	onAttack = useCard;
}
function warnSign() {
	if (sign == null) return;
	show(sign);
	sign.animation.play('play', true);
	snd('cup/fuckyoumoro', 0.75);
	whenDone(sign, function() { tw(sign, {alpha: 0}, 0.25, FlxEase.sineInOut); });
}
function fire(b, x, y) {
	b.s.setPosition(x, y); b.s.visible = true; b.s.alpha = 1; b.on = true; b.time = 0; b.v = 0;
	b.s.animation.play('fire', true);
}
function hadokenAttack(regret) {
	if (!mechanics || dodgeBusy || game.dad.getAnimationName() == 'attack1') return;
	dodgeBusy = true;
	var d = game.dad;
	if (nm) snd('cup/pre_shoot');
	act(d, 'attack2');
	if (regret) whenDone(d, function() { act(d, 'regret'); });
	wait(0.5, function() {
		fire(hadoken, cx_(d) - (nm ? 200 : 0), cy_(d) + (nm ? 400 : 0));
		chrom(0.01, 0, 0.3);
		if (!nm) snd('cup/shoot');
	});
	askDodge(0.7, function(ok) {
		if (ok) { bfDodge(); }
		else if (mech == 0 || mugAlive) die();
		else hurt(-1.4);
		wait(1, function() { dodgeBusy = false; });
	});
}
function roundaboutAttack() {
	if (!mechanics || dodgeBusy) return;
	dodgeBusy = true;
	var d = game.dad;
	act(d, 'attack2');
	wait(0.5, function() { fire(roundabout, cx_(d), cy_(d)); snd('cup/shoot'); chrom(0.01, 0, 0.3); });
	askDodge(0.9, function(ok) {
		if (ok) bfDodge(); else if (mech == 0) die(); else hurt(-0.6);
		// and it comes back
		wait(0.35, function() { askDodge(0.9, function(ok2) {
			if (ok2) bfDodge(); else if (mech == 0) die(); else hurt(-0.6);
			wait(1, function() { dodgeBusy = false; });
		}); });
	});
}
function bfDodge() { snd('cup/dodge'); act(game.boyfriend, 'dodge'); chrom(0.002, 0, 0.3); }
function hurt(v) { healthChange(v); act(game.boyfriend, 'hurt'); snd('cup/hurt'); shake(0.005, 0.5); }
function hitMugman() {
	mugAlive = false;
	hadoken.on = false; hadoken.s.visible = false;
	oneShot(bullet('cup/hadoken', 'BurstFX', hadoken.s.x + 200, hadoken.s.y), 0, null);
	snd('cup/knockout');
	show(knock);
	knock.animation.play('start', true);
	wait(2, function() { tw(knock, {alpha: 0}, 2.5); });
	mug.animation.play('Dead', true);
	snd('cup/hurt');
}
function chaser(dir) {
	var d = game.dad; var o = [[707, -19], [817, -9], [717, -19], [847, 27]][dir];
	var s = bullet('cup/chaser', 'GreenShit0' + rnd(1, 2), cx_(d) + o[0] - 140, cy_(d) + o[1]);
	blend(s, 'add');
	snd('cup/attacks/chaser' + rnd(0, 4), 0.7);
	oneShot(s, 12, function() { if (!bot && mechanics) healthChange(-0.02); });
}
dadSing = function(n, alt) {
	var d = game.dad;
	if (nm && pewMode) stopShooting();
	if (chaserMode && !d.specialAnim) {
		var a = ['pewLEFT', 'pewDOWN', 'pewUP', 'pewRIGHT'][n.noteData];
		if (d.hasAnimation(a)) { d.playAnim(a, true, false, n.isSustainNote ? 3 : 0); d.holdTimer = 0; } else sing(d, n.noteData, alt, 0);
		if (!n.isSustainNote) chaser(n.noteData);
		return;
	}
	if (n.noteType == 'IC Parry') return;
	if (d.getAnimationName() == 'attack1' && pewMode) return;
	sing(d, n.noteData, alt, n.isSustainNote ? 3 : 0);
};
dadNote = function(n) {
	if (nm) {
		shake(0.015, 0.1);
		if (!calm) game.camHUD.shake(0.005, 0.1);
		chrom(0.005 + FlxG.random.float(0, 0.005), 0, 0.1);
	}
	if (SONGID == 'satanic-funkin') eatHealth(n);
};

// ---------------------------------------------------------------- the little devils that run past
var imp = null;
function makeImp() {
	var s = ani('cup/imp', -6000, game.boyfriend.y - 64);
	sizeC(s, 'cup/imp', 1);
	an(s, 'right', 'BoiRun instance 1', 24, true);
	an(s, 'left', 'BoiRun instance 2', 24, true);
	s.animation.play('right');
	s.scrollFactor.set(0.7, 0.7);
	add(s);
	imp = {s: s, dir: 0, hit: false, cool: 0, w: s.frameWidth / f_('cup/imp')};
	s.visible = false;
	freeDodge = true;
	onDodge = function() { act(game.boyfriend, 'dodge'); flashHud(dgHud, 'fuck'); dodgeCool = 1.6; };
	each(function(e) {
		if (dodgeCool > 0 && game.boyfriend.getAnimationName() != 'dodge') dodgeCool -= e;
		if (imp.dir == 0) return;
		imp.s.x += 30 * 60 * e * imp.dir;
		var b = game.boyfriend; var bw = 412; var bx = b.x; var x = imp.s.x;
		if (!imp.hit && x < bx + bw / 4 && x > bx - bw / 2) {
			imp.cool += e;
			if (imp.cool > 0.13 || e > 0.05) {
				if (b.getAnimationName() == 'dodge') imp.cool = -0.2;
				else if (bot) { imp.cool = -0.2; act(b, 'dodge'); }
				else { act(b, 'hurt'); snd('cup/hurt'); shake(0.05, 0.5); healthChange(mech == 0 ? -1 : -0.7); imp.hit = true; }
			}
		}
		if ((imp.dir > 0 && x > 1280 + imp.w * 4) || (imp.dir < 0 && x < -imp.w * 4)) { imp.dir = 0; imp.s.visible = false; }
	});
	beat(function(b) {
		if (b % 24 != 0 || b == 0 || imp.dir != 0) return;
		var s = section();
		if (s == null) return;
		imp.dir = s.mustHitSection ? -1 : 1;
		imp.hit = false; imp.cool = 0;
		imp.s.visible = true;
		imp.s.animation.play(imp.dir < 0 ? 'left' : 'right', true);
		imp.s.x = imp.dir < 0 ? 1280 + imp.w * 4 : -imp.w * 4;
	});
}

// ---------------------------------------------------------------- what happens when
function events() {
	switch (SONGID) {
		case 'technicolor-tussle':
			if (mechanics) atAll([452, 833, 1215], startShooting);
		case 'devils-gambit':
			if (mechanics) {
				atAll([40, 208, 448, 800, 1232], startShooting);
				beat(function(b) { if (b % 48 == 0 && b > 0) hadokenAttack(false); if (b % 48 == 46) warnSign(); });
			}
		case 'satanic-funkin':
			if (mechanics) makeImp();
		case 'knockout':
			atAll([144, 400, 911, 1216], function() { setBump(1); });
			atAll([251, 507, 1040, 1472], function() { setBump(4); });
			atAll([528, 880, 888, 896, 904, 1184, 1208], function() { punch(0.15); });
			at(1072, function() { zoomTo(baseZoom + 0.3, 6); });
			at(1536, function() { zoomTo(baseZoom + 0.15, 3.5); });
			atAll([1212, 1600], function() { setZoom(baseZoom); });
			if (mechanics) {
				atAll([138, 394, 497, 643, 768, 1594, 599, 908, 1163], warnSign);
				atAll([142, 398, 501, 647, 772, 1598], function() { hadokenAttack(false); });
				atAll([603, 912], roundaboutAttack);
				atAll([308, 722, 820, 465, 1283, 977, 1412], function() { chaserMode = false; startShooting(); });
				atAll([272, 656, 784, 848, 1044], function() { stopShooting(); chaserMode = true; });
				at(1102, function() { chaserMode = false; });
				at(1151, function() { mug.animation.play('Stroll', true); mugAlive = true; tw(mug, {x: game.boyfriend.x + 200}, 1, FlxEase.quadInOut); });
				at(1167, function() { dodgeBusy = false; hadokenAttack(true); setZoom(baseZoom * 4 / 3); });
			}
	}
	each(function(e) { if (bot && pewMode && card >= 200) useCard(); });
}
function onCreatePost() {
	buildBar();
	buildButtons();
	if (SONGID == 'satanic-funkin') animatedIcon('icons/devil', 'Dev instance 1', 'Devilmad instance 1', null, -10, -18);
	if (mug != null) mug.animation.pause();
}

// ---------------------------------------------------------------- game over
function onEndSong() {
	if (SONGID == 'knockout' && story && !endShown && !PlayState.chartingMode) {
		endShown = true;
		game.camHUD.visible = false;
		if (playVideo('indiecross-cuphead-4') != null) return Function_Stop;
	}
	return Function_Continue;
}
var endShown = false;
var dItems = [];
function cupDeath(sub) {
	GameOverSubstate.loopSoundName = PRE + 'cup-pause';
	sub.boyfriend.visible = false;
	if (nm) {
		GameOverSubstate.loopSoundName = PRE + 'cup-laugh';
		snd('cup/trolled');
		FlxG.camera.bgColor = 0xFF000000;
		return;
	}
	snd('cup/death');
	var d = pic('cup/death', 0, 0); d.scrollFactor.set(); d.cameras = [game.camOther]; hudMid(d); sub.add(d);
	var c = pic(SONGID == 'knockout' ? 'cup/death2' : (STAGE == 'devilhall' ? 'cup/death3' : 'cup/death1'), 0, 0, 1.2);
	c.scrollFactor.set(); c.cameras = [game.camOther]; hudMid(c); c.angle = -55; c.alpha = 0;
	var g = ani('cup/ghost', FlxG.width / 2 - 100, 300); an(g, 'g', 'thrtr instance 1', 24, true); g.animation.play('g'); g.scrollFactor.set(); g.cameras = [game.camOther];
	sub.add(g); sub.add(c);
	tw(g, {y: -700}, 4.25);
	var q = ["I've fought monsters 10 times your size!", "I'm surprised that you had the guts to fight me!", 'It was too easy to defeat you!', 'Time your dodges better, geese'];
	var line = SONGID == 'knockout' ? "You had your run, but now you're done!" : (STAGE == 'devilhall' ? 'Anyone who opposes me will be destroyed!' : q[rnd(0, 3)]);
	var t = new FlxText(0, 0, 500, '"' + line + '"', 20);
	t.setFormat(Paths.font('ic-memphis.otf'), 20, 0xFF3F444D, 'center');
	t.angle = -10; t.scrollFactor.set(); t.cameras = [game.camOther]; t.x = (FlxG.width - 500) / 2; t.y = (720 - t.height) / 2 - 25; t.alpha = 0;
	sub.add(t);
	var r = ani('cup/running', 0, 0, 0.7); an(r, 'run', 'Run_cycle_gif', 24, true); r.animation.play('run'); r.scrollFactor.set(); r.cameras = [game.camOther]; r.angle = -10; r.alpha = 0;
	var part = Math.max(0, Math.min(1, 1.07 * deadAt / game.songLength));
	var x0 = OX; var y0 = 145;
	r.setPosition(x0, y0);
	sub.add(r);
	wait(1, function() {
		tw(d, {alpha: 0}, 0.7);
		wait(0.7, function() {
			tw(c, {angle: -10, alpha: 1}, 0.7, FlxEase.cubeOut);
			wait(0.5, function() { tw(t, {alpha: 1}, 0.7); tw(r, {alpha: 1}, 0.2); tw(r, {x: x0 + 371 * part, y: y0 - 65 * part}, 2, FlxEase.cubeOut); });
		});
	});
}
var deadAt = 0;
each(function(e) { deadAt = Conductor.songPosition; });
function cupDeathUpdate(e) {}
