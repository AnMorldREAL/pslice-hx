// Friday Night Funkin': Indie Cross -> P-Slice
// Original code: Indie Cross team (Apache License 2.0, github.com/brightfyregit/Indie-Cross-Public)
// This file is generated: common part + the part of this song.
import psychlua.LuaUtils;
import objects.StrumNote;
import objects.Note;
import objects.VideoSprite;
import objects.Character;
import flixel.math.FlxRect;
import substates.GameOverSubstate;
import backend.Difficulty;
import Reflect;
//--BODY--

var SONGID = '@SONG@';
var STAGE = '@STAGE@';
var SC = @SCALES@;      // how much each picture was shrunk
var CH = @CHARS@;       // centre of each character: [x, y]
var STORYVIDEO = '@VIDEO@';

var PRE = 'indiecross/';
var diff = 2;             // 0 easy, 1 normal, 2 hard
var story = PlayState.isStoryMode;
var firstTry = !PlayState.seenCutscene;
var bot = false;
var AA = ClientPrefs.data.antialiasing;
var calm = !ClientPrefs.data.flashing;       // no flashes and shakes
var down = ClientPrefs.data.downScroll;
var mech = 1;             // 0 hell, 1 standard, 2 off
var mechanics = true;
var angry = false;        // nightmare songs
var W = FlxG.width;
var OX = (FlxG.width - 1280) / 2;

// ------------------------------------------------------------------ small helpers
function f_(key) { return SC.exists(key) ? SC.get(key) : 1; }
function img(key) { return Paths.image(PRE + key); }
function atl(key) { return Paths.getSparrowAtlas(PRE + key); }
function snd(key, vol) { return FlxG.sound.play(Paths.sound(PRE + key), vol == null ? 1 : vol); }
function rnd(a, b) { return FlxG.random.int(a, b); }

// a picture with the size it had in the original game (times mult)
function pic(key, x, y, mult) {
	var s = new FlxSprite(x, y);
	s.loadGraphic(img(key));
	s.antialiasing = AA;
	size(s, key, mult == null ? 1 : mult);
	return s;
}
function ani(key, x, y, mult) {
	var s = new FlxSprite(x, y);
	s.frames = atl(key);
	s.antialiasing = AA;
	size(s, key, mult == null ? 1 : mult);
	return s;
}
function size(s, key, mult) {
	var k = mult / f_(key);
	s.scale.set(k, k);
	s.updateHitbox();
}
// scaled around its middle, the way Flixel does without updateHitbox
function sizeC(s, key, mult) {
	var f = f_(key);
	s.scale.set(mult / f, mult / f);
	s.offset.set(s.origin.x * (1 - 1 / f), s.origin.y * (1 - 1 / f));
}
function an(s, name, prefix, fps, loop) { s.animation.addByPrefix(name, prefix, fps == null ? 24 : fps, loop == true); }
function mid(s) { s.x = (1280 - s.width) / 2; s.y = (720 - s.height) / 2; }
function hudMid(s) { s.x = (FlxG.width - s.width) / 2; s.y = (720 - s.height) / 2; }
function cover(s) { var k = Math.max(FlxG.width / s.frameWidth, 720 / s.frameHeight); s.scale.set(k, k); s.updateHitbox(); hudMid(s); }
function blend(s, b) { s.blend = LuaUtils.blendModeFromString(b); }
function onHud(s) { s.cameras = [game.camHUD]; s.scrollFactor.set(); return s; }
function onTop(s) { s.cameras = [game.camOther]; s.scrollFactor.set(); return s; }
function box(x, y, w, h, color) {
	var s = new FlxSprite(x, y).makeGraphic(1, 1, 0xFFFFFFFF);
	s.color = color;
	s.scale.set(w, h);
	s.updateHitbox();
	return s;
}
function hide(s) { if (s != null) { s.alpha = 0.0001; s.visible = false; } }
function show(s, a) { if (s != null) { s.visible = true; s.alpha = a == null ? 1 : a; } }
function wait(t, fn) { return new FlxTimer().start(t, function(tmr) { fn(); }); }
function tw(o, p, t, e) { return FlxTween.tween(o, p, t, {ease: e == null ? FlxEase.linear : e}); }

// runs a function when the current animation of a sprite is over
var DONE = [];
function whenDone(s, fn) {
	cancelDone(s);
	DONE.push({s: s, f: fn, n: s.animation.curAnim == null ? '' : s.animation.curAnim.name});
}
function cancelDone(s) {
	var keep = [];
	for (d in DONE) if (d.s != s) keep.push(d);
	DONE = keep;
}
function checkDone() {
	if (DONE.length == 0) return;
	var now = DONE;
	DONE = [];
	var call = [];
	for (d in now) {
		var c = d.s.animation == null ? null : d.s.animation.curAnim;
		if (c == null || c.finished) call.push(d); else DONE.push(d);
	}
	for (d in call) d.f();
}

// things that move every frame
var TICKS = [];
function each(fn) { TICKS.push(fn); }

// ------------------------------------------------------------------ steps
var STEPS = [];
function at(step, fn) { STEPS.push([step, fn]); }
function atAll(steps, fn) { for (s in steps) STEPS.push([s, fn]); }
function onStepHit() {
	var due = [];
	var keep = [];
	for (e in STEPS) if (game.curStep >= e[0]) due.push(e); else keep.push(e);
	if (due.length > 0) {
		STEPS = keep;
		for (e in due) { var fn = e[1]; fn(); }
	}
}
function section() {
	var n = PlayState.SONG.notes[Std.int(Math.max(0, game.curStep) / 16)];
	return n;
}

