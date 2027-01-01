// ================================================================== Sans and Papyrus
var hallBg = null; var battle = null; var battleBg = null; var inBattle = false; var geno = false; var struck = 0;
var alarm = null; var alarmKind = ''; var bfDodge = null; var nmBg = null; var nmFlash = null;
var genocide = SONGID == 'burning-in-hell'; var badtime = SONGID == 'bad-time';
var talking = false;

function setBase(z) { baseZoom = z; game.defaultCamZoom = z; FlxG.camera.zoom = z; }
function onCreate() {
	angry = badtime;
	useAtk = SONGID == 'sansational' || genocide;
	useDg = useAtk || SONGID == 'whoopee' || badtime;
	boot();
	if (!mechanics) { useAtk = false; useDg = false; }
	prepareTouch();
	setBase(STAGE == 'papyrus' ? 0.85 : 0.9);
	if (STAGE == 'papyrus') papyrusStage(); else hallStage();
	useBounce = STAGE == 'papyrus' && mechanics;
	GameOverSubstate.loopSoundName = PRE + 'sans-gameovernormal';
	GameOverSubstate.endSoundName = PRE + 'GameOverSansEnd';
	deadStart = sansDeath;
	helpSong = 'sans-pause';
	if (SONGID == 'whoopee') helpKey = 'ui/help-sans';
	game.introSoundsSuffix = '-icsans';
	prepNotes();
	setCams();
	if (story && STAGE == 'hall') snapCam((dadPos[0] + bfPos[0]) / 2, (dadPos[1] + bfPos[1]) / 2); else snapCam(bfPos[0], bfPos[1]);
	if (story && firstTry && STAGE == 'hall') beforeSong = talk;
	else if (story && genocide) beforeSong = talkAgain;
	events();
}
function setCams() {
	var d = game.dad; var b = game.boyfriend;
	dadPos = [cx_(d) + (badtime || d.curCharacter == 'ic-sans' || d.curCharacter == 'ic-sans-phase3' ? 180 : 150), cy_(d) + (badtime ? 50 : -100)];
	if (inBattle) dadPos[0] -= 200;
	bfPos = [cx_(b) - 900, cy_(b) - 150];
	if (SONGID == 'bad-to-the-bone') bfPos[0] = cx_(b) - 350;
	if (badtime || SONGID == 'bonedoggle') bfPos[0] = cx_(b) - 500;
	if (badtime) bfPos[0] -= 400;
	if (p3 != null) { dadPos[0] -= 150; p3Pos = [cx_(p3) + 150, cy_(p3) - 100]; }
	if (inBattle) bfPos[0] = dadPos[0];
}

