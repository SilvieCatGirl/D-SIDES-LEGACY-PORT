import flixel.math.FlxAngle;
import funkin.utils.NoteUtil;

final col = [255, 50, 230];

var colors = newShader('color-BLACK');
colors.setFloat('dist', 0.125);
colors.setFloat('intensity', 1.0);
colors.setFloat('red', 0.0);
colors.setFloat('green', 0.0);
colors.setFloat('blue', 0.0);
colors.setFloat('red2', col[0] / 255);
colors.setFloat('green2', col[1] / 255);
colors.setFloat('blue2', col[2] / 255);

var colorHUD = null;
var glitch = null;
var glitch2 = null;
var chroma = null;
var mosaic = null;

function setupShaders()
{
	colorHUD = newShader('blue');
	colorHUD.setFloat('hue', 1.7);
	colorHUD.setFloat('hueBlend', 0.0);
	colorHUD.setFloat('pix', 0.0001);

	glitch = newShader('glitch');
	glitch.setFloat('GlitchAmount', 0.6);

	glitch2 = newShader('glitch');
	glitch2.setFloat('GlitchAmount', 0.6);

	chroma = newShader('chromaticaberration');
	chroma.setFloat('distortValue', 1.0);

	mosaic = newShader('mosaic');
	mosaic.setFloatArray('uBlocksize', [15, 15]);
}

var pix:Float = 1;

var black:FlxSprite;
var charCam:FlxCamera;
var starCam:FlxCamera;
var stars;
var bitchMode:Bool = false;
var STOPIT = false;

