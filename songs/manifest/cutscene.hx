import funkin.objects.Bopper;

var cutscene:Bool = !ClientPrefs.lowQuality;
var scene:Bopper;
var introSound = null;

function onCreatePost() {
	if (!cutscene)
		return;

	sky = new FlxSprite(-520, -400).loadFromSheet('backgrounds/dusk/dusk', 'skysky');
	sky.scrollFactor.set(0.4, 0.4);
	sky.scale.set(1.1, 1.1);

	back = new FlxSprite(-550).loadFromSheet('backgrounds/dusk/dusk', 'skybackity');
	back.scrollFactor.set(0.6, 0.6);
	back.scale.set(1.1, 1.1);

	floor = new FlxSprite(-550, -290).loadFromSheet('backgrounds/dusk/dusk', 'skyfront');
	floor.scale.set(1.1, 1.1);

	cream = new FlxSprite(700, -60).loadFromSheet('backgrounds/dusk/dusk', 'skycreampng');
	cream.scale.set(0.9, 0.9);

	uber = new Bopper(1200, 196);
	uber.loadAtlas('backgrounds/dusk/uberkid');
	uber.addAnimByPrefix('idle', 'uberkid', 22, true);
	uber.playAnim('idle');

	add(sky);
	add(back);
	add(floor);
	add(uber);
	add(cream);

	black = new FlxSprite(-2000, -1700).makeGraphic(1280 * 4, 720 * 4, FlxColor.BLACK);
	black.scrollFactor.set();
	black.alpha = 0;
	add(black);

	scene = new Bopper().loadAtlas('cutscenes/manifest');
	scene.addAnimByPrefix('anim', 'Cutscene', 24, false);
	scene.scale.set(1.1, 1.1);
	scene.screenCenter();
	scene.y += 200;
	scene.alpha = 0.001;
	add(scene);

	white = new FlxSprite(-2000, -1700).makeGraphic(1280 * 4, 720 * 4, FlxColor.WHITE);
	white.scrollFactor.set();
	white.alpha = 0;
	add(white);

	skipTxt = new FlxText(20);
	skipTxt.setFormat(Paths.font('Pixim.otf'), 32, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	skipTxt.camera = camOther;
	skipTxt.text = 'Press space to skip!';
	skipTxt.borderSize = 3;
	skipTxt.alpha = 0;
	skipTxt.y = FlxG.height;
	FlxTween.tween(skipTxt, {alpha: 1, y: FlxG.height - skipTxt.height - 10}, 2, {ease: FlxEase.quadOut});
	add(skipTxt);

	scene.onAnimationFrameChange.add((anim, frame, idx) -> {
		switch (frame) {
			case 1:
				introSound = FlxG.sound.play(Paths.sound('mani'));
				camHUD.alpha = 0.001;
				camGame.flash(FlxColor.BLACK, 2);
				snapCamToPos(800, 550, true);
				camGame.visible = true;
				scene.alpha = 1;

				FlxTween.tween(camFollow, {x: 1200, y: 600}, 2.8, {ease: FlxEase.circOut});
				FlxTween.tween(camGame, {zoom: 1.1}, 2.8, {ease: FlxEase.quartInOut});
			case 100:
				camGame.scrollAngle = -4;
				FlxTween.tween(camGame, {scrollAngle: 0}, 0.4, {ease: FlxEase.bounceOut});
			case 144:
				camFollow.x -= 35;
				camFollow.y -= 15;
			case 209:
				FlxTween.tween(camFollow, {x: 420, y: 575}, 1.8, {ease: FlxEase.quartInOut});
				FlxTween.tween(camGame, {zoom: 0.95}, 2.8, {ease: FlxEase.quartInOut});
			case 277:
				// FlxTween.tween(camFollow, {x: 480}, 0.2, {ease: FlxEase.circOut});
				FlxTween.tween(camGame, {zoom: 1.1}, 0.4, {ease: FlxEase.circOut});
				FlxTween.tween(black, {alpha: 0.4}, 0.4);
			case 309:
				camOther.flash(FlxColor.WHITE, 0.4);

				black.alpha = 0.0;
				camGame.zoom = 0.8;
				camFollow.setPosition(800, 550);
				FlxG.camera.snapToTarget();

				camGame.scrollAngle = 0.9;
				FlxTween.tween(camGame, {scrollAngle: -0.9}, 0.05, {type: 4});
				camGame.shake(0.01, 4);

				FlxTween.tween(white, {alpha: 1}, 1.5, {startDelay: 2});
				FlxTween.tween(camGame, {zoom: 0.7}, 2, {ease: FlxEase.quadIn, startDelay: 2});
		}
	});
	scene.onAnimationFinish.add(() -> {
		FlxTimer.wait(1, end);
	});

	cameraSpeed = 1.8;
	scene.playAnim('anim');
}

function onUpdate(elapsed)
{
	if (cutscene && skipTxt != null) {
		if (FlxG.keys.justPressed.SPACE) {
			end();
		}
	}
}

function end()
{
	for(i in [camGame, camFollow, white, black])
		FlxTween.cancelTweensOf(i);

	black.alpha = 1;
	white.alpha = 1;

	sky.visible = back.visible = floor.visible = cream.visible = uber.visible = scene.visible = false;

	if (skipTxt != null) {
		FlxTween.cancelTweensOf(skipTxt);
		FlxTween.tween(skipTxt, {y: FlxG.height}, 1, {ease: FlxEase.circIn});
	}

	if(introSound != null)
	{
		introSound.stop();
		introSound = null;
	}

	black.visible = camGame.visible = cutscene = false;
	camGame.scrollAngle = 0;
	cameraSpeed = 1;
	cutscene = false;

	for (i in [sky, back, floor, cream, uber, black, scene, white]) {
		remove(i);
		i.visible = false;
		i.alpha = 0.0;
		i.destroy();
	}
	startCountdown();
}

function onStartCountdown() {
	if (cutscene)
		return ScriptConstants.STOP_FUNC;
}