// ------------------------------------------------------------------ characters
var p3 = null;
var forceAlt = false;
var CAST = [];   // [name, isDad, character]
function cx_(c) { var t = CH.get(c.curCharacter); return c.x + (t == null ? c.width / 2 : t[0]); }
function cy_(c) { var t = CH.get(c.curCharacter); return c.y + (t == null ? c.height / 2 : t[1]); }
function setup(c) {
	c.danceEveryNumBeats = 1;
	c.skipDance = false;
}
// loads a character that will be needed later
function castChar(name, isDad) {
	for (e in CAST) if (e[0] == name && e[1] == isDad) return e[2];
	var c = new Character(0, 0, name, !isDad);
	(isDad ? game.dadGroup : game.boyfriendGroup).add(c);
	c.alpha = 0.0001;
	setup(c);
	CAST.push([name, isDad, c]);
	return c;
}
function swap(isDad, name, x, y) {
	var old = isDad ? game.dad : game.boyfriend;
	var c = castChar(name, isDad);
	if (old != c) hide(old);
	c.setPosition(x, y);
	c.angle = 0;
	show(c, 1);
	if (isDad) game.dad = c; else game.boyfriend = c;
	c.specialAnim = false;
	c.holdTimer = 0;
	c.dance();
	return c;
}
// an animation that must not be interrupted by singing
function act(c, name) {
	if (!c.hasAnimation(name)) return;
	c.playAnim(name, true);
	c.specialAnim = true;
}
function zoomChar(c, z, base) {
	// base: scale in the json file at the time, z: scale wanted, both around the middle
	c.scale.set(c.jsonScale * z / base, c.jsonScale * z / base);
}
var hold = false;  // true: dad keeps his animation
function bopChars() {
	var s = section();
	var alt = (s != null && s.altAnim == true) || forceAlt;
	var d = game.dad;
	if (d.idleSuffix != (alt ? '-alt' : '')) {
		if (alt && !d.hasAnimation('idle-alt') && !d.hasAnimation('danceLeft-alt')) alt = false;
		if (d.idleSuffix != (alt ? '-alt' : '')) { d.idleSuffix = alt ? '-alt' : ''; d.recalculateDanceIdle(); d.danceEveryNumBeats = 1; }
	}
	if (p3 != null) p3.idleSuffix = alt ? '-alt' : '';
}

// ------------------------------------------------------------------ camera
var bfPos = [0, 0];
var dadPos = [0, 0];
var p3Pos = [0, 0];
var focus = '';
var locked = false;      // the camera stays on the current character
var camMove = true;
var camTween = null;
var enX = 0; var enY = 0; var pX = 0; var pY = 0;
var baseZoom = 1;
function camTo(x, y, t, e) {
	if (camTween != null) camTween.cancel();
	if (t <= 0) { game.camFollow.setPosition(x, y); return; }
	camTween = FlxTween.tween(game.camFollow, {x: x, y: y}, t, {ease: e == null ? FlxEase.quintOut : e});
}
function snapCam(x, y) {
	camTo(x, y, 0);
	FlxG.camera.snapToTarget();
}
function zoomTo(z, t, e) {
	if (zoomTween != null) zoomTween.cancel();
	zoomTween = FlxTween.tween(game, {defaultCamZoom: z}, t, {ease: e == null ? FlxEase.linear : e});
}
var zoomTween = null;
function setZoom(z) { if (zoomTween != null) zoomTween.cancel(); game.defaultCamZoom = z; }
function posOf(who) { return who == 'bf' ? bfPos : (who == 'player3' ? p3Pos : dadPos); }
function lookAt(who, t) {
	focus = who;
	if (camMove) camTo(posOf(who)[0], posOf(who)[1], t == null ? 0.4 : t);
}
function checkFocus() {
	var s = section();
	if (s == null) return;
	if (STAGE == 'factory') { pY = -200; pX = 70; enY = -200; }
	if (cameraRule()) return;
	var want = Reflect.field(s, 'icPlayer3') == true ? 'player3' : (s.mustHitSection ? 'bf' : 'dad');
	if (focus != want) lookAt(want);
}
var cameraRule = function() { return false; };
function noteCam(who, dir) {
	if (locked || calm || !camMove || focus != who) return;
	var p = posOf(who);
	var x = p[0]; var y = p[1];
	if (dir == 0) x -= 20;
	if (dir == 1) y += 20;
	if (dir == 2) y -= 20;
	if (dir == 3) x += 20;
	camTo(x, y, Conductor.crochet / 10000, FlxEase.circIn);
}
function shake(a, t) { if (!calm) FlxG.camera.shake(a, t); }
var bump = 4;
function setBump(n) { bump = n; game.camZoomingFrequency = n; }
function punch(z) { FlxG.camera.zoom += z; }

