import funkin.objects.nodes.UniformNode;
import funkin.backend.DebugDisplay;
import funkin.utils.CameraUtil;
import flixel.util.FlxStringUtil;
import flixel.util.FlxDestroyUtil;

var maxMem = 0;
var fps:FlxText;
var fps2:FlxText;
var mem1:FlxText;
var mem2:FlxText;
var grp = [];

function onLoad() {
	fps = cnTxt(9, 8, '60', 19);
	fps2 = cnTxt(10, 13.5, 'FPS', 12);

	mem1 = cnTxt(9, 32, '0.0 MB', 12);
	mem2 = cnTxt(9, 32, '0.0 MB', 12);
	mem2.alpha = 0.5;

	watermark = cnTxt(9, 48, 'Luis Engine v1.0.1 (Experimental Build)\nCommit 6767 (g0obyR4m)', 12);
}

function cnTxt(x:Float, y:Float, text:String, size:Int) {
	var text = new FlxText(x, y, 0, text);
	text.setFormat(Paths.font("codename.ttf"), size, FlxColor.WHITE, FlxTextAlign.LEFT);

	var un = new UniformNode(text);

	add(text);
	add(un);
	grp.push(text);

	return text;
}

function fuckyou() {
	return FlxG.random.float(100000, 1000000);
}

var fakeshit = 0;

function onUpdate(e) {
	DebugDisplay.instance.visible = DebugDisplay.instance.canUpdate = false;
	DebugDisplay.instance.displayType = 0;

	fps.text = DebugDisplay.instance.currentFPS;
	fps2.x = fps.x + fps.width;
	fps2.y = fps.y + fps.height - fps2.height;

	if (FlxG.random.bool(10))
		fakeshit += fuckyou();

	final _mem = DebugDisplay.instance.gcMemory + fakeshit;
	if (_mem > maxMem)
		maxMem = _mem;

	mem1.text = FlxStringUtil.formatBytes(_mem);
	mem2.text = ' / ${FlxStringUtil.formatBytes(maxMem)}';
	mem2.setPosition(mem1.x + mem1.width, mem1.y);

	if (grp.length > 0) {
		for (i in grp)
			i.camera = CameraUtil.lastCamera;
	}
}

function onDestroy() {
	for (i in grp)
		i = FlxDestroyUtil.destroy(i);

	DebugDisplay.instance.visible = DebugDisplay.instance.canUpdate = true;
}

//bro... do not make fun of the luis engine devs, this engine war gets serious!!
//theyll start filling you with eggs in the luis engine server...