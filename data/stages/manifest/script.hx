import funkin.backend.Conductor;
import funkin.objects.Bopper;
import openfl.filters.ShaderFilter;
import funkin.utils.MathUtil;

var bgFuck = [];
var bg1 = [];
var bg2 = [];
var black;
var intro = true;

var sat = null;
var sat2 = null;
var sat3 = null;
var sat2Bg = null;
var goldShader = null;

function setupShaders()
{
	sat = newShader('colorcorrection');
	sat.setFloat('brightness', -0.3);
	sat.setFloat('contrast', 1);
	sat.setFloat('saturation', 0);

	sat2 = newShader('color-BLACK');
	sat2.setFloat('dist', 0.525);
	sat2.setFloat('intensity', 1);
	sat2.setFloat('red', 0.9);
	sat2.setFloat('green', 0.9);
	sat2.setFloat('blue', 0.9);
	sat2.setFloat('red2', 0.0);
	sat2.setFloat('green2', 0.0);
	sat2.setFloat('blue2', 0.0);

	sat3 = newShader('colorcorrection');
	sat3.setFloat('brightness', 0);
	sat3.setFloat('contrast', 1);
	sat3.setFloat('saturation', 1);

	sat2Bg = newShader('color-BLACK');
	sat2Bg.setFloat('dist', 0.525);
	sat2Bg.setFloat('intensity', 1);
	sat2Bg.setFloat('red', 0.9);
	sat2Bg.setFloat('green', 0.9);
	sat2Bg.setFloat('blue', 0.9);
	sat2Bg.setFloat('red2', 0.0);
	sat2Bg.setFloat('green2', 0.0);
	sat2Bg.setFloat('blue2', 0.0);

	goldShader = newShader('color-replace');
	goldShader.data.uReplaceColor.value = [252 / 255, 230 / 255, 80 / 255, 1];
	goldShader.data.uReplaceBorder.value = [100 / 255, 60 / 255, 0 / 255, 0.5];
	goldShader.setFloat('uAlpha', 0.0);
}

final directions = ['left', 'down', 'up', 'right'];
var spitGrp = new FlxTypedGroup();

function onLoad() {
	if(ClientPrefs.shaders)
		setupShaders();
	skipCountdown = intro;

	sky = new FlxSprite(-520, -400).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/sky'));
	sky.scrollFactor.set(0.1, 0.1);
	sky.scale.set(1.1, 1.1);
	add(sky);

	sun = new FlxSprite(-350, -400).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/sun'));
	sun.scrollFactor.set(0.1125, 0.1125);
	sun.scale.set(1.1, 1.1);
	add(sun);

	tower1 = new FlxSprite(-220, -140).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/tower1'));
	tower1.scrollFactor.set(0.2, 0.2);
	tower1.scale.set(1.1, 1.1);
	add(tower1);

	bridge = new FlxSprite(-40, -50).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/bridge'));
	bridge.scrollFactor.set(0.3, 0.3);
	bridge.scale.set(1.1, 1.1);
	add(bridge);

	tower2 = new FlxSprite(-150, 20).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/tower2'));
	tower2.scrollFactor.set(0.33, 0.33);
	tower2.scale.set(1.3, 1.3);
	add(tower2);

	light = new FlxSprite(-480, 90).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/poop'));
	light.scrollFactor.set(0.5, 0.5);
	light.scale.set(1.1, 1.1);
	light.blend = BlendMode.ADD;
	light.alpha = intro ? 0.0001 : 1;
	add(light);

	tower3 = new FlxSprite(-350, -200).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/tower3'));
	tower3.scrollFactor.set(0.4, 0.4);
	tower3.scale.set(1.1, 1.1);
	add(tower3);

	floor = new FlxSprite(-600, -290).loadGraphic(Paths.image('backgrounds/dusk/manifest/1/stage'));
	floor.scale.set(1.25, 1.25);
	add(floor);

	var spit = new Bopper();
	setupSpit(spit);
	spit.alpha = 0.001;
	spitGrp.add(spit);

	spitGrp.zIndex = 999;
	add(spitGrp);

	bgFuck = [bridge, tower2, tower3, floor];
	for (i in bgFuck)
		i.alpha = intro ? 0.001 : 1;

	// bg1 = [sky, sun, tower1, bridge, tower2, light, tower3, floor];
	// for(i in bg1)
	// 	i.visible = false;

	sky2 = new FlxSprite(-540, -550).loadGraphic(Paths.image('backgrounds/dusk/manifest/2/sky'));
	sky2.scrollFactor.set(0.4, 0.4);
	sky2.scale.set(1.35, 1.35);
	add(sky2);

	ground = new FlxSprite(-720, -300).loadGraphic(Paths.image('backgrounds/dusk/manifest/2/debris'));
	ground.scale.set(1.4, 1.4);
	add(ground);

	bg2 = [sky2, ground];
	for (i in bg2)
		i.visible = false;

	if(ClientPrefs.flashing)
	{
		yellow = new FlxSprite().makeGraphic(2500,2000, FlxColor.fromRGB(255,230,80));
		yellow.scrollFactor.set();
		yellow.screenCenter();
		yellow.blend = BlendMode.DARKEN;
		yellow.zIndex = 999;
		yellow.alpha = 0.001;
		add(yellow);
	}

	black = new FlxSprite().makeGraphic(3000, 3000, FlxColor.BLACK);
	black.alpha = 0.001;
	black.scrollFactor.set();
	black.screenCenter();
	add(black);

	if(ClientPrefs.shaders)
		camGame.addShader(sat3);
}