// ------------------------------------------------------------------ colour split (when hit) and darkness
var chromShader = null;
var chromOn = false;
var chromBase = 0;
var chromNow = 0;
var chromTween = null;
function makeChrom() {
	if (!ClientPrefs.data.shaders || calm) return;
	chromShader = new FlxRuntimeShader('
		#pragma header
		uniform float amount;
		void main() {
			vec2 uv = openfl_TextureCoordv;
			vec4 c = flixel_texture2D(bitmap, uv);
			c.r = flixel_texture2D(bitmap, vec2(uv.x + amount, uv.y)).r;
			c.b = flixel_texture2D(bitmap, vec2(uv.x - amount, uv.y)).b;
			gl_FragColor = c;
		}');
	chromShader.setFloat('amount', 0);
}
function chrom(from, to, t) {
	if (chromShader == null) return;
	if (chromTween != null) chromTween.cancel();
	chromNow = from;
	chromTween = FlxTween.num(from, to, t, null, function(v) { chromNow = v; });
}
function updateChrom() {
	if (chromShader == null) return;
	var on = chromNow > 0.0004;
	if (on != chromOn) {
		chromOn = on;
		FlxG.camera.filters = on ? [new ShaderFilter(chromShader)] : [];
	}
	if (on) chromShader.setFloat('amount', chromNow);
}
var dark = null;
var darkBase = 0; var darkSpeed = 0; var darkSize = 0;
function setDark(b, s, m) { darkBase = b; darkSpeed = s; darkSize = m; }
function updateDark() {
	var v = darkBase;
	if (darkSpeed != 0) v += Math.sin((Conductor.songPosition / 1000) * (Conductor.bpm / 60) * darkSpeed) * darkSize;
	if (v > -0.004) { if (dark != null) dark.visible = false; return; }
	if (dark == null) {
		dark = box(-200, -200, FlxG.width + 400, 1120, 0xFF000000);
		dark.scrollFactor.set();
		dark.cameras = [game.camHUD];
		insert(0, dark);
	}
	dark.visible = true;
	dark.alpha = Math.min(0.6, -v * 1.7);
}

// ------------------------------------------------------------------ health
var healTween = null;
var canHeal = true;
function cancelHeal() { if (healTween != null) { healTween.cancel(); healTween = null; } }
function healthTween(a) {
	cancelHeal();
	healTween = FlxTween.num(game.health, Math.min(2, game.health + a), 0.1, {ease: FlxEase.cubeInOut}, function(v) { game.health = v; });
}
function healthChange(a) {
	cancelHeal();
	game.health = Math.min(2, game.health + a);
}
function healthSlide(to, t) {
	cancelHeal();
	healTween = FlxTween.num(game.health, to, t, {ease: FlxEase.cubeInOut}, function(v) { game.health = v; });
}
function die() {
	if (game.practiceMode || game.cpuControlled) return;
	cancelHeal();
	kr = 0;
	game.health = 0;
}

// ------------------------------------------------------------------ health bar of each world
var barL = null; var barR = null; var barX = 0; var barY = 0; var barW = 592; var barH = 28;
var krBar = null; var hpBar = null; var hpText = null; var hpMax = null; var kr = 1;
var iconDY = 0; var iconDX = 0;
var bigIcon = null; var bigIconBase = [0, 0];
function hex(a) { return FlxColor.fromRGB(a[0], a[1], a[2]); }
function buildBar() {
	var hidden = ClientPrefs.data.hideHud;
	var hb = game.healthBar;
	if (STAGE == 'field' || STAGE == 'devilhall') { barW = 612; barH = 20; barY = down ? 45 : 649; }
	else if (STAGE == 'factory' || STAGE == 'machine') { barW = 592; barH = 28; barY = down ? 50 : 634; }
	else if (STAGE == 'hall') { barW = 111; barH = 21; barY = down ? 50 : 648; }
	else { barY = -1; }
	if (barY < 0) return;
	hb.visible = false;
	barX = (FlxG.width - barW) / 2;
	if (STAGE == 'hall') {
		barX -= 16;
		game.iconP1.visible = false;
		game.iconP2.visible = false;
		if (hidden) return;
		addUI(onHud(pic('ui/bar-sans3', barX, barY)));
		krBar = box(barX, barY, barW, barH, 0xFFFF00FF);
		hpBar = box(barX, barY, barW, barH, 0xFFFFFF00);
		addUI(onHud(krBar));
		addUI(onHud(hpBar));
		addUI(onHud(pic('ui/bar-sans1', barX - 123, barY)));
		hpMax = onHud(pic('ui/bar-sans2', barX - 115, barY));
		addUI(hpMax);
		hpText = new FlxText(barX + 145, barY + 1, 60, '46', 14);
		hpText.setFormat(Paths.font('ic-ut.ttf'), 14, 0xFFFFFFFF, 'right');
		addUI(onHud(hpText));
		game.scoreTxt.y = down ? barY + 44 : barY + 34;
		return;
	}
	var dc = game.dad.healthColorArray; var bc = game.boyfriend.healthColorArray;
	if (hidden) return;
	barR = box(barX, barY, barW, barH, hex(bc));
	barL = box(barX, barY, barW, barH, hex(dc));
	addUI(onHud(barR));
	addUI(onHud(barL));
	if (STAGE == 'factory' || STAGE == 'machine') {
		if (SONGID == 'despair') barR.color = 0xFF161616;
		addUI(onHud(pic('ui/bar-bendy', (FlxG.width - 688) / 2, down ? -27 : 554.4)));
	}
	else addUI(onHud(pic('ui/bar-cup', (FlxG.width - 633) / 2, down ? 30 : 631.7)));
	game.iconP1.y = barY + barH / 2 - 75;
	game.iconP2.y = barY + barH / 2 - 75;
	game.scoreTxt.y = down ? barY + 48 : 688;
}
function addUI(s) { game.uiGroup.insert(0, s); UI.push(s); reorder(); return s; }
var UI = [];
function reorder() {
	// uiGroup draws in order: our bar first (in the order it was added), then the engine's own things
	var g = game.uiGroup;
	for (s in UI) g.remove(s, true);
	var i = 0;
	for (s in UI) { g.insert(i, s); i++; }
}
function updateBar() {
	var h = Math.max(0, Math.min(2, game.health));
	if (barL != null) {
		var p = 1 - h / 2;
		barL.scale.x = Math.max(0.001, barW * p);
		barL.updateHitbox();
		barL.x = barX;
	}
	if (hpBar != null) {
		hpBar.scale.x = Math.max(0.001, barW * h / 2);
		hpBar.updateHitbox();
		hpBar.x = barX;
		krBar.scale.x = Math.max(0.001, barW * Math.min(2, kr) / 2);
		krBar.updateHitbox();
		krBar.x = barX;
		var pink = kr > h + 0.01;
		krBar.visible = pink;
		hpMax.color = pink ? 0xFFFF00FF : 0xFFFFFFFF;
		hpText.color = hpMax.color;
		hpText.text = '' + Math.ceil(Math.max(h, kr) * 46);
	}
	if (bigIcon != null) {
		var i = game.iconP2;
		bigIcon.setPosition(i.x + i.width / 2 - 75 + bigIconBase[0], i.y + i.height / 2 - 75 + bigIconBase[1]);
		bigIcon.scale.set(i.scale.x, i.scale.y);
		bigIcon.alpha = i.alpha;
		var want = 'normal';
		if (game.healthBar.percent < 20 && bigIcon.animation.exists('loss')) want = 'loss';
		if (game.healthBar.percent > 80 && bigIcon.animation.exists('win')) want = 'win';
		if (bigIcon.animation.curAnim.name != want) bigIcon.animation.play(want, true);
	}
}
// icons that move: [atlas, normal, loss, win]
function animatedIcon(key, normal, loss, win, dx, dy) {
	if (ClientPrefs.data.hideHud) return;
	bigIcon = new FlxSprite();
	bigIcon.frames = atl(key);
	bigIcon.antialiasing = AA;
	an(bigIcon, 'normal', normal, 24, true);
	if (loss != null) an(bigIcon, 'loss', loss, 24, true);
	if (win != null) an(bigIcon, 'win', win, 24, true);
	bigIcon.animation.play('normal');
	bigIconBase = [dx, dy];
	onHud(bigIcon);
	game.uiGroup.add(bigIcon);
	game.iconP2.visible = false;
}

// ------------------------------------------------------------------ attack and dodge buttons
var atkHud = null; var dgHud = null;
var useAtk = false; var useDg = false;
var atkCool = 0; var atkClock = 0;
var oldHints = null; var oldPos = null;
var touchOn = false;
function hitbox() { return Reflect.getProperty(game, 'hitbox'); }
function prepareTouch() {
	// "Hitbox" touch controls: the engine can put extra touch areas next to the note lanes, borrow them for this song
	if (vsl || (!useAtk && !useDg)) return;
	if (!isMobile()) return;
	oldHints = ClientPrefs.data.extraHints;
	oldPos = ClientPrefs.data.hitbox2;
	ClientPrefs.data.extraHints = (useAtk && useDg) ? 'DOUBLE' : 'SINGLE';
	ClientPrefs.data.hitbox2 = true;
}
function isMobile() { return buildTarget == 'android' || buildTarget == 'ios'; }
function restoreTouch() {
	if (oldHints == null) return;
	ClientPrefs.data.extraHints = oldHints;
	ClientPrefs.data.hitbox2 = oldPos;
	oldHints = null;
}
var zoneTop = 540;

// ------------------------------------------------------------------ touch controls like V-Slice: you touch the arrows themselves
// (scripts/indiecross-mobile.hx switches the engine to its "ARROWS" touch layout before the song is built)
var vsl = getVar('icArrows') == true;
var RINGS = [];
var STRUMS = 0.77; var MINI = 0.28;
function laneX(i) { return FlxG.width / 2 + [-360, -140, 140, 360][i]; }
function vsArrows() {
	Note.swagWidth = 112;
	for (i in 0...4) {
		var p = game.playerStrums.members[i];
		// the box keeps its usual size, because the notes line up with it; only the picture is bigger
		p.scale.set(0.7, 0.7);
		p.updateHitbox();
		p.setPosition(laneX(i) - p.width / 2, 600 - p.height / 2);
		p.scale.set(STRUMS, STRUMS);
		p.playAnim('static', true);
		var o = game.opponentStrums.members[i];
		mini(o, 18 + i * 45, 0);
		if (ClientPrefs.data.opponentStrums) {
			FlxTween.cancelTweensOf(o);
			o.alpha = 0;
			FlxTween.tween(o, {alpha: 1}, 0.6, {startDelay: 0.1 * i});
		}
	}
}
function mini(s, x, row) { s.scale.set(MINI, MINI); s.updateHitbox(); s.setPosition(x, (ClientPrefs.data.showFPS ? 74 : 8) + row * 50); s.playAnim('static', true); }
// a finger that has just touched the left (0) or the right (1) edge of the screen
function sideTouch(n) {
	var edge = FlxG.width / 2 - 495;
	for (t in FlxG.touches.list) if (t.justPressed) {
		var p = t.getWorldPosition(game.camOther);
		if (p.y > 200 && (n == 0 ? p.x < edge : p.x > FlxG.width - edge)) return true;
	}
	return false;
}
// the pause button: a light circle instead of the yellow one
var padDone = false;
function dressPause() {
	if (padDone) return;
	var pad = Reflect.getProperty(game, 'touchPad');
	if (pad == null) return;
	padDone = true;
	var b = pad.buttonP;
	// the new picture must not change the size of the area that can be touched
	var w = b.width; var h = b.height; var ox = b.offset.x; var oy = b.offset.y;
	b.loadGraphic(img('ui/touch-circle'));
	b.width = w; b.height = h;
	b.offset.set(ox, oy);
	b.color = 0xFFFFFFFF;
}
// after a video was paused the engine still thinks that the button is held down and pauses it again: look at the fingers once more
// (only in the first moment after the menu closed, otherwise a quick tap would be lost)
var menuClosed = false;
function onResume() { menuClosed = true; }
function freshPause() {
	if (!menuClosed) return;
	menuClosed = false;
	if (!isMobile()) return;
	var pad = Reflect.getProperty(game, 'touchPad');
	if (pad != null && pad.buttonP.pressed) pad.buttonP.update(0);
}
function updateRings() {
	if (RINGS.length == 0) return;
	for (q in RINGS) { q[0].visible = q[1].visible; q[0].alpha = q[1].alpha; }
}
function buildButtons() {
	if (!useAtk && !useDg) return;
	var hb = hitbox();
	touchOn = hb != null && isMobile();
	if (touchOn && !vsl) zoneTop = hb.buttonExtra.y;
	var ut = STAGE == 'hall';
	if (useAtk) {
		if (ut) { atkHud = pic('ui/fight', 6, 235, 1.5); }
		else {
			atkHud = ani('ui/actions', 6, 235, 1);
			an(atkHud, 'idle', 'Attack instance 1', 24, false);
			for (i in 1...6) atkHud.animation.addByIndices('' + i, 'AttackNA instance 1', [[119, 90, 59, 29, 0][i - 1]], '', 24, true);
			an(atkHud, 'fadeBack', 'Attack Click instance 1', 24, false);
			atkHud.animation.play('idle');
			atkHud.scale.set(0.5, 0.5);
		}
		addHudIcon(atkHud, 0);
	}
	if (useDg) {
		if (ut) { dgHud = pic('ui/dodge', 6, 235, 1.5); }
		else {
			dgHud = ani('ui/actions', 6, 235, 1);
			an(dgHud, 'idle', 'Dodge instance 1', 24, false);
			an(dgHud, 'fuck', 'Dodge click instance 1', 24, false);
			dgHud.animation.play('idle');
			dgHud.scale.set(0.5, 0.5);
		}
		addHudIcon(dgHud, 1);
	}
}
function addHudIcon(s, n) {
	onHud(s);
	s.updateHitbox();
	s.alpha = 0.6;
	if (vsl) {
		// round button next to the arrows
		var r = onHud(pic('ui/touch-ring', 0, 0));
		var cx = n == 0 ? FlxG.width / 2 - 566 : FlxG.width / 2 + 566;
		r.setPosition(cx - r.width / 2, 430 - r.height / 2);
		if (s.width > 124) { var k = 124 / s.width; s.scale.set(s.scale.x * k, s.scale.y * k); s.updateHitbox(); }
		s.setPosition(cx - s.width / 2, 430 - s.height / 2);
		s.alpha = 0.9;
		addUI(s);
		addUI(r);
		RINGS.push([r, s]);
		return;
	}
	if (touchOn) {
		// in the middle of its touch area
		var both = useAtk && useDg;
		var w = both ? FlxG.width / 2 : FlxG.width;
		var x0 = both && n == 1 ? FlxG.width / 2 : 0;
		s.x = both ? (n == 0 ? 40 : FlxG.width - s.width - 40) : 40;
		s.y = zoneTop + (180 - s.height) / 2;
	} else {
		s.x = 10;
		s.y = 230 + (n == 1 && useAtk ? 110 : 0);
	}
	addUI(s);
}
function atkReady() { return atkHud != null && atkHud.visible && atkHud.alpha > 0.05; }
function dgReady() { return dgHud != null && dgHud.visible && dgHud.alpha > 0.05; }
function pressedDodge() {
	if (FlxG.keys.justPressed.SPACE) return true;
	if (!touchOn) return false;
	if (vsl) return sideTouch(1);
	var hb = hitbox();
	return (useAtk ? hb.buttonExtra2 : hb.buttonExtra).justPressed;
}
function pressedAttack() {
	if (FlxG.keys.justPressed.SHIFT) return true;
	if (!touchOn) return false;
	return vsl ? sideTouch(0) : hitbox().buttonExtra.justPressed;
}
function flashHud(s, anim) {
	if (s == null) return;
	if (STAGE == 'hall') { s.color = 0xFFFFFF00; wait(0.3, function() { s.color = 0xFFFFFFFF; }); return; }
	s.animation.play(anim, true);
	whenDone(s, function() { s.animation.play('idle', true); });
}
function coolAttack(sec) {
	atkCool = sec;
	atkClock = 0;
	if (STAGE == 'hall') atkHud.color = 0xFF777777; else { cancelDone(atkHud); atkHud.animation.play('' + sec, true); }
}
function updateCool(e) {
	if (atkCool <= 0) return;
	atkClock += e;
	if (atkClock < 1) return;
	atkClock -= 1;
	atkCool--;
	if (atkCool <= 0) { if (STAGE == 'hall') atkHud.color = 0xFFFFFFFF; else flashHud(atkHud, 'fadeBack'); }
	else if (STAGE != 'hall') atkHud.animation.play('' + atkCool, true);
}
// what the buttons do is decided by the song
var onAttack = function() {};
var onDodge = function() {};

// ------------------------------------------------------------------ the great dodge ("press now or die")
var canDodge = false; var dodged = false; var dodgeBusy = false; var dodgeCool = 0;
function askDodge(time, onResult) {
	canDodge = true;
	dodged = false;
	locked = true;
	focus = 'bf';
	if (camMove) camTo(bfPos[0], bfPos[1], 0.4);
	wait(time, function() {
		canDodge = false;
		locked = false;
		onResult(dodged || bot);
	});
}

// ------------------------------------------------------------------ notes
var GOOD = ['', 'IC Orange Bone', 'IC Parry', 'IC Nightmare', 'IC Orange Bounce'];
function prepNotes() {
	var list = game.unspawnNotes;
	for (n in list) {
		if (vsl) n.copyScale = false;
		prepNote(n);
		// the small arrows of the opponent only light up, as in V-Slice
		if (vsl && !n.mustPress) n.multAlpha = 0;
	}
}
function prepNote(n) {
	n.noteSplashData.disabled = true;
	n.hitHealth = 0;
	n.missHealth = n.isSustainNote ? 0.02 : (angry ? 0.2 : 0.12);
	var t = ty(n);
	if (t == null || t == '' || t == 'IC Sans') return;
	if (t == 'IC Nightmare') {
		// bigger picture because of the glow: keep the middle
		var w = n.width; var h = n.height;
		n.texture = PRE + 'notes/run';
		n.updateHitbox();
		n.offsetX += (w - n.width) / 2;
		if (!n.isSustainNote) n.offsetY += (h - n.height) / 2;
		return;
	}
	var bad = GOOD.indexOf(t) < 0;
	// with mechanics switched off the bad notes are gone and the rest are normal notes
	if (!mechanics) {
		if (bad) { n.ignoreNote = true; n.blockHit = true; n.visible = false; n.copyAlpha = false; n.alpha = 0; n.multAlpha = 0; }
		return;
	}
	var tex = ''; var ox = 0; var oy = 0;
	switch (t) {
		case 'IC Blue Bone': tex = 'bone-blue';
		case 'IC Orange Bone': tex = 'bone-orange';
		case 'IC Ink': tex = 'ink';
		case 'IC Death Ink': tex = 'death'; ox = -1; oy = -1;
		case 'IC Parry': tex = 'parry';
		case 'IC Tunnel Ink': tex = down ? 'tunnel-down' : 'tunnel'; ox = down ? -49 : -53; oy = down ? 10 : -29;
		case 'IC Black Ink': tex = 'blackink'; ox = -39; oy = -34;
		case 'IC Blue Bounce': tex = 'bounce-blue';
		case 'IC Orange Bounce': tex = 'bounce-orange';
		case 'IC Fire': tex = down ? 'fire-down' : 'fire'; ox = -10; oy = down ? 120 : -20;
	}
	if (tex != '') n.texture = PRE + 'notes/' + tex;
	n.offsetX += ox;
	n.offsetY += down ? -oy : oy;
	if (t == 'IC Tunnel Ink') {
		var k = 0.7 * 0.975 * (down ? 1.175 : 1);
		n.copyScale = false;
		n.scale.set(k, k);
		n.updateHitbox();
	}
	if (t == 'IC Blue Bounce' || t == 'IC Orange Bounce') n.offsetX -= 640;
	if (bad) {
		n.earlyHitMult = 0.2;
		n.lateHitMult = 0.2;
		n.lowPriority = true;
		if (n.mustPress) n.ignoreNote = true;
		if (n.isSustainNote && t != 'IC Blue Bone') { n.visible = false; n.multAlpha = 0; n.blockHit = true; }
	}
	else if (t == 'IC Orange Bone') { n.earlyHitMult = 1.2; n.lateHitMult = 1.2; }
}
function isBad(n) { if (!mechanics) return false; var t = ty(n); return t != '' && t != 'IC Sans' && GOOD.indexOf(t) < 0; }
// the kind of a note, '' for the normal ones (the engine may leave 0 or null there)
function ty(n) { var t = '' + n.noteType; return t.indexOf('IC ', 0) == 0 ? t : ''; }

// bones that jump from one side of the screen to the other
function bounceNotes() {
	for (n in game.notes.members) {
		if (n == null || !n.alive || n.extraData.get('icJump') == true) continue;
		if (n.noteType != 'IC Blue Bounce' && n.noteType != 'IC Orange Bounce') continue;
		if ((!down && n.y <= 600) || (down && n.y >= 100)) {
			n.extraData.set('icJump', true);
			if (n.mustPress && !n.isSustainNote) snd('sans/ping', 0.7);
			FlxTween.tween(n, {offsetX: n.offsetX + 640}, 0.4, {ease: FlxEase.quadInOut});
		}
	}
}

// splashes
var FX = [];
var fxInfo = null;
function splash(n) {
	if (ClientPrefs.data.splashAlpha <= 0) return;
	var st = game.playerStrums.members[n.noteData];
	var t = ty(n);
	var key = 'splash'; var pre = ['PurpC', 'BlueC', 'GreenC', 'RedC'][n.noteData]; var o = [85, 80];
	if (mechanics) switch (t) {
		case 'IC Blue Bone': key = 'fx'; pre = 'CyanC';
		case 'IC Orange Bone': key = 'fx'; pre = 'OrangeC';
		case 'IC Parry': key = 'fx-parry'; pre = 'ParryFX'; o = [211, 239];
		case 'IC Orange Bounce': key = 'fx-bounce'; pre = 'NoteSplash Orange'; o = [90, 85];
		case 'IC Blue Bounce': key = 'fx-bounce'; pre = 'NoteSplash instance'; o = [92, 88];
		case 'IC Fire': key = 'fx-fire'; pre = 'oUCH'; o = [164, 146];
		case 'IC Ink': key = 'fx-ink'; pre = 'note impact ' + rnd(1, 2) + ' ' + ['purple', 'blue', 'green', 'red'][n.noteData]; o = [80, 98];
		case 'IC Death Ink': key = 'fx-ink'; pre = 'note impact ' + rnd(1, 2) + ' ' + ['purple', 'blue', 'green', 'red'][n.noteData]; o = [73, 98];
		case 'IC Black Ink': key = 'fx-ink'; pre = 'note impact ' + rnd(1, 2) + ' ' + ['purple', 'blue', 'green', 'red'][n.noteData]; o = [73, 93];
	}
	var s = null;
	for (e in FX) if (!e.visible && e.icKey == key) { s = e.spr; e.visible = true; e.pre = pre; break; }
	if (s == null) {
		s = new FlxSprite();
		s.frames = atl('notes/' + key);
		s.antialiasing = AA;
		onHud(s);
		game.noteGroup.add(s);
		FX.push({spr: s, icKey: key, visible: true, pre: pre});
	}
	if (!s.animation.exists(pre)) an(s, pre, pre, 24, false);
	var f = fxScale(key);
	s.scale.set(1 / f, 1 / f);
	s.offset.set(o[0] + s.origin.x * (1 - 1 / f), o[1] + s.origin.y * (1 - 1 / f));
	s.setPosition(st.x, st.y);
	s.alpha = 0.6 * Math.min(1, ClientPrefs.data.splashAlpha / 0.6);
	s.visible = true;
	s.animation.play(pre, true);
}
var FXS = @FXSCALES@;
function fxScale(k) { return FXS.exists(k) ? FXS.get(k) : 1; }
function updateFx() {
	for (e in FX) if (e.visible && (e.spr.animation.curAnim == null || e.spr.animation.curAnim.finished)) { e.visible = false; e.spr.visible = false; }
}

function badNote(n) {
	// a note that must not be touched
	switch (ty(n)) {
		case 'IC Blue Bone', 'IC Death Ink', 'IC Tunnel Ink', 'IC Blue Bounce':
			splash(n);
			bigHit(n.noteData);
		case 'IC Ink', 'IC Black Ink':
			splash(n);
			game.vocals.volume = 0;
			inkHit(1);
		case 'IC Fire':
			splash(n);
			snd('burnSound', 0.6);
			healthChange(-0.4);
			singMiss(n.noteData);
	}
}
function singMiss(dir) {
	var b = game.boyfriend;
	if (b.specialAnim) return;
	var a = ['singLEFTmiss', 'singDOWNmiss', 'singUPmiss', 'singRIGHTmiss'][dir];
	if (b.hasAnimation(a)) b.playAnim(a, true);
}
function bigHit(dir) {
	if (mech == 0) { die(); return; }
	healthChange(-0.8);
	game.vocals.volume = 0;
	singMiss(dir);
	shake(0.01, 0.1);
}
var inkHit = function(n) {};

function goodNoteHitPre(n) {
	if (isBad(n)) {
		if (!n.isSustainNote || n.noteType == 'IC Blue Bone') badNote(n);
		game.invalidateNote(n);
		return Function_Stop;
	}
	n.noAnimation = true;
	return Function_Continue;
}
var DIRS = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];
function sing(c, dir, alt, frame) {
	if (c.specialAnim) return;
	var a = DIRS[dir];
	if (alt && c.hasAnimation(a + '-alt')) a += '-alt';
	c.playAnim(a, true, false, frame);
	c.holdTimer = 0;
}
var bfSing = function(n) { sing(game.boyfriend, n.noteData, false, n.isSustainNote ? 4 : 0); };
var dadSing = function(n, alt) { sing(game.dad, n.noteData, alt, n.isSustainNote ? 3 : 0); };
function goodNoteHit(n) {
	bfSing(n);
	var kind = ty(n);
	var extra = mechanics && kind != '' && kind != 'IC Nightmare';
	var h = 0;
	if (n.isSustainNote) h = 0.015;
	else {
		switch (n.rating) {
			case 'shit': h = -0.2;
			case 'bad': h = -0.06;
			case 'good': h = extra ? 0.08 : 0.04;
			default: h = extra ? 0.2 : 0.1;
		}
		if (n.rating == 'sick' || extra) splash(n);
		noteScored(n);
	}
	if (h < 0 || canHeal) { if (!bot || true) healthTween(h * (h > 0 ? game.healthGain : game.healthLoss)); }
	noteCam('bf', n.noteData);
}
var noteScored = function(n) {};
function noteMiss(n) {
	noteCam('bf', n.noteData);
	if (n.isSustainNote || !mechanics) return;
	if (n.noteType == 'IC Orange Bone' || n.noteType == 'IC Orange Bounce') bigHit(n.noteData);
}
function opponentNoteHitPre(n) {
	if (n.noteType == 'IC Sans') { p3Note(n); return Function_Stop; }
	n.noAnimation = true;
	return Function_Continue;
}
var p3Note = function(n) {};
function opponentNoteHit(n) {
	var s = section();
	var alt = (s != null && s.altAnim == true) || forceAlt;
	dadSing(n, alt);
	noteCam('dad', n.noteData);
	dadNote(n);
}
var dadNote = function(n) {};
function eatHealth(n) {
	if (n.isSustainNote || !mechanics || game.health <= 0.4) return;
	healthTween([-0.015, -0.03, -0.05][diff] * (mech == 0 ? 1 : 0.8));
}