// ---------------------------------------------------------------- judgement hall
function hallStage() {
	var d = game.dad; var b = game.boyfriend;
	b.setPosition(616.3, 375.1);
	if (badtime) d.setPosition(-350, -130); else d.setPosition(-310.6, 245);
	if (badtime) {
		nmBg = ani('sans/nightmare-bg', -600, -160);
		nmBg.animation.addByIndices('normal', 'Normal instance 1', [0], '', 24, false);
		an(nmBg, 'beatdrop', 'Normal instance 1', 24, true);
		an(nmBg, 'finish', 'sdfs instance 1', 24, false);
		nmBg.animation.play('normal');
		addBehindDad(nmBg);
		nmFlash = ani('sans/nightmare-bg', -100, 300);
		an(nmFlash, 'beatHit', 'dd instance 1', 32, false);
		nmFlash.scrollFactor.set(0, 0);
		blend(nmFlash, 'add');
	}
	else {
		hallBg = pic(genocide ? 'sans/halldark' : 'sans/hall', 0, 0, 1.5);
		mid(hallBg);
		hallBg.x -= 300;
		addBehindDad(hallBg);
	}
	if (SONGID == 'final-stretch') waterfallSetup();
	if (SONGID == 'sansational' || genocide) {
		battle = pic('sans/battle', -600, -200);
		battleBg = pic('sans/battlebg', -600, 0, 1968 / 639);
		battleBg.antialiasing = false;
		addBehindDad(later(battle)); addBehindDad(later(battleBg));
		castChar('ic-sans-battle', true);
		castChar(genocide ? 'ic-chara-battle' : 'ic-bf-battle', false);
		d.y = 230;
	}
	// Boyfriend is behind Sans
	remove(game.boyfriendGroup, true);
	insert(game.members.indexOf(game.dadGroup), game.boyfriendGroup);
	if (nmFlash != null) add(later(nmFlash));
	if (useDg) {
		alarm = [];
		var bx = b.x - 175; var by = b.y - 100;
		if (badtime) {
			var k = ani('sans/bones', bx, by);
			an(k, 'warnblue', 'AlarmBlue instance 1', 24, false); an(k, 'hitblue', 'Bones boi instance 1', 24, false);
			an(k, 'warnorange', 'AlarmOrange instance 1', 24, false); an(k, 'hitorange', 'Bones Orange instance 1', 24, false);
			blend(k, 'add');
			alarm = k;
		}
		else {
			var key = genocide ? 'sans/dodge-chara' : 'sans/dodge';
			var k = ani(key, bx, by);
			an(k, 'warn', 'Alarm instance 1', 24, false); an(k, 'hit', 'Bones boi instance 1', 24, false);
			alarm = k;
			bfDodge = ani(key, b.x, b.y + (genocide ? 40 : 0));
			an(bfDodge, 'dodge', 'Dodge instance 1', 24, false);
			add(later(bfDodge));
		}
		add(later(alarm));
	}
	if (genocide) blasterSetup();
	onAttack = attackSans;
	bfSing = function(n) { sing(game.boyfriend, n.noteData, false, n.isSustainNote ? 4 : 0); };
}
function boneAttack(kind) {
	// kind: '' normal, 'blue' do not move, 'orange' move
	if (!mechanics || dodgeBusy) return;
	dodgeBusy = true;
	snd('sans/notice', 0.6);
	alarm.y = 375.1 - 100;
	show(alarm);
	alarm.animation.play('warn' + kind, true);
	onDodge = function() {
		if (kind != 'blue') { snd('sans/dodge', 0.6); return; }
		if (mech == 0) die(); else { healthChange(-1); act(game.boyfriend, 'singUPmiss'); }
		snd('sans/sansattack');
	};
	askDodge(Conductor.crochet / 500, function(ok) {
		show(alarm);
		alarm.animation.play('hit' + kind, true);
		snd('sans/sansattack');
		whenDone(alarm, function() { hide(alarm); });
		if (kind == 'blue') shake(0.005, 0.5);
		else if (ok) { snd('sans/dodge'); dodgeAnim(); }
		else if (mech == 0) die();
		else { healthChange(-1); act(game.boyfriend, 'singUPmiss'); shake(0.005, 0.5); }
		wait(1, function() { hide(alarm); dodgeBusy = false; });
	});
}
function dodgeAnim() {
	chrom(0.002, 0, 0.3);
	if (bfDodge == null || inBattle) { act(game.boyfriend, 'dodge'); return; }
	show(bfDodge);
	bfDodge.animation.play('dodge', true);
	game.boyfriend.alpha = 0.0001;
	whenDone(bfDodge, function() { hide(bfDodge); game.boyfriend.alpha = 1; });
}
function attackSans() {
	if (atkCool > 0 || inBattle || talking) return;
	coolAttack(5);
	throwMic(function() {
		healthChange(0.2);
		struck++;
		if (struck == 3 && SONGID == 'sansational') { geno = true; wait(Conductor.crochet / 1000, function() { snd('sans/genocide'); }); }
	});
}
function throwMic(then) {
	if (bfDodge != null) { cancelDone(bfDodge); hide(bfDodge); game.boyfriend.alpha = 1; }
	act(game.boyfriend, 'attack');
	snd('sans/Throw' + rnd(1, 3));
	wait(0.375, function() {
		if (inBattle) return;
		act(game.dad, forceAlt ? 'miss-alt' : 'miss');
		snd('sans/dodge', 0.6);
		shake(0.005, 0.5);
		chrom(0.0025, 0, 0.3);
		then();
	});
}