function setupSpit(spit) {
	spit.frames = (Paths.getSparrowAtlas('characters/Dusk/manifest/spit'));
	for (thing in directions)
		spit.addAnimByPrefix(thing, thing, 24, false);

	spit.onAnimationFinish.add(() -> {
		spit.kill();
	});
}

final positions = [[-750, 130], [-140, 290], [-290, 100], [85, 190]];

function opponentNoteHit(note) {
	if (note.isSustainNote || dad.curCharacter != 'mani2')
		return;

	final dir = directions[note.noteData];

	var spit = spitGrp.recycle(Bopper);
	setupSpit(spit);
	spitGrp.add(spit);

	spit.playAnim(dir);
	spit.setPosition(dad.x + positions[note.noteData][0], dad.y + positions[note.noteData][1]);
}

function onSpawnNotePost(note)
	if (note.lane == 1)
		note.setCustomColor([0xFFf8c617, FlxColor.WHITE, 0xFFd9940b]);

function onSongStart() {
	if (intro) {
		if(ClientPrefs.shaders)
		{
			camGame.addShader(sat);

			dad.useRenderTexture = boyfriend.useRenderTexture = true;
			boyfriend.shader = dad.shader = gf.shader = goldShader;

			goldShader.setFloat('uBlackMax', 0.3);
			goldShader.setFloat('uBlackMin', 0.0);
		}

		modManager.setValue("alpha", 1, 1);
		playHUD.alpha = 0;

		camHUD.alpha = 0.001;

		camGame.flash(FlxColor.BLACK, 15);
		camGame.zoom = 1.4;
		snapCamToPos(650, -4400, true);
		camGame.visible = true;

		for (i in bgFuck)
			i.visible = false;

		FlxTween.tween(camFollow, {y: -2250}, 13, {startDelay: 2, ease: FlxEase.quartInOut});
		FlxTween.tween(camGame, {zoom: 0.7}, 18, {ease: FlxEase.quadInOut});
	}
}