// ------------------------------------------------------------------ videos, subtitles, instructions
var subs = [];
function say(text, from, to) { subs.push({t: text, a: from, b: to}); }
var subText = null; var subClock = -1;
function startSubs(cam) {
	subText = new FlxText(0, 636, FlxG.width, '', 32);
	subText.setFormat(Paths.font('ic-bronx.otf'), 32, 0xFFFFFFFF, 'center');
	subText.borderStyle = game.scoreTxt.borderStyle;
	subText.borderColor = 0xFF000000;
	subText.borderSize = 1.5;
	subText.scrollFactor.set();
	subText.cameras = [cam];
	add(subText);
	subClock = 0;
}
function stopSubs() { if (subText != null) { remove(subText); subText = null; } subClock = -1; subs = []; }
function updateSubs(e) {
	if (subText == null || subClock < 0) return;
	subClock += e;
	var t = '';
	for (s in subs) if (subClock >= s.a && subClock < s.b) t = s.t;
	if (subText.text != t) subText.text = t;
}
// words during a song
function saySong(text, time) {
	if (subText == null) startSubs(game.camOther);
	subText.y = 430;
	subs = [];
	say(text, subClock, subClock + time);
}
function lastCam() { return FlxG.cameras.list[FlxG.cameras.list.length - 1]; }
function playVideo(name) {
	var v = game.startVideo(name);
	if (v != null && subs.length > 0) startSubs(lastCam());
	return v;
}
function videoSubs(name) {
	switch (name) {
		case 'indiecross-cuphead-1':
			say('Hmm...', 10.583, 11.375); say("now if I were a crazy portal openin'", 11.375, 13.542); say('where would I be?', 13.542, 14.917);
			say("Well, it's no portal", 15.542, 16.833); say('but it looks like I found the screw loose!', 17.03, 19.04); say('Hey, busta!', 22.25, 23.125);
			say("You got a lotta nerve messin' with our land!", 23.125, 25.375); say('What say we settle this here and now?', 25.375, 28.08); say('Beep!', 30.45, 31.167);
		case 'indiecross-cuphead-2':
			say('Aw, blast!', 0.54, 1.41); say('This is gonna be tougher than I thought.', 1.41, 3.208); say("Looks like I'm gonna have to...", 3.208, 4.667); say('double down!', 4.667, 5.667);
			say('Hey! Do you need any help, Cuphead?', 5.667, 7.292); say('Nah, I got this, bro!', 7.292, 8.708); say('Go see if you can find Ms. Chalice lady for us, yeah?', 8.708, 10.958);
			say('You got it! But please, Cuphead...', 10.958, 12.792); say('No. More. Violence!', 12.792, 14.667); say("I'll be back before ya even know it!", 15, 16.833); say('Hopefully not too soon.', 17.625, 19.333);
			say("He doesn't do too well with damage", 19.333, 21.125); say('Now, where were we?', 21.125, 22.333); say('Oh, yeah!', 22.333, 23.375); say("Let's double down!", 23.375, 24.667); say('Beep!', 27.417, 28.125);
		case 'indiecross-cuphead-3':
			say('Argh...', 10.458, 10.792); say('nuts to this!', 10.792, 12.167); say('Ugh...', 12.167, 12.875); say('What did my brother say?', 12.875, 14.417); say('Now remember, bro!', 14.417, 15.458);
			say('No. More. Violence!', 15.458, 17.083); say("Unless it's a boy with a red cap, blue hair and white shirt...", 17.083, 20); say("then uh go frickin' wild!", 20, 21.208); say('Oh, yeah!', 21.208, 21.917);
			say("Good ol' reliable Mugman!", 21.917, 24.125); say('Alright Kid, you asked for this!', 24.125, 25.958); say('Time to go full triple down on your ass!', 25.958, 29.625); say('Beep!', 32.583, 33.167);
		case 'indiecross-bendy-2':
			say('Sheep, sheep, sheep...', 0.25, 2.208); say("It's time...", 2.208, 3.417); say('My lord!', 6.083, 7.083); say('Hm?! What the...?', 8.958, 10.542); say('Hm.. I see.', 12.667, 14.5);
			say("There's only one way to put an end to this", 14.5, 16.958); say("though it's not gonna be pleasant.", 16.958, 19.542);
		case 'indiecross-bendy-3': say('Not bad...', 0.458, 1.875);
		case 'indiecross-bendy-5': say('Those who mess with the Ink Demon...', 7.833, 11.542); say('shall pay.', 11.542, 13.833);
	}
}