// the fight box
function toBattle() {
	inBattle = true;
	if (bfDodge != null) hide(bfDodge);
	show(battle); show(battleBg);
	if (hallBg != null) hallBg.visible = false;
	if (atkHud != null) atkHud.visible = false;
	if (dgHud != null) dgHud.visible = false;
	swap(true, 'ic-sans-battle', 155.1, 436.5);
	swap(false, genocide ? 'ic-chara-battle' : 'ic-bf-battle', 158.3, 1248.7);
	setCams();
	setZoom(0.35);
	FlxG.camera.zoom = 0.35;
	focus = '';
	camTo(dadPos[0], dadPos[1], 0);
	FlxG.camera.snapToTarget();
	checkFocus();
}
function toHall() {
	inBattle = false;
	hide(battle); hide(battleBg);
	if (hallBg != null) hallBg.visible = true;
	if (atkHud != null) atkHud.visible = true;
	if (dgHud != null) dgHud.visible = true;
	swap(true, genocide ? 'ic-sans-phase3' : 'ic-sans', -310.6, 230);
	swap(false, genocide ? 'ic-bf-chara' : 'ic-bf-sans', 616.3, 375.1);
	setCams();
	setZoom(baseZoom);
	FlxG.camera.zoom = baseZoom;
	focus = '';
	camTo(dadPos[0], dadPos[1], 0);
	FlxG.camera.snapToTarget();
	checkFocus();
}
// after the third hit is missed Sans calms down: no more bones
function peace() {
	if (atkHud != null) atkHud.visible = false;
	if (dgHud != null) dgHud.visible = false;
	for (l in [game.unspawnNotes, game.notes.members]) for (n in l) {
		if (n == null) continue;
		if (n.noteType == 'IC Blue Bone') { n.ignoreNote = true; n.blockHit = true; n.multAlpha = 0; n.visible = false; n.noteType = 'IC Gone'; }
		if (n.noteType == 'IC Orange Bone') { n.noteType = 'IC Nightmare'; n.texture = PlayState.SONG.arrowSkin; n.earlyHitMult = 1; n.lateHitMult = 1; }
	}
}

// ---------------------------------------------------------------- blasters and the soul
var soul = null; var soulOn = false; var blasters = []; var hurtable = true;
function blasterSetup() {
	soul = pic('sans/heart', battle.x + 940, battle.y + 1560);
	add(later(soul));
	for (i in 0...2) {
		var g = ani('sans/blaster', -9000, 0);
		an(g, 'boom', 'fefe instance 1', 27, false);
		add(later(g));
		blasters.push({s: g, on: false, shot: false, ang: 0});
	}
	each(updateBlasters);
	cameraRule = function() { return soulOn; };
}
function soulStart() {
	soul.setPosition(battle.x + 940, battle.y + 1560);
	soul.visible = true;
	tw(soul, {alpha: 1}, 0.5);
	tw(game.boyfriend, {alpha: 0.5}, 0.5);
	soulOn = true;
	locked = true;
	focus = 'soul';
	camTo(battle.x + battle.width / 2, bfPos[1], 0.4);
}
function soulEnd() {
	FlxTween.tween(soul, {alpha: 0}, 0.5, {onComplete: function(t) { soul.visible = false; }});
	tw(game.boyfriend, {alpha: 1}, 0.5);
	soulOn = false;
	locked = false;
	focus = '';
	checkFocus();
}
function blast() {
	if (!inBattle) return;
	var b = blasters[0].on ? blasters[1] : blasters[0];
	var g = b.s;
	snd('sans/readygas');
	g.flipX = false;
	g.setPosition(battle.x - 2450, soul.y - 150);
	b.ang = 180 / Math.PI * Math.atan((soul.y - g.y) / (soul.x - g.x));
	g.angle = b.ang;
	g.y += b.ang * 2;
	show(g);
	g.animation.play('boom', true);
	b.on = true; b.shot = false;
}
function updateBlasters(e) {
	for (b in blasters) if (b.on) {
		var c = b.s.animation.curAnim;
		if (c.finished) { b.on = false; hide(b.s); continue; }
		if (c.curFrame >= 28 && !b.shot) {
			b.shot = true;
			snd('sans/shootgas');
			shake(0.015, 0.1);
			if (!calm) game.camHUD.shake(0.005, 0.1);
			chrom(0.01, 0, 0.1);
			for (s in game.playerStrums.members) kick(s);
		}
		if (c.curFrame >= 28 && c.curFrame < 38 && soulOn && hurtable && !bot) {
			// distance from the soul to the middle of the beam
			var mx = b.s.x + b.s.width / 2; var my = b.s.y + 240;
			var line = my + (soul.x + 38 - mx) * Math.tan(b.ang * Math.PI / 180);
			if (Math.abs(soul.y + 38 - line) < 118) {
				snd('sans/hurt');
				healthChange(mech == 0 ? -1 : -0.3);
				hurtable = false;
				var n = 0;
				new FlxTimer().start(0.12, function(t) { n++; soul.visible = n % 2 == 0 || n >= 10; if (n >= 10) hurtable = true; }, 10);
			}
		}
	}
	if (soulOn) {
		var v = 650 * e;
		var c = controls;
		var nx = soul.x + ((c.NOTE_RIGHT ? v : 0) - (c.NOTE_LEFT ? v : 0));
		var ny = soul.y + ((c.NOTE_DOWN ? v : 0) - (c.NOTE_UP ? v : 0));
		soul.x = Math.max(battle.x + 220, Math.min(battle.x + 220 + 1516 - 76, nx));
		soul.y = Math.max(battle.y + 1239, Math.min(battle.y + 1239 + 750 - 76, ny));
	}
	if (inBattle) game.boyfriend.y = 1248.7 + Math.sin((Conductor.songPosition / 1000) * (Conductor.bpm / 60) * 2.5) * 20;
}
function kick(s) {
	if (s.extraKick == true) return;
	var x = s.x; var y = s.y; var a = s.angle;
	if (a != 0) return;
	s.x += (FlxG.random.bool() ? 1 : -1) * FlxG.random.float(15, 30);
	s.y += (FlxG.random.bool() ? 1 : -1) * FlxG.random.float(15, 30);
	s.angle = (FlxG.random.bool() ? 1 : -1) * FlxG.random.float(15, 45);
	FlxTween.tween(s, {x: x, y: y, angle: 0}, 0.4, {ease: FlxEase.cubeOut});
}