function onCreatePost() {
	addCharacterToList('mani2', 1);

	fuck = new FlxSprite().makeGraphic(1280, 720, 0xFFf8c617);
	fuck.camera = camOther;
	fuck.alpha = 0.0001;
	fuck.blend = BlendMode.ADD;
	add(fuck);

	if (intro) {
		modManager.queueFuncOnce(124, () -> {
			camGame.visible = false;
		});
		modManager.queueFuncOnce(128, () -> {
			sky.visible = sun.visible = tower1.visible = false;
			for (i in bgFuck) {
				if(ClientPrefs.shaders)
					i.shader = sat2Bg;
	
				i.visible = true;
			}

			camGame.zoom = defaultCamZoom = 1.1;
			camGame.flash(FlxColor.BLACK, 3);
			camGame.visible = true;
			if(ClientPrefs.shaders)
			{
				camGame.removeShader(sat);

				FlxTween.num(0, 1, 4, {
					ease: FlxEase.quadOut,
					onUpdate: (t) -> {
						goldShader.setFloat('uAlpha', t.value);
					}
				});
			}

			FlxTween.tween(floor, {alpha: 1}, 6, {ease: FlxEase.quadOut});

			FlxTween.num(1.1, 0.8, 10, {
				ease: FlxEase.quadOut,
				onUpdate: (t) -> {
					defaultCamZoom = t.value;
				}
			});

			FlxTween.cancelTweensOf(camGame);
			FlxTween.cancelTweensOf(camFollow);
			snapCamToPos(getCharacterCameraPos(dad).x - 200, getCharacterCameraPos(dad).y - 150, true);

			dad.alpha = 0.7;
			FlxTween.tween(dad, {alpha: 1}, 7);

			FlxTween.tween(camFollow, {y: getCharacterCameraPos(dad).y + 50}, 10, {ease: FlxEase.circOut});
		});

		modManager.queueFuncOnce(192, () -> {
			FlxTween.tween(tower3, {alpha: 1}, 8);

			FlxTween.tween(camHUD, {alpha: 1}, 5, {startDelay: 4});
		});

		modManager.queueFuncOnce(256, () -> {
			boyfriend.alpha = 0.7;
			FlxTween.tween(boyfriend, {alpha: 1}, 7);

			FlxTween.num(0.8, 0.6, 10, {
				ease: FlxEase.quadOut,
				onUpdate: (t) -> {
					defaultCamZoom = t.value;
				}
			});
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x, y: getCharacterCameraPos(boyfriend).y}, 10, {ease: FlxEase.quadInOut});

			FlxTween.tween(tower2, {alpha: 1}, 8);
		});

		modManager.queueFuncOnce(320, () -> {
			FlxTween.tween(bridge, {alpha: 1}, 8);
		});

		modManager.queueFuncOnce(380, () -> {
			camGame.visible = false;

			sky.visible = sun.visible = tower1.visible = true;
			for (i in bgFuck) {
				i.shader = null;
				i.alpha = 1;
			}
			light.alpha = 1;
			dad.shader = boyfriend.shader = gf.shader = null;

			defaultCamZoom = 0.6;
			snapCamToPos(getCharacterCameraPos(dad).x, getCharacterCameraPos(dad).y, true);
		});

		modManager.queueFuncOnce(384, () -> {
			fuck.alpha = 1;
			FlxTween.tween(fuck, {alpha: 0}, 0.5);

			camGame.visible = true;
			camGame.zoom += 0.8;
			isCameraOnForcedPos = false;

			modManager.setValue("alpha", 0, 1);
			playHUD.alpha = 1;
		});
	}

	if(ClientPrefs.shaders)
	{
		modManager.queueFuncOnce(385, () -> {
			camGame.addShader(sat2);
			sat2.setFloat('dist', 0.625);
			sat2.setFloat('intensity', 0.0);
			sat2.setFloat('red', 1.1);
			sat2.setFloat('green', 1.1);
			sat2.setFloat('blue', 0.4);
			sat2.setFloat('red2', -0.2);
			sat2.setFloat('green2', -0.2);
			sat2.setFloat('blue2', -0.2);

			sat2Bg.setFloat('dist', 0.625);
			sat2Bg.setFloat('intensity', 0.0);
			sat2Bg.setFloat('red', 1.1);
			sat2Bg.setFloat('green', 1.1);
			sat2Bg.setFloat('blue', 0.4);
			sat2Bg.setFloat('red2', -0.2);
			sat2Bg.setFloat('green2', -0.2);
			sat2Bg.setFloat('blue2', -0.2);
		});
	}

	modManager.queueFuncOnce(1624, () -> {
		defaultCamZoom += 0.125;

		if(ClientPrefs.shaders)
		{
			sat2.setFloat('dist', 0.6);
			sat2.setFloat('intensity', 0.0);
			sat2.setFloat('red', 2);
			sat2.setFloat('green', 2);
			sat2.setFloat('blue', 0.3);
			sat2.setFloat('red2', 0.0);
			sat2.setFloat('green2', 0.0);
			sat2.setFloat('blue2', 0.0);

			sat2Bg.setFloat('dist', 0.6);
			sat2Bg.setFloat('intensity', 0.0);
			sat2Bg.setFloat('red', 2);
			sat2Bg.setFloat('green', 2);
			sat2Bg.setFloat('blue', 0.3);
			sat2Bg.setFloat('red2', 0.0);
			sat2Bg.setFloat('green2', 0.0);
			sat2Bg.setFloat('blue2', 0.0);			
		}
	});

	// camGame.flash(FlxColor.BLACK, 5);
	// snapCamToPos(getCharacterCameraPos(dad).x, getCharacterCameraPos(dad).y, true);
}
var twns = [];