// a page that explains the mechanics, closed with a touch or ENTER
var helpClock = 0;
var helpPic = null; var helpText = null; var helpMusic = null; var helpNext = null; var helpAnim = null;
function showHelp(key, music, next) {
	helpPic = onTop(pic(key, 0, 0));
	helpPic.setGraphicSize(FlxG.width, 720);
	helpPic.updateHitbox();
	add(helpPic);
	helpText = new FlxText(0, 672, FlxG.width - 24, isMobile() ? 'Tap to continue' : 'Press ENTER to continue', 32);
	helpText.setFormat(Paths.font('vcr.ttf'), 32, 0xFFFFFFFF, 'right');
	helpText.borderStyle = game.scoreTxt.borderStyle;
	helpText.borderColor = 0xFF000000;
	onTop(helpText);
	add(helpText);
	helpMusic = FlxG.sound.play(Paths.music(PRE + music), 0.5, true);
	helpNext = next;
	game.inCutscene = true;
}
function tapped() {
	if (FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE || controls.ACCEPT) return true;
	if (FlxG.mouse != null && FlxG.mouse.justPressed) return true;
	if (isMobile()) for (t in FlxG.touches.list) if (t.justPressed) return true;
	return false;
}
function updateHelp(e) {
	if (helpNext == null) return;
	helpClock += e;
	helpText.alpha = 0.6 + Math.sin(helpClock * 3) * 0.4;
	if (!tapped()) return;
	var fn = helpNext;
	helpNext = null;
	helpMusic.stop();
	snd(STAGE == 'hall' ? 'sans/ping' : (STAGE == 'field' || STAGE == 'devilhall' ? 'cup/select' : 'bendy/click'));
	helpText.alpha = 1;
	var a = helpPic; var b = helpText;
	FlxTween.tween(a, {alpha: 0}, 0.5, {ease: FlxEase.quadInOut, startDelay: 0.4, onComplete: function(t) { remove(a); remove(b); }});
	FlxTween.tween(b, {alpha: 0}, 0.5, {startDelay: 0.4});
	fn();
}