// ---------------------------------------------------------------- final stretch
var fallBg = null; var whiteBg = null; var topBar = null; var lowBar = null; var barsIn = false; var atFall = false;
function waterfallSetup() {
	fallBg = pic('sans/waterfall', 0, 0, 2880 / 1791);
	mid(fallBg);
	fallBg.x -= 300;
	addBehindDad(later(fallBg));
	whiteBg = box(-640, -640, 2560 + OX * 2, 2000, 0xFFFFFFFF);
	whiteBg.scrollFactor.set(0, 0);
	addBehindDad(later(whiteBg));
	topBar = onHud(box(-60, -560, FlxG.width + 120, 560, 0xFF000000));
	lowBar = onHud(box(-60, 720, FlxG.width + 120, 560, 0xFF000000));
	insert(0, topBar); insert(0, lowBar);
	castChar('ic-sans-waterfall', true);
	castChar('ic-bf-waterfall', false);
}
function waterfall() {
	atFall = !atFall;
	var d = game.dad; var b = game.boyfriend;
	if (atFall) { show(fallBg); swap(true, 'ic-sans-waterfall', d.x + 50, d.y); swap(false, 'ic-bf-waterfall', b.x, b.y); }
	else { hide(fallBg); swap(true, 'ic-sans', d.x - 50, d.y); swap(false, 'ic-bf-sans', b.x, b.y); }
	hallBg.visible = !atFall;
}
function blackBars() {
	barsIn = !barsIn;
	var k = barsIn ? 1 : -1;
	tw(topBar, {y: topBar.y + 112 * k}, 1.5, FlxEase.quadInOut);
	tw(lowBar, {y: lowBar.y - 112 * k}, 1.5, FlxEase.quadInOut);
	for (s in (vsl ? game.playerStrums : game.strumLineNotes).members) tw(s, {y: s.y + (down ? -70 : 70) * k}, 1.5, FlxEase.quadInOut);
}

