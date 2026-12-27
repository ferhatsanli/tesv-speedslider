// Speed Slider window (ActionScript 2, Scaleform)
// Papyrus calls: _root.ssSetup(current, min, max, stepMode, stepValue, lang, usingGamepad)
//                _root.ssStep(direction)
// Papyrus reads: _root.ssValue
// Window sends mod events: SpeedSlider_Ready, SpeedSlider_Value (numArg = value, -1 = cancel)

var SW = 1280;
var SH = 720;
var FONT = "$EverywhereMediumFont";
var FONT_BOLD = "$EverywhereBoldFont";

var ssValue = 100;
var ssMin = 100;
var ssMax = 500;
var ssMode = 0;
var ssStepValue = 5;
var ssLang = 1;
var ssPad = 0;
var ssReady = false;
var ssDragging = false;

var TRACK_W = 560;
var TRACK_X = (SW - TRACK_W) / 2;
var PANEL_Y = 400;
var PANEL_H = 200;
var TRACK_Y = PANEL_Y + 112;

function tr(t, e) {
	return (ssLang == 1) ? e : t;
}

function makeText(parent, name, depth, x, y, w, h, size, color, align, bold) {
	var tf = parent.createTextField(name, depth, x, y, w, h);
	tf.embedFonts = true;
	tf.selectable = false;
	tf.antiAliasType = "advanced";
	var fmt = new TextFormat();
	fmt.font = bold ? FONT_BOLD : FONT;
	fmt.size = size;
	fmt.color = color;
	fmt.align = align;
	tf.setNewTextFormat(fmt);
	tf.text = "";
	return tf;
}

function drawRect(mc, x, y, w, h, color, alpha) {
	mc.lineStyle();
	mc.beginFill(color, alpha);
	mc.moveTo(x, y);
	mc.lineTo(x + w, y);
	mc.lineTo(x + w, y + h);
	mc.lineTo(x, y + h);
	mc.lineTo(x, y);
	mc.endFill();
}

function hLine(mc, x1, x2, y, color, alpha) {
	mc.lineStyle(1, color, alpha);
	mc.moveTo(x1, y);
	mc.lineTo(x2, y);
}

// ---------------------------------------------------------------------------
// Build the window (Wait menu look: dark band across the screen, thin lines,
// centered title, slider with gripper, button hints below)
// ---------------------------------------------------------------------------
function buildWindow() {
	var root = _root;

	var bg = root.createEmptyMovieClip("bg", 1);
	var m = {matrixType:"box", x:0, y:PANEL_Y, w:SW, h:PANEL_H, r:Math.PI / 2};
	bg.lineStyle();
	bg.beginGradientFill("linear", [0x000000, 0x000000, 0x000000, 0x000000], [0, 80, 80, 0], [0, 60, 195, 255], m);
	bg.moveTo(0, PANEL_Y);
	bg.lineTo(SW, PANEL_Y);
	bg.lineTo(SW, PANEL_Y + PANEL_H);
	bg.lineTo(0, PANEL_Y + PANEL_H);
	bg.lineTo(0, PANEL_Y);
	bg.endFill();
	hLine(bg, 240, SW - 240, PANEL_Y + 34, 0xFFFFFF, 35);
	hLine(bg, 240, SW - 240, PANEL_Y + PANEL_H - 34, 0xFFFFFF, 35);

	root.titleText = makeText(root, "titleText", 10, 0, PANEL_Y + 44, SW, 34, 24, 0xFFFFFF, "center", true);
	root.valueText = makeText(root, "valueText", 11, 0, PANEL_Y + 74, SW, 30, 20, 0xFFFFFF, "center", false);
	root.minText = makeText(root, "minText", 12, TRACK_X - 130, TRACK_Y - 11, 110, 26, 16, 0xBBBBBB, "right", false);
	root.maxText = makeText(root, "maxText", 13, TRACK_X + TRACK_W + 20, TRACK_Y - 11, 110, 26, 16, 0xBBBBBB, "left", false);
	root.helpText = makeText(root, "helpText", 14, 0, TRACK_Y + 20, SW, 24, 14, 0x999999, "center", false);

	// Track
	var track = root.createEmptyMovieClip("track", 20);
	drawRect(track, TRACK_X - 6, TRACK_Y - 14, TRACK_W + 12, 28, 0x000000, 1); // invisible-ish hit area
	drawRect(track, TRACK_X, TRACK_Y - 2, TRACK_W, 4, 0x666666, 100);
	track.lineStyle(2, 0xCCCCCC, 100);
	track.moveTo(TRACK_X, TRACK_Y - 8);
	track.lineTo(TRACK_X, TRACK_Y + 8);
	track.moveTo(TRACK_X + TRACK_W, TRACK_Y - 8);
	track.lineTo(TRACK_X + TRACK_W, TRACK_Y + 8);

	var fill = root.createEmptyMovieClip("fill", 21);

	// Gripper
	var grip = root.createEmptyMovieClip("grip", 22);
	grip.lineStyle(1, 0x000000, 60);
	grip.beginFill(0xFFFFFF, 100);
	grip.moveTo(0, -12);
	grip.lineTo(7, 0);
	grip.lineTo(0, 12);
	grip.lineTo(-7, 0);
	grip.lineTo(0, -12);
	grip.endFill();
	grip._y = TRACK_Y;

	track.onPress = function() { ssDragging = true; ssMouseUpdate(); };
	grip.onPress = function() { ssDragging = true; ssMouseUpdate(); };

	// Button hints (clickable)
	root.btnApply = makeButton(root, "btnApply", 30, SW / 2 - 300, PANEL_Y + PANEL_H - 30, function() { ssSend(ssValue); });
	root.btnReset = makeButton(root, "btnReset", 31, SW / 2 - 100, PANEL_Y + PANEL_H - 30, function() { ssSend(100); });
	root.btnCancel = makeButton(root, "btnCancel", 32, SW / 2 + 100, PANEL_Y + PANEL_H - 30, function() { ssSend(-1); });
}