// "now playing" strip
function songCard() {
	var w = 787;
	var cy = vsl ? 180 : 497;
	var s = onHud(pic('ui/musicbar', FlxG.width, cy));
	s.alpha = 0.7;
	add(s);
	var t = new FlxText(FlxG.width, cy, w - 60, '@ARTIST@ - @TITLE@', 30);
	t.setFormat(Paths.font(STAGE == 'hall' || STAGE == 'papyrus' ? 'ic-comic.ttf' : (STAGE == 'factory' || STAGE == 'machine' ? 'ic-bendy.ttf' : (STAGE == 'field' || STAGE == 'devilhall' ? 'ic-memphis.otf' : 'vcr.ttf'))), 30, 0xFFFFFFFF, 'left');
	onHud(t);
	t.y = cy + (61 - t.height) / 2;
	add(t);
	var shown = Math.min(w, t.textField.textWidth + 110);
	tw(s, {x: FlxG.width - shown}, 0.5, FlxEase.sineOut);
	tw(t, {x: FlxG.width - shown + 60}, 0.5, FlxEase.sineOut);
	wait(4, function() {
		tw(t, {x: FlxG.width + 60}, 0.5, FlxEase.sineInOut);
		FlxTween.tween(s, {x: FlxG.width}, 0.5, {ease: FlxEase.sineInOut, onComplete: function(q) { remove(s); remove(t); }});
	});
}