function onCreatePost() {
	if(ClientPrefs.modcharts) loadModchart();
	if(ClientPrefs.lowQuality) return;

	starCam = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(starCam, FlxG.cameras.list.indexOf(camHUD), false);
	starCam.bgColor = 0x0;
	starCam.visible = false;

	charCam = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(charCam, FlxG.cameras.list.indexOf(camHUD), false);
	followingCams.push(charCam);
	charCam.bgColor = 0x0;
	charCam.visible = false;

	black = new FlxSprite().makeGraphic(1280 * 3, 720 * 3, FlxColor.BLACK);
	black.screenCenter();
	black.scrollFactor.set();
	black.alpha = 0.0001;
	add(black);

	stars = new FlxBackdrop(null, FlxAxes.XY, -30, -15);
	stars.frames = Paths.getSparrowAtlas("backgrounds/week4/stars");
	stars.animation.addByPrefix("idle", 'PATTERN', 24, true);
	stars.animation.play('idle');
	stars.color = FlxColor.fromRGB(col[0], col[1], col[2]);
	stars.camera = starCam;
	stars.setScale(0.5, 0.5);
	stars.alpha = 0.3;
	stars.velocity.set(90, 90);
	add(stars);


	if(ClientPrefs.shaders){
		setupShaders();
		camHUD.addShader(colorHUD);

		var barrel = newShader('barrel');
		barrel.setFloat('dis1', -0.5);
		starCam.addShader(barrel);
		starCam.addShader(chroma);
		starCam.addShader(mosaic);
		starCam.addShader(glitch);

		charCam.addShader(colors);
		charCam.addShader(chroma);
		charCam.addShader(glitch2);
	}

	// camHUD.alpha = 0;
	camGame.visible = false;

	modManager.queueFuncOnce(0, () -> {
		camGame.flash(FlxColor.BLACK, 2);

		camGame.zoom = 1.1;
		FlxTween.tween(camGame, {zoom: defaultCamZoom}, 1.3, {ease: FlxEase.quadOut});
		camGame.visible = true;
	});

	modManager.queueFuncOnce(1196, () -> {
		FlxTween.tween(black, {alpha: 1}, 0.1);
	});

	modManager.queueFuncOnce(1200, () -> {
		bitch(true);
		if(ClientPrefs.lowQuality || !ClientPrefs.shaders)
			defaultCamZoom = 0.6;

		if(ClientPrefs.shaders)
			colorHUD.setFloat('hueBlend', 2.0);
	
		starCam.visible = charCam.visible = true;

		camGame.zoom = defaultCamZoom = 0.9;
		snapCamToPos(getCharacterCameraPos(dad).x - 175, getCharacterCameraPos(dad).y + 20, true);
		camZoomingMult = 1.4;

		camHUD.flash(FlxColor.fromRGB(col[0], col[1], col[2]));
		playHUD.alpha = 0;

		boyfriend.visible = false;
	});

	var counter = 1;
	numericForInterval(1200, 1263, 4, (step) -> {
		modManager.queueFuncOnce(step, () -> {
			counter *= -1;

			FlxTween.cancelTweensOf(charCam);
			camGame.scrollAngle = 5 * counter;
			FlxTween.tween(camGame, {scrollAngle: 0}, 0.2, {ease: FlxEase.circOut});

			FlxTween.cancelTweensOf(PlayState.instance);
			defaultCamZoom = camGame.zoom = 0.525;
			FlxTween.tween(PlayState.instance, {defaultCamZoom: 0.65}, 0.3, {ease: FlxEase.quadOut});

			starCam.shake(0.005, 0.2);
			charCam.shake(0.005, 0.2);
		});
	});

	modManager.queueFuncOnce(1264, () -> {
		boyfriend.visible = true;
		dad.visible = false;
		snapCamToPos(getCharacterCameraPos(boyfriend).x + 325, getCharacterCameraPos(boyfriend).y + 20, true);
	});

	var counter = 1;
	numericForInterval(1264, 1311, 4, (step) -> {
		modManager.queueFuncOnce(step, () -> {
			counter *= -1;

			FlxTween.cancelTweensOf(camGame);
			camGame.scrollAngle = 5 * counter;
			FlxTween.tween(camGame, {scrollAngle: 0}, 0.2, {ease: FlxEase.circOut});

			FlxTween.cancelTweensOf(PlayState.instance);
			defaultCamZoom = camGame.zoom = 0.6125;
			FlxTween.tween(PlayState.instance, {defaultCamZoom: 0.7125}, 0.3, {ease: FlxEase.quadOut});

			starCam.shake(0.00325, 0.2);
			charCam.shake(0.00325, 0.2);
		});
	});

	modManager.queueFuncOnce(1311, () -> {
		bitchMode = false;

		FlxTween.cancelTweensOf(PlayState.instance);
		FlxTween.cancelTweensOf(charCam);

		if(ClientPrefs.shaders)
		{
			FlxTween.num(colorHUD.getFloat('hueBlend'), 0.0, 0.3, {
				onUpdate: (t) -> {
					colorHUD.setFloat('hueBlend', t.value);
				}
			});
		}

		dad.visible = true;
		dad.alpha = 0;
		FlxTween.tween(dad, {alpha: 1}, 0.3);

		camGame.visible = true;
		FlxTween.tween(camGame, {scrollAngle: 0}, 0.2, {ease: FlxEase.circOut});

		FlxTween.tween(black, {alpha: 0.001}, 0.3, {startDelay: 0.1});

		FlxTween.tween(charCam, {alpha: 0.001}, 0.3);
		FlxTween.tween(starCam, {alpha: 0.001}, 0.3);

		cameraSpeed = 3;

		FlxTween.tween(PlayState.instance, {defaultCamZoom: 0.645}, 0.3, {ease: FlxEase.bounceOut});
		FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x - 250, y: getCharacterCameraPos(boyfriend).y - 75}, 0.075, {ease: FlxEase.backOut});
		// defaultCamZoom = camGame.zoom = 0.725;
	});

	modManager.queueFuncOnce(1323, () -> {
		cameraSpeed = 1;
		FlxTween.tween(PlayState.instance, {defaultCamZoom: 0.725}, 0.4, {ease: FlxEase.backIn});
		FlxTween.tween(black, {alpha: 1}, 0.4);
	});

	modManager.queueFuncOnce(1328, () -> {
		bitchMode = true;

		for (i in [charCam, starCam])
			FlxTween.tween(i, {alpha: 1}, 0.4);

		if(ClientPrefs.shaders)
		{
			FlxTween.num(colorHUD.getFloat('hueBlend'), 3.0, 0.3, {
				onUpdate: (t) -> {
					colorHUD.setFloat('hueBlend', t.value);
				}
			});
		}

		stars.velocity.set(150, 150);

		FlxTween.cancelTweensOf(PlayState.instance);
		defaultCamZoom = 0.4;
	});

	modManager.queueFuncOnce(1584, () -> {
		FlxTween.tween(camGame, {scrollAngle: 0}, 0.2, {ease: FlxEase.circOut});

		FlxTween.tween(black, {alpha: 0.001}, 0.3, {startDelay: 0.1});

		FlxTween.tween(charCam, {alpha: 0.001}, 0.3);
		FlxTween.tween(starCam, {alpha: 0.001}, 0.3);

		if(ClientPrefs.shaders)
		{
			FlxTween.num(colorHUD.getFloat('hueBlend'), 0.5, 0.3, {
				onUpdate: (t) -> {
					colorHUD.setFloat('hueBlend', t.value);
				}
			});
		}

		playHUD.alpha = 1;

		FlxTween.tween(PlayState.instance, {defaultCamZoom: 0.675}, 0.25, {ease: FlxEase.bounceOut});
		FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x, y: getCharacterCameraPos(dad).y}, 0.3, {
			ease: FlxEase.bounceOut,
			onComplete: () -> {
				isCameraOnForcedPos = false;
			}
		});
	});

	modManager.queueFuncOnce(2060, ()->{
		for(i in fireworks)
		{
			FlxTween.cancelTweensOf(i);
			i.visible = false;
			i.y = 800;
		}
		STOPIT = true;
	});
	// for(i in 2060...2072)
	// 	modManager.queueFuncOnce(i, ()->{ canFirework = false; });

	modManager.queueFuncOnce(2092, ()->{
		canFirework = false;
		
		for(i in [fireworks[0], fireworks[3]])
		{
			i.x -= 150;
			i.color = FlxColor.WHITE;
			i.visible = true;
			i.playAnim('start', true);
		}

		FlxTimer.wait(1.1, ()->{
			fireworks[0].playAnim('mom', true);
			fireworks[3].playAnim('bf', true);
		});	});

	modManager.queueFuncOnce(2096, ()->{
		defaultCamZoom = 0.615;
		camFollow.y -= 85;
		canFirework = false;

		FlxTween.tween(camHUD, {alpha: 0}, 1);
	});
}

