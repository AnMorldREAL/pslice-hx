// Friday Night Funkin': Indie Cross -> P-Slice
// Touch controls like V-Slice. P-Slice has such a layout itself (Mobile Options > Hitbox Layout > ARROWS), but it only works together
// with middle scroll and downscroll. This switches them on for the songs of this mod and puts your own options back afterwards.
OLD = null;
function onCreate() {
	var song = PlayState.SONG;
	if (song == null || song.stage != 'indiecross') return;
	if (!isMobile() || getModSetting('touch') == 'Hitbox') return;
	var d = ClientPrefs.data;
	OLD = [d.extraHints, d.hitboxType, d.middleScroll, d.downScroll];
	d.extraHints = 'ARROWS';
	d.hitboxType = 'Hidden';
	d.middleScroll = true;
	d.downScroll = true;
	setVar('icArrows', true);
}
function isMobile() { return buildTarget == 'android' || buildTarget == 'ios'; }
function onDestroy() {
	if (OLD == null) return;
	var d = ClientPrefs.data;
	d.extraHints = OLD[0];
	d.hitboxType = OLD[1];
	d.middleScroll = OLD[2];
	d.downScroll = OLD[3];
	OLD = null;
}