// ------------------------------------------------------------------ start
var stageOf = 0;
var helpKey = null; var helpSong = '';
var beforeSong = null;   // function(next): something between the video and the countdown
var quietStart = false;  // no 3, 2, 1
var songOn = false;
function onStartCountdown() {
	if (game.startedCountdown) return Function_Continue;
	if (stageOf == 0) {
		stageOf = 1;
		if (story && firstTry && STORYVIDEO != '') {
			videoSubs(STORYVIDEO);
			if (playVideo(STORYVIDEO) != null) return Function_Stop;
		}
	}
	if (subText != null) stopSubs();
	if (stageOf == 1) {
		stageOf = 2;
		if (helpKey != null && story && firstTry && mechanics) {
			showHelp(helpKey, helpSong, function() { game.startCountdown(); });
			return Function_Stop;
		}
	}
	if (stageOf == 2) {
		stageOf = 3;
		if (beforeSong != null) { beforeSong(function() { game.startCountdown(); }); return Function_Stop; }
	}
	game.inCutscene = false;
	if (quietStart) game.skipCountdown = true;
	return Function_Continue;
}
var ready = [];
function onReady(fn) { ready.push(fn); }
function onCountdownStarted() {
	game.camZooming = true;
	for (s in game.strumLineNotes.members) if (s != null) s.antialiasing = AA;
	if (vsl) vsArrows();
	for (fn in ready) fn();
	checkFocus();
	wait(Conductor.crochet * 4 / 1000, songCard);
	// sprites that were only drawn once to be loaded do not have to be drawn any more
	wait(0.5, function() { for (e in CAST) if (e[2].alpha < 0.01) e[2].visible = false; for (s in LOAD) if (s.alpha < 0.01) s.visible = false; });
}
var LOAD = [];
function later(s) { s.alpha = 0.0001; LOAD.push(s); return s; }
function onSongStart() { songOn = true; }