// ---------------------------------------------------------------- Papyrus
var p3Strums = [];
function papyrusStage() {
	var bg = pic('sans/papyrusbg', 0, 0, 1.2);
	mid(bg);
	bg.x -= 370; bg.y += 65;
	addBehindDad(bg);
	var d = game.dad; var b = game.boyfriend;
	d.setPosition(-310.6, 185);
	b.setPosition(770, 415);
	remove(game.boyfriendGroup, true);
	insert(game.members.indexOf(game.dadGroup), game.boyfriendGroup);
	if (SONGID != 'bonedoggle') return;
	d.x += 250;
	p3 = new Character(0, 0, 'ic-sans-winter');
	setup(p3);
	p3.setPosition(-350.6, 305);
	insert(game.members.indexOf(game.dadGroup) + 1, p3);
	p3Note = function(n) {
		var s = section();
		var alt = ((s != null && s.altAnim == true) || forceAlt) && game.curStep >= 416;
		if (!p3Busy || p3.getAnimationName().indexOf('sing') == 0) sing(p3, n.noteData, alt, n.isSustainNote ? 3 : 0);
		noteCam('player3', n.noteData);
		var st = p3Strums[n.noteData];
		st.playAnim('confirm', true);
		st.resetAnim = Conductor.stepCrochet * 1.25 / 1000;
		game.vocals.volume = 1;
		n.hitByOpponent = true;
		if (!n.isSustainNote) game.invalidateNote(n);
	};
	bopP3 = function() { if (!p3Busy && !p3.specialAnim && p3.getAnimationName().indexOf('sing') != 0) p3.playAnim(p3.idleSuffix == '-alt' ? 'idle-alt' : 'idle'); };
	onReady(threeLines);
	POSTS.push(function(e) {
		for (n in game.notes.members) if (n != null && n.alive && n.noteType == 'IC Sans') {
			var st = p3Strums[n.noteData];
			n.followStrumNote(st, Conductor.crochet, game.songSpeed / game.playbackRate);
			if (n.isSustainNote) n.clipToStrumNote(st);
		}
	});
}
var p3Busy = false; var dadBusy = false;
function threeLines() {
	var mids = ClientPrefs.data.middleScroll;
	for (i in 0...4) {
		var o = game.opponentStrums.members[i];
		var s = new StrumNote(-600, o.y, i, 0);
		s.downScroll = down;
		s.antialiasing = AA;
		s.alpha = 0;
		game.strumLineNotes.add(s);
		p3Strums.push(s);
		if (vsl) { mini(s, 18 + i * 45, 1); continue; }
		for (k in [s, o, game.playerStrums.members[i]]) { k.scale.set(0.65, 0.65); k.updateHitbox(); k.playAnim('static', true); }
		var w = s.width;
		s.x = -1280 / 4 - w * 2 + i * 100.75;
		if (!mids) { o.x = OX + 320 - w * 2 + i * 100.75; game.playerStrums.members[i].x = OX + 960 - w * 2 + i * 100.75; }
	}
}
function lines(show_, t) { for (s in p3Strums) tw(s, {alpha: show_ ? 1 : 0}, t == null ? 0.05 : t); }
function slideLines() {
	if (vsl) return;
	var w = p3Strums[0].width;
	for (i in 0...4) {
		if (!ClientPrefs.data.middleScroll) {
			tw(game.opponentStrums.members[i], {x: FlxG.width / 2 + w * (i - 2)}, 1, FlxEase.quadInOut);
			tw(game.playerStrums.members[i], {x: FlxG.width - 15 + w * (i - 4)}, 1, FlxEase.quadInOut);
		}
		tw(p3Strums[i], {x: 15 + w * i}, 1, FlxEase.quadInOut);
	}
}
function pose(c, a, force) { c.playAnim(a, force == true); }
function busyDad(v) { dadBusy = v; game.dad.skipDance = v; }
function cam(who) { lookAt(who); }