function bitch(val) {
	bitchMode = val;

	if (val) {
		camGame.visible = false;

		dad.cameras = boyfriend.cameras = [charCam, camGame];
	}
}

var e = 0;

function onUpdate(elapsed) {
	if(ClientPrefs.lowQuality) return;

	if (bitchMode) {
		stars.alpha = FlxMath.lerp(stars.alpha, ClientPrefs.flashing ? 0 : 0.8, FlxMath.bound(0, 1, elapsed * 6));

		e += elapsed * 0.8;

		if(ClientPrefs.shaders)
		{
			chroma.setFloat('iTime', e);
			chroma.setFloat('distortValue', FlxMath.lerp(chroma.getFloat('distortValue'), 0, FlxMath.bound(0, 1, elapsed * 2.5)));

			glitch.setFloat('iTime', e);
			glitch.setFloat('GlitchAmount', FlxMath.lerp(glitch.getFloat('GlitchAmount'), 0, FlxMath.bound(0, 1, elapsed * 2.5)));

			glitch2.setFloat('iTime', e);
			glitch2.setFloat('GlitchAmount', glitch.getFloat('GlitchAmount') * 0.3);

			pix = FlxMath.lerp(pix, 1, FlxMath.bound(elapsed * 6, 0, 1));
			mosaic.setFloatArray('uBlocksize', [pix, pix]);
		}
	}

	charCam.scrollAngle = camGame.scrollAngle;
}

var lastFirework = 0;
function onBeatHit() {
	if(ClientPrefs.lowQuality) return;
	if (bitchMode) {
		stars.alpha = 1.0;
		pix = 6;

		if(ClientPrefs.shaders)
		{
			glitch.setFloat('GlitchAmount', 0.45);
			chroma.setFloat('distortValue', 3);
		}
	} 
	
	if(canFirework && !STOPIT)
	{
		canFirework = false;
		lastFirework = FlxG.random.int(0, fireworks.length - 1, [lastFirework]);
		firework = fireworks[lastFirework];
		
		final choice = FlxG.random.int(0,3);
		firework.visible = true;
		firework.color = NoteUtil.defaultColors[choice].r;
		firework.playAnim('start', true);
		FlxTimer.wait(1.1, ()->{
			firework.playAnim(choice+1, true);
			FlxTimer.wait(0.3, ()->{canFirework = !STOPIT;});
		});
	}
}