function onBeatHit() {
	bopChars();
	if (p3 != null) bopP3();
	if (game.curBeat % 4 == 0) checkFocus();
	for (fn in BEATS) fn(game.curBeat);
}
var bopP3 = function() {};
var BEATS = [];
function beat(fn) { BEATS.push(fn); }

function onUpdate(e) {
	if (game.isDead) { deadUpdate(e); return; }
	updateHelp(e);
	updateSubs(e);
	if (TALK != null) TALK(e);
	if (vsl) dressPause();
	freshPause();
	if (game.paused) return;
	bot = game.cpuControlled;
	checkDone();
	if (songOn && !game.endingSong) {
		if (canDodge && !bot && dgReady() && pressedDodge()) {
			canDodge = false;
			dodged = true;
			flashHud(dgHud, 'fuck');
			onDodge();
		}
		else if (!canDodge && freeDodge && !bot && dgReady() && dodgeCool <= 0 && pressedDodge()) onDodge();
		if (!bot && atkReady() && pressedAttack()) onAttack();
	}
	updateCool(e);
	for (fn in TICKS) fn(e);
	if (kr < game.health) kr = game.health;
	else if (kr > game.health) kr = Math.max(game.health, kr - e / 5.5);
}
var TALK = null;
var freeDodge = false;
var clock = 0;
function onUpdatePost(e) {
	if (game.isDead) return;
	clock += e;
	updateBar();
	updateChrom();
	updateDark();
	updateFx();
	updateRings();
	if (useBounce) bounceNotes();
	for (fn in POSTS) fn(e);
}
var useBounce = false;
var POSTS = [];
function onDestroy() { restoreTouch(); }

// ------------------------------------------------------------------ game over
var deadUpdate = function(e) {};
var deadStart = null;
function onGameOver() {
	restoreTouch();
	if (chromShader != null) chromNow = 0;
	return Function_Continue;
}
function onGameOverStart() {
	FlxG.camera.filters = [];
	if (deadStart != null) deadStart(GameOverSubstate.instance);
}

// ------------------------------------------------------------------ set up before the song part
function readSettings() {
	var m = getModSetting('mechanics');
	mech = m == 'Hell' ? 0 : (m == 'Off' ? 2 : 1);
	mechanics = mech < 2;
	var d = Difficulty.getString(null, false);
	d = d == null ? 'hard' : d.toLowerCase();
	diff = d == 'easy' ? 0 : (d == 'normal' ? 1 : 2);
}
function boot() {
	readSettings();
	game.isCameraOnForcedPos = true;
	setup(game.boyfriend);
	setup(game.dad);
	CAST.push([game.boyfriend.curCharacter, false, game.boyfriend]);
	CAST.push([game.dad.curCharacter, true, game.dad]);
	makeChrom();
}