// ---------------------------------------------------------------- what happens when
function events() {
	switch (SONGID) {
		case 'whoopee':
			at(16, function() { FlxTween.num(0, -0.15, 5, null, function(v) { darkBase = v; }); zoomTo(baseZoom + 0.4, 5); });
			at(32, function() { boneAttack(''); });
			at(155, function() { act(game.dad, 'snap'); });
			at(160, function() { if (dgHud != null) dgHud.visible = false; FlxTween.num(darkBase, 0, 0.6, null, function(v) { darkBase = v; }); setZoom(baseZoom); });
		case 'sansational':
			atAll([172, 300, 492], function() { boneAttack(''); });
			at(775, function() { if (geno) act(game.dad, 'snap'); else peace(); });
			at(780, function() { if (geno) { game.camGame.visible = false; snd('sans/countdown'); toBattle(); } });
			at(782, function() { if (geno) { game.camGame.visible = true; snd('sans/countdown'); } });
			each(function(e) { if (inBattle) game.boyfriend.y = 1248.7 + Math.sin((Conductor.songPosition / 1000) * (Conductor.bpm / 60) * 2.5) * 20; });
		case 'burning-in-hell':
			setDark(-0.04, 0.1, 0.04);
			at(368, function() { act(game.dad, 'snap'); });
			atAll([377, 379, 1148, 1150], function() { game.camGame.visible = false; });
			atAll([378, 1149], function() { game.camGame.visible = true; toBattle(); });
			atAll([380, 1151], function() { game.camGame.visible = true; });
			atAll([384, 1537], function() { setBump(1); });
			atAll([640, 1521], function() { setBump(4); });
			at(895, toHall);
			at(1408, function() { setBump(1); toHall(); });
			at(1664, function() { forceAlt = true; punch(0.2); zoomTo(baseZoom + 0.3, 14, FlxEase.quadInOut); setBump(4); });
			at(1902, function() { punch(0.2); tw(game.camHUD, {alpha: 0}, 4.5, FlxEase.quadInOut); zoomTo(baseZoom + 0.15, 4.5, FlxEase.quadInOut); setBump(64); });
			if (mechanics) {
				atAll([400, 662], soulStart);
				atAll([508, 762], soulEnd);
				atAll([160, 232, 912, 936, 1029, 1100, 1431, 1543, 1577], function() { boneAttack(''); });
				atAll([405, 415, 430, 455, 481, 674, 684, 700, 710, 725, 735], blast);
			}
		case 'bad-time':
			var blue = false;
			atAll([32, 140, 268, 333, 528, 669, 720, 778, 832, 856, 941, 969, 1072, 1136, 1232, 1313, 1366, 1456], function() { blue = !blue; boneAttack(blue ? 'blue' : 'orange'); });
			atAll([384, 768, 1184], function() { nmBg.animation.play('beatdrop', true); hide(nmFlash); });
			atAll([512, 928, 1440], function() { nmBg.animation.play('finish', true); if (!calm) show(nmFlash); });
			beat(function(b) { if (b % 2 == 0 && nmFlash.visible) nmFlash.animation.play('beatHit', true); });
			dadNote = function(n) { shake(0.015, 0.1); if (!calm) game.camHUD.shake(0.005, 0.1); chrom(0.005 + FlxG.random.float(0, 0.005), 0, 0.1); };
		case 'final-stretch':
			at(1, function() { zoomTo(baseZoom + 0.15, 9, FlxEase.quadInOut); });
			at(128, function() { punch(0.2); setZoom(baseZoom); });
			at(384, function() { setZoom(baseZoom + 0.1); });
			atAll([434, 440, 562, 568], function() { punch(0.05); });
			at(766, function() { game.camGame.visible = false; snd('sans/countdown'); setZoom(baseZoom); punch(0.1); waterfall(); });
			at(768, function() { game.camGame.visible = true; snd('sans/countdown'); });
			at(896, function() { punch(0.1); setBump(1); zoomTo(baseZoom + 0.15, 1.35, FlxEase.quadInOut); blackBars(); });
			at(1150, function() { setBump(4); zoomTo(baseZoom, 1.35, FlxEase.quadInOut); blackBars(); });
			at(1276, function() { game.camGame.visible = false; snd('sans/countdown'); setZoom(baseZoom + 0.1); punch(0.1); waterfall(); });
			at(1278, function() { game.camGame.visible = true; snd('sans/countdown'); });
			at(1792, function() {
				show(whiteBg, 0.0001);
				tw(whiteBg, {alpha: 1}, 1.5, FlxEase.quadInOut);
				for (c in [game.boyfriend, game.dad]) { FlxTween.cancelTweensOf(c, ['color']); FlxTween.color(c, 1.5, 0xFFFFFFFF, 0xFF000000, {ease: FlxEase.quadInOut}); }
				zoomTo(baseZoom + 0.1, 10, FlxEase.quadInOut);
				blackBars();
			});
			at(2048, function() {
				punch(0.1); setZoom(baseZoom); hide(whiteBg);
				game.boyfriend.color = 0xFFFFFFFF; game.dad.color = 0xFFFFFFFF;
				blackBars();
			});
		case 'bonedoggle': bonedoggle();
	}
}
function bonedoggle() {
	at(16, function() { lines(false); });
	at(192, function() { zoomTo(baseZoom + 0.3, 4); slideLines(); lines(true, 1); });
	at(240, function() { p3Busy = true; pose(p3, 'fallasleep'); lines(false, 1); });
	at(248, function() { setZoom(baseZoom); });
	at(252, function() { act(game.dad, 'ohyoumotherfucker'); cam('dad'); zoomTo(baseZoom - 0.15, 0.5); });
	at(256, function() { pose(p3, 'sleep', true); });
	at(268, function() { busyDad(true); pose(game.dad, 'idle-alt', true); });
	at(297, function() { pose(p3, 'wakeup'); });
	at(300, function() { lines(true); });
	at(320, function() { busyDad(false); setZoom(baseZoom); p3Busy = false; pose(p3, 'idle', true); });
	at(352, function() { busyDad(true); pose(game.dad, 'maboi', true); cam('dad'); });
	at(416, function() { busyDad(false); pose(game.dad, 'idle', true); });
	at(684, function() { p3Busy = true; pose(p3, 'takeout'); busyDad(true); zoomTo(baseZoom - 0.1, 0.5); });
	at(688, function() { pose(p3, 'idle-alt'); });
	atAll([688, 695, 701, 702], function() { pose(game.dad, 'singUP-alt', true); });
	atAll([689, 690, 694, 698, 703], function() { pose(game.dad, 'singRIGHT-alt', true); });
	atAll([691, 692, 697, 700], function() { pose(game.dad, 'singLEFT-alt', true); });
	atAll([693, 696, 699], function() { pose(game.dad, 'singDOWN-alt', true); });
	at(704, function() { pose(game.dad, 'bruh', true); cam('player3'); p3Busy = false; });
	atAll([736, 752], function() { cam('dad'); });
	at(768, function() { busyDad(false); setZoom(baseZoom); game.dad.dance(); });
	at(812, function() { p3Busy = true; busyDad(true); pose(p3, 'putin', true); pose(game.dad, 'maboi', true); });
	at(824, function() { pose(p3, 'letsgo'); cam('player3'); });
	at(828, function() { pose(game.dad, 'letsgo'); cam('dad'); });
	at(832, function() { p3Busy = false; busyDad(false); });
	at(1152, function() { p3Busy = true; pose(p3, 'singDOWN', true); });
	at(1232, function() { pose(p3, 'fallasleep'); });
	at(1244, function() { busyDad(true); pose(game.dad, 'bruh', true); cam('dad'); tw(game.camHUD, {alpha: 0}, 0.4); });
	at(1248, function() { pose(p3, 'sleep', true); cam('dad'); });
}
function onCreatePost() {
	buildBar();
	buildButtons();
	if (STAGE == 'papyrus') {
		game.iconP2.changeIcon(SONGID == 'bonedoggle' ? 'indiecross-papyrusandsans' : 'indiecross-papyrus');
	}
}