function onEvent(name, v1, v2) {
	switch (name) {
		case 'Play Animation':
			if (v1 == 'gold' || v1 == 'freedom')
				dad.canDance = gf.canDance = false;

		case 'Song Events':
			switch (v1) {
				case 'yeller':
					if(ClientPrefs.flashing)
					{
						yellow.alpha = sat2.getFloat('intensity') >= 0.1 ? 0.35 : 0.5;

						for(i in twns)
							i.cancel();

						sat3.setFloat('brightness', -0.1);
						sat3.setFloat('saturation', 1.2);
						sat3.setFloat('contrast', 1.5);

						tweenColorThing('saturation', 1, 0.3);
						tweenColorThing('contrast', 1, 0.3);
						tweenColorThing('brightness', 0, 0.3);
					}

				case 'middle':
					isCameraOnForcedPos = v2.toLowerCase() == 'on';
					camFollow.setPosition(getCharacterCameraPos(gf).x, getCharacterCameraPos(gf).y);

				case 'snap':
					isCameraOnForcedPos = true;

					defaultCamZoom = camGame.zoom = 0.8;
					final char = (v2 == 'dad' ? dad : boyfriend);
					final pos = getCharacterCameraPos(char);
					final offset = (v2 == 'dad' ? (dad.curCharacter == 'mani2' ? [0, 0] : opponentCameraOffset) : boyfriendCameraOffset);

					snapCamToPos(pos.x - offset[0], pos.y - offset[1]);

				case 'reset':
					isCameraOnForcedPos = false;
					defaultCamZoom = 0.6;
				case 'change':
					defaultCamZoom = 0.625;

					camGame.shake(0.006125, 2.125);
					camGame.flash(FlxColor.YELLOW, 2);
					if(ClientPrefs.shaders)
					{
						camGame.removeShader(sat2);

						sat.setFloat('customred', 0.1);
						sat.setFloat('customgreen', 0.1);
						sat.setFloat('customblue', -0.05);
						sat.setFloat('brightness', 0);
						sat.setFloat('contrast', 1.3);
						sat.setFloat('saturation', 1.0);
						camGame.addShader(sat);
					}

					opponentCameraOffset[0] = -40;

					for (i in bg2)
						i.visible = true;
					for (i in bg1)
						i.visible = false;

				case 'intensity lerp':
					if(ClientPrefs.shaders)
					{
						FlxTween.num(sat2.getFloat('intensity'), Std.parseFloat(v2), 0.4, {
							ease: FlxEase.quintOut,
							onUpdate: (t) -> {
								sat2.setFloat('intensity', t.value);
								sat2Bg.setFloat('intensity', t.value);
							}
						});
					}
					FlxTween.tween(black, {alpha: Std.parseFloat(v2) * 0.5}, 0.4);

				case 'intensity':
					if(ClientPrefs.shaders)
					{
						sat2.setFloat('intensity', Std.parseFloat(v2));
						sat2Bg.setFloat('intensity', Std.parseFloat(v2));
					}
					camGame.scrollAngle = (Std.parseFloat(v2) != 0.0) ? (camGame.scrollAngle - 2) : 0;
			}
	}
}

function onUpdate(e)
{
	if(ClientPrefs.flashing)
		yellow.alpha = MathUtil.fpsLerp(yellow.alpha, 0.001, e*12);
}


function tweenColorThing(variable, value, time)
{
	var twn;
	twn = FlxTween.num(sat3.getFloat(variable), value, time,
	{
		onUpdate: (t) -> {
			sat3.setFloat(variable, t.value);
		}, onComplete: ()->{
			twns.remove(twn);
		}
	});

	twns.push(twn);
}