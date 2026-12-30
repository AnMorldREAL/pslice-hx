// Modların shader'larını düzeltir:
//  1) Animate atlas karakterlerde shader her parçaya ayrı ayrı değil, karakterin bütününe uygulanır.
//  2) Ekran (kamera) shader'ları daha düşük çözünürlükte çizilir, FPS yükselir.
// Yeri: mods/source/ShaderFix.hx   (oyunu yeniden derlemen gerekmez)

// ---------------- ayarlar

var RESOLUTION = 720;   // ekran shader'larının en fazla yüksekliği (piksel). 0 yazarsan sınır koymaz
var AUTO = true;        // FPS yine de düşükse çözünürlüğü adım adım azaltır
var LOWEST = 360;       // otomatik azaltmanın ineceği en düşük yükseklik

// ---------------- atlas karakterler

hook('Character', 'copyAtlasValues', function() {
	// eski kütüphane parça parça çiziyor, flattenAtlas karakteri tek resim çizen yenisine geçirir
	if (isAnimateAtlas && shader != null && failed.indexOf(imageFile) == -1) {
		if (!flattenAtlas()) failed.push(imageFile);
	}
	original();
});
var failed = [];

// ---------------- ekran shader'ları

var Timer = Type.resolveClass('haxe.Timer');
var Matrix = Type.resolveClass('openfl.geom.Matrix');
var ShaderFilter = Type.resolveClass('openfl.filters.ShaderFilter');

var limit = RESOLUTION;   // şu an kullanılan yükseklik
var cams = [];            // {cam, scale, x, y}
var song = null;
var frames = 0;
var since = 0.0;
var before = 0.0;         // son azaltmadan önceki FPS
var lastLimit = 0;
var settled = false;

function hasShader(cam) {
	var list = cam.flashSprite.filters;
	if (list == null) return false;
	for (filter in list) if (Std.isOfType(filter, ShaderFilter)) return true;
	return false;
}

function find(cam) {
	for (entry in cams) if (entry.cam == cam) return entry;
	var entry = {cam: cam, scale: 1.0, x: null, y: null};
	cams.push(entry);
	return entry;
}

function setScale(entry, scale) {
	var sprite = entry.cam.flashSprite;
	entry.scale = scale;
	sprite.cacheAsBitmapMatrix = scale < 1 ? Type.createInstance(Matrix, [scale, 0, 0, scale, 0, 0]) : null;
	// eski boyuttaki resim kalırsa shader ekranın yalnızca bir kısmını görür
	for (name in ['__cacheBitmap', '__cacheBitmapData', '__cacheBitmapData2', '__cacheBitmapData3', '__cacheBitmapRenderer'])
		Reflect.setField(sprite, name, null);
}

function applyTo(cam) {
	var entry = find(cam);
	var inner = cam._scrollRect;
	var height = inner.scrollRect.height;
	var scale = 1.0;
	if (limit > 0 && height > limit * 1.05 && hasShader(cam)) scale = limit / height;
	if (Math.abs(scale - entry.scale) > 0.001) setScale(entry, scale);
	if (scale >= 1) { entry.x = null; return; }

	// küçük çizilen resim büyütülünce sola üste kayıyor, kamerayı o kadar geri al
	var sprite = cam.flashSprite;
	if (sprite.x == entry.x && sprite.y == entry.y) return;
	var left = Math.floor(inner.x * scale);
	var top = Math.floor(inner.y * scale);
	var angle = sprite.rotation * Math.PI / 180;
	var cos = Math.cos(angle);
	var sin = Math.sin(angle);
	sprite.x += (left * cos - top * sin) / scale - left;
	sprite.y += (left * sin + top * cos) / scale - top;
	entry.x = sprite.x;
	entry.y = sprite.y;
}

function measure() {
	var game = PlayState.instance;
	if (!AUTO || settled || game == null || FlxG.state != game || game.subState != null || game.startingSong || game.endingSong) { since = 0; return; }
	var now = Timer.stamp();
	if (since == 0) { since = now; frames = 0; return; }
	frames++;
	if (now - since < 2) return;
	var fps = frames / (now - since);
	since = 0;

	var used = 0.0;
	for (cam in FlxG.cameras.list) if (hasShader(cam)) used = Math.max(used, cam._scrollRect.scrollRect.height);
	if (used == 0) { before = 0; return; }

	if (before > 0 && fps < before * 1.08) {
		// azaltmak işe yaramadı, yavaşlığın nedeni ekran shader'ı değil
		limit = lastLimit;
		settled = true;
		return;
	}
	var wanted = Math.min(60, FlxG.drawFramerate) * 0.9;
	var current = limit > 0 ? Math.min(limit, used) : used;
	if (fps >= wanted || current <= LOWEST) { before = 0; return; }
	before = fps;
	lastLimit = limit;
	limit = Math.max(LOWEST, Math.round(current * 0.75));
}

// dosya yeniden yüklenince eski kopya kendini kapatsın
var run = Math.random();
FlxG.save.data.shaderFixRun = run;

function update() {
	if (FlxG.save.data.shaderFixRun != run) return;
	if (song != PlayState.instance) {
		song = PlayState.instance;
		limit = RESOLUTION;
		cams = [];
		before = 0;
		since = 0;
		settled = false;
	}
	measure();
	for (cam in FlxG.cameras.list)
		if (cam != null && cam.exists && cam.flashSprite != null && cam._scrollRect != null) applyTo(cam);
}
FlxG.signals.postUpdate.add(update);