function makeButton(parent, name, depth, x, y, handler) {
	var b = parent.createEmptyMovieClip(name, depth);
	drawRect(b, 0, 0, 200, 26, 0x000000, 1);
	b.label = makeText(b, "label", 1, 0, 2, 200, 24, 16, 0xFFFFFF, "center", false);
	b._x = x;
	b._y = y;
	b.onRelease = handler;
	b.onRollOver = function() { this.label.textColor = 0xFFFFFF; this._alpha = 100; };
	b.onRollOut = function() { this._alpha = 80; };
	b._alpha = 80;
	return b;
}

function ssSend(v) {
	if (_global.skse != undefined) {
		skse.SendModEvent("SpeedSlider_Value", "", v);
	}
}

// ---------------------------------------------------------------------------
// Value logic
// ---------------------------------------------------------------------------
function stepSize() {
	var s = (ssMode == 0) ? (ssMax - ssMin) * ssStepValue / 100 : ssStepValue;
	if (!(s >= 1)) {
		s = 1;
	}
	return s;
}

function clampValue(v) {
	if (v < ssMin) return ssMin;
	if (v > ssMax) return ssMax;
	return v;
}

function snapValue(v) {
	var s = stepSize();
	if (v >= ssMax - s / 2) return ssMax;
	var k = Math.round((v - ssMin) / s);
	return clampValue(Math.round(ssMin + k * s));
}

function ssStep(dir) {
	var s = stepSize();
	var k = (ssValue - ssMin) / s;
	// values are rounded to whole numbers, so allow for that rounding
	var e = 0.5 / s + 0.0001;
	if (dir > 0) {
		k = Math.floor(k + e) + 1;
	} else {
		k = Math.ceil(k - e) - 1;
	}
	var v = ssMin + k * s;
	if (dir > 0 && v > ssMax) v = ssMax;
	ssValue = clampValue(Math.round(v));
	refresh();
}

function ssMouseUpdate() {
	var t = (_root._xmouse - TRACK_X) / TRACK_W;
	if (t < 0) t = 0;
	if (t > 1) t = 1;
	ssValue = snapValue(ssMin + t * (ssMax - ssMin));
	refresh();
}

_root.onMouseMove = function() {
	if (ssDragging) {
		ssMouseUpdate();
	}
};
_root.onMouseUp = function() {
	ssDragging = false;
};

function refresh() {
	var t = (ssMax > ssMin) ? (ssValue - ssMin) / (ssMax - ssMin) : 0;
	var gx = TRACK_X + t * TRACK_W;
	_root.grip._x = gx;
	var f = _root.fill;
	f.clear();
	drawRect(f, TRACK_X, TRACK_Y - 2, gx - TRACK_X, 4, 0xFFFFFF, 100);

	_root.titleText.text = tr("Kosma Hizi", "Running Speed");
	_root.valueText.text = tr("Hiz: ", "Speed: ") + ssValue;
	_root.minText.text = String(ssMin);
	_root.maxText.text = String(ssMax);
	_root.helpText.text = (ssPad == 1)
		? tr("Sol / sag ile ayarla", "Adjust with left / right")
		: tr("A / D, ok tuslari ya da fare ile ayarla", "Adjust with A / D, arrow keys or the mouse");

	var kApply = (ssPad == 1) ? "A" : "E";
	var kReset = (ssPad == 1) ? "X" : "R";
	var kCancel = (ssPad == 1) ? "B" : "Tab";
	_root.btnApply.label.text = kApply + ")  " + tr("Uygula", "Apply");
	_root.btnReset.label.text = kReset + ")  " + tr("Sifirla (100)", "Reset (100)");
	_root.btnCancel.label.text = kCancel + ")  " + tr("Iptal", "Cancel");
}

function ssSetup(cur, mn, mx, mode, stepVal, lang, pad) {
	ssMin = Math.round(Number(mn));
	ssMax = Math.round(Number(mx));
	if (ssMin > ssMax) {
		var tmp = ssMin;
		ssMin = ssMax;
		ssMax = tmp;
	}
	if (ssMax <= ssMin) ssMax = ssMin + 1;
	ssMode = Number(mode);
	ssStepValue = Number(stepVal);
	ssLang = Number(lang);
	ssPad = Number(pad);
	ssValue = clampValue(Math.round(Number(cur)));
	ssReady = true;
	refresh();
}

buildWindow();
refresh();

if (_global.skse != undefined) {
	skse.SendModEvent("SpeedSlider_Ready", "", 0);
}
stop();