function loadModchart() {
	modManager.setValue("suddenOffset", 1.3);
	modManager.setValue("spiralZPeriod", 0.7);
	modManager.setValue("spiralXPeriod", 0.7);

	for (i in 0...4) {
		modManager.setValue('alpha$i', 1);
		modManager.setValue('confusion$i', -22.5 * i);

		modManager.queueSet(12 + (i / 2), 'alpha$i', 0);
		modManager.queueEase(12 + (i / 2), 13 + (i / 2), 'confusion$i', 0, 'quadOut');
	}

	var flip = 1;
	numericForInterval(16, 125, 16, (step) -> {
		flip *= -1;

		modManager.queueEase(step + 3, step + 13, "flip", -0.225, 'quadIn');
		modManager.queueEase(step + 13, step + 15.5, "flip", 0, 'circOut');

		for (i in 0...4) {
			modManager.queueEase(step + 3, step + 13, 'confusion$i', (15 + (i * 1.5)) * flip, 'quartIn');
			modManager.queueEase(step + 13, step + 15.5, 'confusion$i', 0, 'bounceOut');
		}
	});

	modManager.queueSet(126, "stretch", 0.3);

	modManager.queueSet(127, "stretch", 0.0);
	modManager.queueSet(127, "squish", 0.3);

	modManager.queueSet(128, "squish", 0.0);
	modManager.queueSet(128, "mini", -0.3);
	modManager.queueEase(128, 131, "mini", 0, 'circOut');

	modManager.queueEase(138, 144, "mini", -0.125, "quadIn");
	modManager.queueEase(138, 144, "transformZ", 0.125, "quadIn");

	modManager.queueSet(144, "localrotateY", FlxAngle.TO_RAD * 360);
	modManager.queueEase(144, 148, "localrotateY", 0, 'elasticOut');
	modManager.queueEase(144, 148, "mini", 0, 'elasticOut');
	modManager.queueEase(144, 148, "transformZ", 0, 'elasticOut');

	numericForInterval(144, 272, 4, (step) -> {
		bounce(step);
	});

	modManager.queueEase(272, 276, "transformX", 0, 'quadOut');
	modManager.queueEase(272, 336, "drunk", 0.7, 'quadInOut');
	modManager.queueEase(272, 336, "tipsy", 0.675, 'quadInOut');

	modManager.queueEase(390, 400, "opponentSwap", 0.5, 'quadInOut');
	modManager.queueEase(390, 400, "alpha", 0.8, 'quadInOut', 1);

	modManager.queueSet(400, "localrotateZ", FlxAngle.TO_RAD * 22.5);
	modManager.queueSet(400, "confusion", 22.5);
	modManager.queueSet(400, "reverse", 1, 1);

	modManager.queueSet(404, "localrotateZ", FlxAngle.TO_RAD * -22.5);
	modManager.queueSet(404, "confusion", -22.5);

	modManager.queueSet(408, "localrotateZ", 0);
	modManager.queueSet(408, "confusion", 0);
	modManager.queueSet(408, "localrotateY", FlxAngle.TO_RAD * 22.5);

	modManager.queueSet(411, "tipsy", 0);
	modManager.queueSet(411, "drunk", 0);
	modManager.queueSet(411, "localrotateY", FlxAngle.TO_RAD * -45);
	modManager.queueSet(414, "localrotateY", FlxAngle.TO_RAD * 45 * 0.5);
	modManager.queueSet(415, "localrotateY", FlxAngle.TO_RAD * 22.5 * -0.25);
	modManager.queueSet(416, "localrotateY", 0);
	modManager.queueSet(417, "flip", 1);
	modManager.queueSet(418, "flip", 0);
	modManager.queueSet(418, "invert", 1);
	modManager.queueSet(420, "invert", 0);

	modManager.queueSet(424, "stretch0", 0.3);
	modManager.queueSet(424, "squish1", 0.3);
	modManager.queueSet(424, "stretch2", 0.3);
	modManager.queueSet(424, "squish3", 0.3);

	modManager.queueSet(427, "stretch0", 0.0);
	modManager.queueSet(427, "squish0", 0.3);

	modManager.queueSet(427, "stretch1", 0.3);
	modManager.queueSet(427, "squish1", 0.0);

	modManager.queueSet(427, "stretch2", 0.0);
	modManager.queueSet(427, "squish2", 0.3);

	modManager.queueSet(427, "stretch3", 0.3);
	modManager.queueSet(427, "squish3", 0.0);

	for (i in 0...4) {
		modManager.queueSet(430, 'confusion$i', 360);

		modManager.queueEase(430 + (i / 2), 431 + (i / 2), 'confusion$i', 0, 'elasticOut');
		modManager.queueEase(430 + (i / 2), 431 + (i / 2), 'stretch$i', 0, 'elasticOut');
		modManager.queueEase(430 + (i / 2), 431 + (i / 2), 'squish$i', 0, 'elasticOut');
	}
	modManager.queueEase(430, 432, "alpha", 0, 'quadOut', 1);
	modManager.queueEase(430, 432, "opponentSwap", -0.075, 'quadOut');
	modManager.queueEase(430, 432, "reverse", 0, 'quadOut');
	modManager.queueEase(430, 432, "transformY", ClientPrefs.downScroll ? 55 : -35, 'quadOut');

	numericForInterval(432, 687, 4, (step) -> {
		bang(step);
	});

	modManager.queueFunc(430, 688 + 12, (event, step) -> {
		var prog = 0;
		var inLen = 2;
		var outLen = 12;
		var localStep = step - (428 - 4);
		var endStep = 688 - 428;

		if (localStep <= inLen)
			prog = localStep / inLen;
		else if (localStep >= endStep + outLen)
			prog = 0;
		else if (localStep >= endStep)
			prog = 1 - ((localStep - endStep) / outLen);
		else
			prog = 1;

		final s = FlxMath.fastSin(Math.PI * 0.5 * (step / 2));
		final c = FlxMath.fastCos(Math.PI * 0.5 * (step / 2));

		modManager.setValue("transformX", c * 15 * prog, 0);
		modManager.setValue("transformX", c * -15 * prog, 1);
		modManager.setValue("transformY-a", -Math.abs(s * 45 * prog));

		final rad = (c / 7) * prog;

		modManager.setValue("localrotateZ", rad, 0);
		modManager.setValue("confusion", rad / FlxAngle.TO_RAD, 0);

		modManager.setValue("localrotateZ", -1 * rad, 1);
		modManager.setValue("confusion", -1 * rad / FlxAngle.TO_RAD, 1);
	});

	modManager.queueEase(700, 704, "transformX", 0, 'quadInOut');
	modManager.queueEase(700, 704, "transformY-a", 0, 'quadInOut');
	modManager.queueEase(700, 704, "confusion", 0, 'quadInOut');
	modManager.queueEase(700, 704, "localrotateZ", 0, 'quadInOut');

	modManager.queueEase(688, 700, "tipsy", 0.2, 'quadInOut');
	modManager.queueEase(688, 700, "drunk", 0.2, 'quadInOut');
	modManager.queueEase(688, 700, "tornado", 0.6, 'quadInOut');
	modManager.queueEase(688, 700, "spiralZ", 0.8, 'quadInOut');
	modManager.queueEase(688, 700, "localrotateX", 45 * FlxAngle.TO_RAD * (ClientPrefs.downScroll ? -1 : 1), 'quadInOut');

	modManager.queueEase(688, 700, "sudden", 1.0, 'quadInOut');
	modManager.queueEase(688, 700, "transformY", ClientPrefs.downScroll ? 50 : -50, 'quadInOut');
	modManager.queueEase(688, 700, "opponentSwap", 0, 'quadInOut');

	numericForInterval(816, 943, 4, (step) -> {
		bounce(step);
	});

	modManager.queueSet(944, "localrotateY", FlxAngle.TO_RAD * 360);
	modManager.queueEase(944, 948, "localrotateY", 0, 'elasticOut');

	for (i in [
		'localrotateX',
		'tipsy',
		'drunk',
		'tornado',
		'spiralZ',
		'sudden',
		'transformY',
		'transformZ'
	])
		modManager.queueEase(944, 948, i, 0, 'bounceOut');

	var h = 1.5;
	numericForInterval(944, 1176, 16, (step) -> {
		final isReverse = Math.floor(step / 16) % 2 == 1;

		for (i in 0...4) {
			final ID = isReverse ? (3 - i) : i;

			final start = (step + (1.7 * ID));
			final end = (step + (5.2 + (2.8 * ID)));
			final half = (start + end) / 2;

			modManager.queueSet(step, 'confusion$ID', 360);
			modManager.queueEase(start, end, 'confusion$ID', 0, 'backInOut');

			modManager.queueEase(start, half, 'mini${ID}X', -0.3, 'quintIn');
			modManager.queueEase(half, end, 'mini${ID}X', 0.0, 'quadOut');
			modManager.queueEase(start, half, 'mini${ID}Y', -0.3, 'quintIn');
			modManager.queueEase(half, end, 'mini${ID}Y', 0.0, 'quadOut');
		}

		modManager.queueEase(step, step + 8, 'flip', -0.1, 'quadIn');
		modManager.queueEase(step + 8, step + 13.5, 'flip', 0.0, 'circOut');
		modManager.queueEase(step, step + 8, 'drunk', 0.3, 'quadIn');
		modManager.queueEase(step + 8, step + 13.5, 'drunk', 0.0, 'backOut');

		modManager.queueEase(step, step + 8, 'xmod', 0.5, 'quadIn');
		modManager.queueEase(step + 8, step + 16, 'xmod', 1.0, 'quadOut');

		modManager.queueEase(step, step + 8, 'hidden', 0.5, 'quartInOut');
		modManager.queueEase(step + 8, step + 16, 'hidden', 0.0, 'quartInOut');

		modManager.queueEase(step, step + 8, 'tornado', -0.6, 'quadIn');
		modManager.queueEase(step + 8, step + 16, 'tornado', 0.0, 'quadOut');
		// modManager.queueEase(step + 8, step + 13.5, 'hidden', 0.0, 'circOut');
	});

	modManager.queueEase(1196, 1198, "boost", 0);
	modManager.queueEase(1196, 1198, "alpha", 1);

	modManager.queueSet(1200, "alpha", 0, 1);
    
	var fuck = -1;
	numericForInterval(1200, 1311, 4, (step) -> {
		fuck *= -1;

		modManager.queueSet(step, "localrotateZ", (FlxAngle.TO_RAD * 15) * fuck);
		modManager.queueSet(step, "confusion", 15 * fuck);

		modManager.queueEase(step, step + 3.2, 'localrotateZ', (FlxAngle.TO_RAD * 8) * fuck, 'quartOut');
		modManager.queueEase(step, step + 3.2, 'confusion', 8 * fuck, 'quartOut');

		modManager.queueSet(step, "mini", -0.4);
		modManager.queueSet(step, "brake", 0.8);
		modManager.queueSet(step, "tornado", 1.1);
        modManager.queueSet(step, "spiralX", 1.1);


		modManager.queueSet(step, "xmod", 1.3);
		modManager.queueEase(step, step + 3, "xmod", 1.0, 'circOut');

		for (i in ['tornado', 'brake', 'mini', 'spiralX'])
			modManager.queueEase(step, step + 3.5, i, 0, 'quadOut');
	});

	modManager.queueEase(1256, 1260, "alpha", 1, 'linear', 1);
	modManager.queueEase(1256, 1260, "alpha", 0, 'linear', 0);

	modManager.queueEase(1312, 1316, "xmod", 1.0, 'quadOut');
	modManager.queueEase(1312, 1316, "spiralX", 0, 'quadOut');
	modManager.queueEase(1312, 1316, "localrotateZ", 0, 'quadOut');
	modManager.queueEase(1312, 1316, "confusion", 0, 'quadOut');

	modManager.queueEase(1315, 1328, "opponentSwap", 1.0, 'quartInOut');
	modManager.queueEase(1324, 1328, "alpha", 0.6, 'linear', 1);
	modManager.queueEase(1324, 1328, "reverse", 1, 'bounceOut', 1);

	/*
		if anyone accuses me of ai'ing this math i will lose my mind
		i promise you i wrote this shit myself. i whipped out good old desmos
		https://x.com/DuskieWhy/status/2108379297979551809?s=20
		i put my blood cum sweat and tears into this modchart if you accuse me of ai'ing my math i will kill you
	 */
	var e = 0;
	modManager.queueFunc(1328, 1584, (ev, step) -> {
		e += FlxG.elapsed;

		final speed = 2;
		final t = e * speed;

		final formuler = (Math.sin(t - (1.5 * Math.PI)) / 2) + 1 / 2;
		final formuler2 = Math.sin(t) * 0.125;
		final formuler3 = Math.sin(t) * -0.125;

		modManager.setValue("opponentSwap", formuler);
		modManager.setValue("transformZ", formuler2, 0);
		modManager.setValue("transformZ", formuler3, 1);
	});

	var flip = 1;
	numericForInterval(1328, 1584, 4, (step) -> {
		flip *= -1;
		modManager.queueEase(step, step + 3, "transformX", 15 * flip, 'circOut');

		modManager.queueSet(step, "confusion", 15 * flip);
		modManager.queueEase(step, step + 3, "confusion", 0, 'circOut');

		modManager.queueSet(step, "localrotateZ", (15 * FlxAngle.TO_RAD) * flip);
		modManager.queueEase(step, step + 3, "localrotateZ", 0, 'circOut');

		modManager.queueSet(step, "stretch", 0.3);
		modManager.queueEase(step, step + 3, "stretch", 0, 'circOut');

		modManager.queueSet(step, "xmod", 0.5);
		modManager.queueEase(step, step + 3, "xmod", 1.0, 'circOut');
	});

	for (i in ['opponentSwap', 'transformZ', 'alpha'])
		modManager.queueEase(1584, 1590, i, 0, 'quadInOut');

	modManager.queueEase(1582, 1584, "beat", 0.5);

	var counter = -1;
	numericForInterval(1584, 1839, 16, (step) -> {
		counter++;
		if (counter > 1)
			counter = 0;

		modManager.queueSet(step, "flip", -0.2);
		modManager.queueSet(step, "mini", -0.2);
		for (i in ['flip', 'mini'])
			modManager.queueEase(step, step + 3, i, 0, 'circOut');

		modManager.queueSet(step + 4, 'localrotateZ', FlxAngle.TO_RAD * 11);
		modManager.queueSet(step + 4, 'tipsy', 1.4);
		modManager.queueSet(step + 4, "flip", 0.1);
		modManager.queueSet(step + 4, "mini", 0.3);
		modManager.queueSet(step + 4, "brake", 0.8);
		for (i in ['flip', 'mini', 'tipsy', 'brake', 'localrotateZ'])
			modManager.queueEase(step + 4, step + 8, i, 0, 'circOut');

		modManager.queueSet(step + 6, "flip", -0.2);
		modManager.queueSet(step + 6, "mini", -0.2);
		for (i in ['flip', 'mini'])
			modManager.queueEase(step + 6, step + 9, i, 0, 'circOut');

		modManager.queueSet(step + 10, "flip", 0.2);
		modManager.queueSet(step + 10, "mini", 0.2);
		for (i in ['flip', 'mini'])
			modManager.queueEase(step + 10, step + 12, i, 0, 'circOut');

		modManager.queueSet(step + 12, 'localrotateZ', FlxAngle.TO_RAD * -11);
		modManager.queueSet(step + 12, 'tipsy', -1.4);
		modManager.queueSet(step + 12, "flip", -0.1);
		modManager.queueSet(step + 12, "mini", -0.3);
		modManager.queueSet(step + 12, "brake", 0.8);
		for (i in ['flip', 'mini', 'tipsy', 'brake', 'localrotateZ'])
			modManager.queueEase(step + 12, step + 16, i, 0, 'circOut');

		if (counter == 1) {
			modManager.queueSet(step + 14, "flip", 0.2);
			modManager.queueSet(step + 14, "mini", 0.2);
			for (i in ['flip', 'mini'])
				modManager.queueEase(step + 14, step + 16, i, 0, 'circOut');
		}
	});

	modManager.queueSet(1840, "suddenOffset", 1.3);
	modManager.queueEase(1840, 1848, "beat", 0.0, 'circOut');
	modManager.queueEase(1840, 1848, "spiralZ", 0.7, 'circOut');
	modManager.queueEase(1840, 1848, "transformY", ClientPrefs.downScroll ? 100 : -100, 'circOut');
	modManager.queueEase(1840, 1848, "opponentSwap", -0.15, 'circOut');
	modManager.queueEase(1840, 1848, "transformZ", -0.3, 'circOut');
	modManager.queueEase(1840, 1848, "sudden", 1.0, 'circOut');

	modManager.queueEase(1840, 1844, "reverse", 0, 'quadOut');

	numericForInterval(1840, 2095, 16, (step) -> {
		final isReverse = Math.floor(step / 16) % 2 == 1;

		for (i in 0...4) {
			final ID = isReverse ? (3 - i) : i;

			final start = (step + (1.7 * ID));
			final end = (step + (5.2 + (2.8 * ID)));
			final half = (start + end) / 2;

			modManager.queueSet(step, 'confusion$ID', 360);
			modManager.queueEase(start, end, 'confusion$ID', 0, 'backInOut');

			modManager.queueEase(start, half, 'mini${ID}X', -0.3, 'quintIn');
			modManager.queueEase(half, end, 'mini${ID}X', 0.0, 'quadOut');
			modManager.queueEase(start, half, 'mini${ID}Y', -0.3, 'quintIn');
			modManager.queueEase(half, end, 'mini${ID}Y', 0.0, 'quadOut');
		}

		modManager.queueEase(step, step + 8, 'flip', -0.1, 'quadIn');
		modManager.queueEase(step + 8, step + 13.5, 'flip', 0.0, 'circOut');
		modManager.queueEase(step, step + 8, 'drunk', 0.3, 'quadIn');
		modManager.queueEase(step + 8, step + 13.5, 'drunk', 0.0, 'backOut');

		modManager.queueEase(step, step + 8, 'boost', 0.6, 'quadIn');
		modManager.queueEase(step + 8, step + 13.5, 'boost', 0.2, 'circOut');
	});

	modManager.queueSet(2096, "localrotateY", FlxAngle.TO_RAD * 360);
	modManager.queueEase(2096, 2102, "localrotateY", 0, 'quadOut');
	modManager.queueEase(2096, 2100, "alpha", 1);
}