// ---------------------------------------------------------------- Sans talks
var tBox = null; var tText = null; var tLines = []; var tLine = ''; var tPos = 0; var tClock = 0; var tState = 0; var tNext = null;
function talkOpen(list, next) {
	talking = true;
	game.inCutscene = true;
	tLines = list; tNext = next; tState = 0;
	tBox = onTop(ani('sans/textbox', 0, 480));
	an(tBox, 'open', 'Normall instance 1', 24, false);
	tBox.animation.addByIndices('normal', 'Normall instance 1', [23], '', 24, false);
	for (m in [['wink', 'Winkk instance 1'], ['eyesclosed', 'eyes closed instance 1'], ['funne', 'funne instance 1'], ['noeyes', 'no eyes instance 1'], ['gay', 'son dying is gay instance 1'], ['ending', 'Dialogue End instance 1']]) an(tBox, m[0], m[1], 24, false);
	tBox.x = (FlxG.width - tBox.width) / 2;
	tBox.animation.play('open');
	add(tBox);
	tText = new FlxText(336 + OX, 545, 768, '', 34);
	tText.setFormat(Paths.font('ic-comic.ttf'), 34, 0xFFFFFFFF, 'left');
	onTop(tText);
	add(tText);
	whenDone(tBox, function() { tState = 1; talkLine(); });
}
function talkLine() {
	var l = tLines.shift();
	tLine = l[0]; tPos = 0; tClock = 0;
	tText.text = '';
	tBox.animation.play(l[1], true);
	if (l.length > 2) wait(0.6, function() { snd('sans/' + l[2]); });
}