final scale_amnt = 0.7;
var fuck = 1;

function bang(step) {
	fuck *= -1;

	modManager.queueSet(step, "drunk", 0.8);
	modManager.queueSet(step, "tornado", 1.6 * fuck);
	modManager.queueSet(step, "xmod", 0.6);

	for (i in ['drunk', 'tornado'])
		modManager.queueEase(step, step + 3.5, i, 0, 'quadOut');
	modManager.queueEase(step, step + 3.5, 'xmod', 1.0, 'quadOut');

	modManager.queueSet(step, "mini", -0.1);
	modManager.queueEase(step, step + 3.5, "mini", 0, 'circOut');

	modManager.queueSet(step, "flip", -0.2);
	modManager.queueEase(step, step + 3.5, "flip", 0, 'quadOut');

	modManager.queueSet(step, "transformZ", 0.0);
	modManager.queueEase(step, step + 3.5, "transformZ", -0.2, 'quadOut');

	switch (fuck) {
		case 1:
			modManager.queueSet(step, "stretch0", 0.0);
			modManager.queueSet(step, "squish0", scale_amnt);

			modManager.queueSet(step, "stretch1", scale_amnt);
			modManager.queueSet(step, "squish1", 0.0);

			modManager.queueSet(step, "stretch2", 0.0);
			modManager.queueSet(step, "squish2", scale_amnt);

			modManager.queueSet(step, "stretch3", scale_amnt);
			modManager.queueSet(step, "squish3", 0.0);
		case -1:
			modManager.queueSet(step, "stretch0", scale_amnt);
			modManager.queueSet(step, "squish0", 0.0);

			modManager.queueSet(step, "stretch1", 0.0);
			modManager.queueSet(step, "squish1", scale_amnt);

			modManager.queueSet(step, "stretch2", scale_amnt);
			modManager.queueSet(step, "squish2", 0.0);

			modManager.queueSet(step, "stretch3", 0.0);
			modManager.queueSet(step, "squish3", scale_amnt);
	}

	for (i in 0...4) {
		modManager.queueEase(step + 1 / 2, step + 3.2, 'stretch$i', 0, 'circOut');
		modManager.queueEase(step + 1 / 2, step + 3.2, 'squish$i', 0, 'circOut');
	}
}

var flip = 1;

function bounce(step) {
	flip *= -1;
	modManager.queueEase(step, step + 3, "transformX", 15 * flip, 'circOut');

	modManager.queueSet(step, "confusion", 15 * flip);
	modManager.queueEase(step, step + 3, "confusion", 0, 'circOut');

	modManager.queueSet(step, "stretch", 0.3);
	modManager.queueEase(step, step + 3, "stretch", 0, 'circOut');
}

function numericForInterval(start, end, interval, func) {
	var index = start;
	while (index < end) {
		func(index);
		index += interval;
	}
}