function talkUpdate(e) {
	if (!talking || tState != 1) return;
	tClock += e;
	var n = Math.min(tLine.length, Std.int(tClock / 0.04));
	if (n > tPos) { if (n % 2 == 0) snd('sans/snd_txtsans', 0.6); tPos = n; tText.text = tLine.substr(0, n); }
	if (!tapped()) return;
	if (tPos < tLine.length) { tClock = 100; return; }
	if (tLines.length > 0) { talkLine(); return; }
	tState = 2;
	tText.visible = false;
	tBox.animation.play('ending', true);
	wait(0.5, function() { remove(tBox); remove(tText); talking = false; tNext(); });
}
TALK = talkUpdate;
function talk(next) {
	var list = [];
	switch (SONGID) {
		case 'whoopee': list = [['welcome to the underground', 'normal'], ['how was your fall?', 'funne'], ['...', 'gay'], ['you know, i was hired to tear you to shreds', 'eyesclosed'], ['and spread those pieces across 6 different suns.', 'noeyes'], ['...', 'eyesclosed'], ['after a few rounds of rap battling...', 'wink'], ['for some reason...', 'funne'], ['Ready yourself Human.', 'noeyes']];
		case 'sansational': list = [['you see, i cant judge the book by its cover but...', 'normal'], ['i know what happened with you and that cup guy.', 'gay'], ["i'd say if you try to do the same with me...", 'eyesclosed'], ['things wont turn out so well.', 'funne'], ['up to you kid....', 'normal'], ['No Pressure.', 'noeyes']];
		case 'burning-in-hell': list = [['Bring It.', 'noeyes', 'eye']];
		case 'final-stretch': list = [['im surprised you didnt try anything.', 'normal'], ['i guess you learned something from last time...', 'wink'], ['Lets finish this.', 'noeyes']];
	}
	talkOpen(list, genocide ? function() { throwMic(next); } : next);
}
function talkAgain(next) {
	var words = ['', '', 'twice', 'thrice', 'quice', 'five times', 'six times', 'seven times', 'eight times', 'nine times', 'ten times', 'eleven times'];
	var n = PlayState.deathCounter;
	if (n < 1) { talk(next); return; }
	var list = [["let's just get to the point.", 'noeyes']];
	if (n == 1) list = [['Bring It.', 'noeyes', 'eye'], ['...', 'normal'], ['you look frustrated about something', 'normal'], ['looks like you doubled down a little too hard', 'funne'], ["guess i'm pretty good at my job, huh?", 'noeyes']];
	else if (n < 12) list = [['hmm', 'normal'], ['that expression...', 'normal'], ["that's the expression of someone who's died " + words[n] + ' in a row.', 'gay'], ['but soon...', 'noeyes', 'eye']];
	talkOpen(list, function() { throwMic(next); });
}

// ---------------------------------------------------------------- the end
var endShown = false;
function onEndSong() {
	if (!story || PlayState.chartingMode) return Function_Continue;
	if (SONGID == 'sansational' && PlayState.storyPlaylist.length > 1) PlayState.storyPlaylist[1] = geno ? 'Burning In Hell' : 'Final Stretch';
	if ((SONGID == 'final-stretch' || genocide) && !endShown) {
		endShown = true;
		game.camHUD.visible = false;
		if (playVideo(genocide ? 'indiecross-sans-4b' : 'indiecross-sans-4') != null) return Function_Stop;
	}
	return Function_Continue;
}
function onGameOver() {
	// karma: the pink part of the bar has to run out first
	if (STAGE == 'hall' && kr > 0.05 && !game.isDead) { kr = Math.max(0, kr + Math.min(0, game.health)); if (kr > 0.05) { game.health = 2 / 99; return Function_Stop; } }
	restoreTouch();
	return Function_Continue;
}
function sansDeath(sub) {
	if (badtime) {
		sub.boyfriend.visible = false;
		snd('sans/trolled');
		GameOverSubstate.loopSoundName = PRE + 'sans-laugh';
		return;
	}
	if (!inBattle) return;
	sub.boyfriend.visible = false;
	snd('sans/utDie');
	GameOverSubstate.loopSoundName = PRE + 'GameOverSans';
	var h = ani('sans/soul', 0, 120);
	h.animation.addByIndices('split', 'UTdeath', [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14], '', 30, false);
	h.animation.addByIndices('break', 'UTdeath', [for (i in 15...40) i], '', 30, false);
	h.scrollFactor.set(); h.cameras = [game.camOther]; h.x = (FlxG.width - h.width) / 2;
	h.animation.play('split');
	sub.add(h);
	var g = pic('sans/gameover', 0, 60, 1.5);
	g.scrollFactor.set(); g.cameras = [game.camOther]; g.x = (FlxG.width - g.width) / 2; g.alpha = 0;
	sub.add(g);
	var list = ['hehe look at your face, oh yeah, you cant hehehe', 'how about you play with two hands next time', 'forget this, im goin to grillbys', 'sure looks like youre having a bad time kiddo', 'so cool', 'how was THAT fall', 'for a human, that performance was bone dry'];
	var line = list[rnd(0, list.length - 1)];
	var t = new FlxText(0, 430, FlxG.width, '', 35);
	t.setFormat(Paths.font('ic-comic.ttf'), 35, 0xFFFFFFFF, 'center');
	t.scrollFactor.set(); t.cameras = [game.camOther];
	sub.add(t);
	wait(1.3, function() { h.animation.play('break'); });
	wait(2.7, function() { tw(g, {alpha: 1}, 1); });
	var n = 0;
	wait(3.6, function() { new FlxTimer().start(0.05, function(q) { n++; t.text = line.substr(0, n); if (line.charAt(n) != ' ' && n % 2 == 0) snd('sans/snd_txtsans', 0.6); }, line.length); });
}
