import funkin.objects.Bopper;
import funkin.game.shaders.DropShadowShader;

var platform:FlxSprite;
var lava:FlxSprite;

var lavaShader = newShader('heat');
lavaShader.setFloat('force', 0.4);

var teleporters = [];
var circles = [];
var bg2 = [];

final doIntro = true;
skipCountdown = true;

var silhouette = newShader('silhouette');

function onLoad()
{
	var sky1 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/clouds'));
	sky1.scrollFactor.set(0.2,0.2);
	sky1.screenCenter();
	sky1.alpha = 0.925;

	var sky2 = new FlxSprite().makeGraphic(sky1.width, sky1.height, 0xFF310000);
	sky2.scrollFactor.set(0.2,0.2);
	sky2.screenCenter();

	add(sky2);

	ifuCore = new FlxSprite(0,-480);
	ifuCore.frames = (Paths.getSparrowAtlas('backgrounds/crunchin/legacy/ifunnycore'));
	ifuCore.animation.addByPrefix("idle", "idle", 24, true);
	ifuCore.animation.play('idle');
	ifuCore.scrollFactor.set(0.1,0.1);
	add(ifuCore);

	add(sky1);

	bgIfu = new FlxSprite();
	bgIfu.frames = (Paths.getSparrowAtlas('backgrounds/crunchin/legacy/Background_Ifu'));
	bgIfu.animation.addByPrefix('idle', 'Background Face', 24, true);
	bgIfu.animation.addByPrefix('tele', 'Tele', 24, false);
	bgIfu.animation.play('idle');
	bgIfu.setScale(0.66,0.66);
	bgIfu.scrollFactor.set(0.11,0.11);
	bgIfu.centerOnObject(ifuCore);
	bgIfu.y += 110;
	add(bgIfu);

	var add1 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/add'));
	add1.scrollFactor.set(0.2,0.2);
	add1.screenCenter();
	add1.blend = BlendMode.ADD;
	add(add1);

	if(!ClientPrefs.lowQuality){
		pillar1 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/pillar1'));
		pillar1.scrollFactor.set(0.225, 0.225);
		pillar1.screenCenter();
		add(pillar1);
	}

	var mountains = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/mountains'));
	mountains.scrollFactor.set(0.32,0.32);
	mountains.screenCenter();
	add(mountains);

	if(!ClientPrefs.lowQuality){
		pillar2 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/pillar2'));
		pillar2.scrollFactor.set(0.35, 0.35);
		pillar2.screenCenter();
		add(pillar2);

		idi_small = new Bopper();
		idi_small.loadAtlas('backgrounds/crunchin/legacy/idi');
		idi_small.setPosition(1100, 0);
		idi_small.addAnimByPrefix("idi", 'idismallfull', 16, false);
		idi_small.playAnim('idi');
		idi_small.alpha = 0;
		idi_small.setScale(1.6, 1.6);
		idi_small.scrollFactor.set(0.4,0.4);
		add(idi_small);	
	}
	
	black = new FlxSprite().makeGraphic(FlxG.width * 3, FlxG.height * 3, FlxColor.BLACK);
	black.scrollFactor.set();
	black.screenCenter();
	black.alpha = 0;
	add(black);

	lava = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/lava'));
	lava.scrollFactor.set(0.45,0.5);
	lava.screenCenter();
	lava.y += lava.height + 20; 
	if(ClientPrefs.shaders && !ClientPrefs.lowQuality) lava.shader = lavaShader;
	add(lava);

	var cave = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/cave'));
	cave.scrollFactor.set(0.5,0.5);
	cave.screenCenter();
	add(cave);

	if(!ClientPrefs.lowQuality){
		toaster = new FlxSprite();
		toaster.frames = (Paths.getSparrowAtlas('backgrounds/crunchin/legacy/legacy_animated_assets'));
		toaster.setPosition(-600, 680);
		toaster.angle = -120;
		toaster.animation.addByPrefix("toaster", 'Toast Pop Out', 24, false);
		toaster.scale.set(0.7, 0.7);
		toaster.scrollFactor.set(0.54,0.54);
		add(toaster);

		pillar3 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/pillar3'));
		pillar3.scrollFactor.set(0.55, 0.55);
		pillar3.screenCenter();
		pillar3.scale.set(1.2, 1);
		add(pillar3);

		imp_group = new FlxTypedGroup();
		add(imp_group);

		final imp_data = [
			[[-650, 500], 'Clippy', [1, 1], [0.64, 0.64], false], // position, anim name, scale, scroll, flipx
			[[1500, -100], 'Nyan', [1.1, 1.1], [0.64, 0.64], true],
			[[-800, 100], 'Forever', [0.85, 0.85], [0.59, 0.59], false],
			[[1300, 350], 'Bonzo', [0.7, 0.7], [0.57, 0.57], true]
		];
		for(i in 0...4){
			imp = new FlxSprite(imp_data[i][0][0], imp_data[i][0][1] + FlxG.height * 2);
			imp.frames = (Paths.getSparrowAtlas('backgrounds/crunchin/legacy/legacy_animated_assets'));
			imp.animation.addByPrefix(imp_data[i][1], imp_data[i][1], 24, true);
			imp.animation.play(imp_data[i][1]);
			imp.scale.set(imp_data[i][2][0], imp_data[i][2][1]);
			imp.scrollFactor.set(imp_data[i][3][0], imp_data[i][3][0]);
			imp.flipX = imp_data[i][4];
			imp.ID = i;
			imp_group.add(imp);	
		}

		final spread:Float = 2.5;
		var offsets = [
			[-111, -62],
			[132, -44],
			[15, 136],
			[22,-185],
			[-180, 101],
			[211, 125],
			[215, -95]
		];

		var sizes = [1.1, 1.7, 2.0, 3.1, 4.2, 6.4, 7.8];

		var anim = 0;
		for(i in 1...offsets.length)
		{
			anim++;
			if(anim > 5)
				anim = 0;

			var face = new FlxSprite();
			face.frames = Paths.getSparrowAtlas('backgrounds/crunchin/legacy/Ifu_Teleport_Faces');
			face.animation.addByPrefix('tele', 'Teleport Face $anim', 24, false);
			face.animation.play('tele');
			face.scrollFactor.set(0.11,0.11);
			face.centerOnObject(bgIfu);
			face.blend = BlendMode.HARDLIGHT;
			face.ID = i;
			teleporters.push(face);

			face.setScale(sizes[i - 1], sizes[i - 1]);
			face.centerOnObject(bgIfu);
			face.x += offsets[i - 1][0] * spread;
			face.y += offsets[i - 1][1] * spread;

			var circle = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/pulse'));
			circle.scrollFactor.set(0.11,0.11);
			circle.setGraphicSize(face.width * 1.4, face.height * 1.4);
			circle.updateHitbox();
			circle.centerOnObject(face);
			circle.blend = BlendMode.COLORDODGE;
			circles.push(circle);

			add(face);
			add(circle);

			circle.alpha = face.alpha = 0;
			circle.zIndex = face.zIndex = i >= 4 ? 9999 : 0;
		}

		idi_medium = new Bopper();
		idi_medium.loadAtlas('backgrounds/crunchin/legacy/idi');
		idi_medium.setPosition(-1200, -450);
		idi_medium.addAnimByPrefix("idi", 'idimeidumfull', 24, false);
		idi_medium.playAnim('idi');
		idi_medium.setScale(1.4, 1.4);
		idi_medium.scrollFactor.set(0.58,0.58);
		idi_medium.alpha = 0;

		idi_big = new Bopper();
		idi_big.loadAtlas('backgrounds/crunchin/legacy/idi');
		idi_big.setPosition(500, -700);
		idi_big.ID = 1;

		idi_big2 = new Bopper();
		idi_big2.loadAtlas('backgrounds/crunchin/legacy/idi');
		idi_big2.setPosition(-300, -100);
		idi_big2.ID = 2;

		idi_big3 = new Bopper();
		idi_big3.loadAtlas('backgrounds/crunchin/legacy/idi');
		idi_big3.setPosition(700, -320);
		idi_big3.ID = 3;

		for(i in [idi_big, idi_big2, idi_big3]){
			i.addAnimByPrefix("idi", 'idibig' + i.ID, 16, false);
			i.playAnim('idi');
			i.setScale(0.8, 0.8);
			i.zIndex = 100;
			i.scrollFactor.set();
			i.alpha = 0;
			i.camera = camHUD;
			add(i);
		}
	}

	var cobson = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/cobson'));
	cobson.scrollFactor.set(0.5125,0.5125);
	cobson.screenCenter();
	cobson.y -= 500;
	add(cobson);

	if(!ClientPrefs.lowQuality)	add(idi_medium);

	platform = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/platform'));
	platform.setScale(1.2,1.2);
	platform.zIndex = 1;
	add(platform);
	boyfriendGroup.zIndex = 2;

	add2 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/add2'));
	add2.scrollFactor.set(0.2,0.2);
	add2.screenCenter();
	add2.blend = BlendMode.ADD;
	add2.zIndex = 999;
	add(add2);

	fucker1 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/end/bg'));
	fucker1.scrollFactor.set(0.3,0.3);
	fucker1.screenCenter();
	fucker1.x -= 60;
	add(fucker1);

	black_bg = new FlxSprite(-FlxG.width * 1.5, -FlxG.height * 1.5).makeGraphic(FlxG.width * 6, FlxG.height * 4, FlxColor.RED);
	black_bg.alpha = 0;
	add(black_bg);

	final scale = 2.0;

	fatty = new Character(0,-100,'ifu_big');

	dress = new FlxSprite(fatty.x - 500, fatty.y + 750);
	dress.frames = Paths.getSparrowAtlas('backgrounds/crunchin/legacy/end/fat');
	dress.animation.addByPrefix('idle', 'Dress', 24, true);
	dress.animation.play('idle');
	dress.setScale(scale,scale);

	// palm = new FlxSprite(fatty.x + 850, fatty.y + 340);
	palm = new Character(fatty.x + 880, fatty.y + 390, 'fingers');
	palm.playAnim('palm', true);
	palm.onAnimationFrameChange.add((anim, frame)->{
		if(anim == 'palm close' && frame == 11) boyfriendGroup.visible = false;
	});

	spotlight = new FlxSprite(palm.x + 30, palm.y - 800).loadGraphic(Paths.image('backgrounds/crunchin/legacy/end/spotlight'));
	spotlight.scrollFactor.set(1, -0.05);
	spotlight.zIndex = 5;
	spotlight.blend = BlendMode.ADD;

	// fingers = new FlxSprite(palm.x - 90, palm.y + 300);
	fingers = new Character(palm.x - 90, palm.y + 300, 'fingers');
	fingers.playAnim('fingers', true);
	fingers.zIndex = 6;

	add(dress);
	add(fatty);
	add(palm);
	add(spotlight);
	add(fingers);

	fatty.x += 415;
	fatty.y += 190;

	fucker2 = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/legacy/end/overlay'));
	fucker2.zIndex = 999;
	fucker2.screenCenter();
	fucker2.scrollFactor.set(0,1);
	add(fucker2);

	for(i in [black_bg, fatty, dress, palm, spotlight, fingers, fucker1, fucker2])
	{
		i.visible = false;
		bg2.push(i);
	}
	vig = new FlxSprite().loadGraphic(Paths.image("vignette"));
	vig.color = FlxColor.BLACK;
	vig.camera = camOther;
	add(vig);

	fx = new FlxSprite().makeGraphic(1280*3,720*3,0xFFf7b783);
	fx.screenCenter();
	fx.scrollFactor.set();
	fx.blend = BlendMode.ADD;
	fx.zIndex = 999;
	fx.alpha = 0;
	add(fx);

	if(!ClientPrefs.lowQuality){
		for(i in [pillar1, pillar2, pillar3]) i.y += i.height;
	
		idi_chudlings = new Character(-100, -170, 'idi_chudlings');
		idi_chudlings.camera = camOther;
		idi_chudlings.alpha = 0;
		add(idi_chudlings);
	
	}

	camOther.crossCameraBlending = true;
}

var cutscene:FunkinVideoSprite;

function onCreatePost()
{
	initScript('data/scripts/achievements/Misc');
	initScript('data/scripts/crunchin_hud');

	gfGroup.scrollFactor.set(0.4, 0.4);
	gfGroup.visible = false;

	platform.centerOnObject(boyfriend);
	platform.x += 45;
	platform.y += platform.height*1.1;

	if(ClientPrefs.shaders && !ClientPrefs.lowQuality)
	{
		var rim1 = new DropShadowShader();
		rim1.color = 0xFFde5a00;
		rim1.distance = 50;
		rim1.angle = -90;
		rim1.attachedSprite = stage.members[0];
		rim1.antialiasAmt = 3;

		var rim2 = new DropShadowShader();
		rim2.color = 0xFFde5a00;
		rim2.distance = 18;
		rim2.angle = -70;
		rim2.attachedSprite = stage.members[0];
		rim2.threshold = 0.0;
		rim2.strength = 1.3;

		dad.useRenderTexture = true;
		dad.shader = rim2;

		boyfriend.useRenderTexture = true;
		boyfriend.shader = rim1;
	}
	boyfriend.color = 0xFFffd0b0;
	dad.color = 0xFFffaf7a;

	getFieldFromID(2).owner = gf;
	getFieldFromID(2).singers = [gf];
	modManager.setValue("alpha", 1, 2);
	modManager.setValue("transformX", -316, 2);
	// modManager.setValue('transformY', -175, 2);

	if(doIntro && !ClientPrefs.lowQuality)
	{
		camGame.visible = camHUD.visible = false;

		modManager.setValue("alpha", 1, 0);
		modManager.queueEase(56, 64, "alpha", 0, 'quartInOut', 0);
		modManager.setValue("opponentSwap", 0.5, 0);
		modManager.queueEase(280, 294, "opponentSwap", 0, 'expoInOut', 0);
		
		modManager.setValue("alpha", 1, 1);
		modManager.queueEase(286, 290, "alpha", 0, 'quadInOut', 1);
		modManager.setValue("transformY", -400, 1);
		modManager.queueEase(286, 290, "transformY", 0, 'quadInOut', 1);

		if (ClientPrefs.downScroll)
		{
		modManager.setValue("transformY", 400, 1);
		}

		modManager.queueEase(2262, 2264, "alpha", 0, 'quadInOut', 2);
		modManager.queueEase(2262, 2264, "alpha", 1, 'quadInOut', 1);

		beatsPerZoom = 9999;

		cutscene = new FunkinVideoSprite();
		cutscene.onFormat(() -> {
			cutscene.camera = camHUD;
			cutscene.setGraphicSize(1290);
			cutscene.updateHitbox();

			for(item in [iconP1, iconP2, healthBar, scoreTxt]) item.y += 170;
			for(item in [timeBar, timeTxt]) item.y -= 170;

			if (ClientPrefs.downScroll)
			{
				for(item in [iconP1, iconP2, healthBar, scoreTxt]) item.y -= 340;
				for(item in [timeBar, timeTxt]) item.y += 340;
			}

			vig.alpha = 0;
			camHUD.flash(FlxColor.BLACK, 1);
			camHUD.visible = true;
		});
		cutscene.load(Paths.video('Dlegacyintro'), [FunkinVideoSprite.muted]);
		cutscene.onEnd(() -> {
			if(ClientPrefs.flashing) camHUD.flash(FlxColor.RED, 2);
			else camHUD.flash(FlxColor.BLACK, 2);
			camGame.visible = true;
			vig.alpha = 1;
			beatsPerZoom = 2;
			for(item in [iconP1, iconP2, healthBar, scoreTxt]) FlxTween.tween(item, {y: item.y - 170}, 2, {ease: FlxEase.sineInOut});
			for(item in [timeBar, timeTxt]) FlxTween.tween(item, {y: item.y + 170}, 2, {ease: FlxEase.sineInOut});
			if (ClientPrefs.downScroll)
			{
				for(item in [iconP1, iconP2, healthBar, scoreTxt]) FlxTween.tween(item, {y: item.y + 170}, 2, {ease: FlxEase.sineInOut});
				for(item in [timeBar, timeTxt]) FlxTween.tween(item, {y: item.y - 170}, 2, {ease: FlxEase.sineInOut});
			}
		});
		add(cutscene);

		// camHUD.alpha = 0;
		add2.alpha = 0.5;
		black.alpha = 0.975;

		modManager.queueFuncOnce(0, ()->{
			snapCamToPos(getCharacterCameraPos(dad).x - 110, getCharacterCameraPos(dad).y - 300, true);
			camGame.zoom = defaultCamZoom = 0.6;
			cutscene.play();

			toaster.velocity.set(-75, -7);
			toaster.angularVelocity = 20;

			FlxTween.tween(camFollow, {y: getCharacterCameraPos(dad).y}, 15, {ease: FlxEase.quartOut});
		});

		modManager.queueFuncOnce(54, ()->{
			FlxTween.tween(camHUD, {alpha: 1}, 1);
		});

		modManager.queueFuncOnce(64, ()->{
			FlxTween.cancelTweensOf(camFollow);
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x, y: getCharacterCameraPos(boyfriend).y}, 11, {ease: FlxEase.quartOut});

			zoomTwn(0.5125, 11, FlxEase.quartOut, () -> {});
		});

		modManager.queueFuncOnce(128, ()->{
			FlxTween.cancelTweensOf(camFollow);
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x, y: getCharacterCameraPos(dad).y}, 11, {ease: FlxEase.quartOut});
		});

		modManager.queueFuncOnce(192, ()->{
			FlxTween.cancelTweensOf(camFollow);
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x, y: getCharacterCameraPos(boyfriend).y}, 11, {ease: FlxEase.quartOut});
		});

		modManager.queueFuncOnce(230, ()->{
			zoomTwn(0.425, 11, FlxEase.quartOut, () -> {});
			FlxTween.cancelTweensOf(camFollow);
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x + 350, y: getCharacterCameraPos(dad).y}, 11, {ease: FlxEase.quartOut});			
		});

		modManager.queueFuncOnce(280, ()->{
			camGame.visible = false;
		});
	}

	modManager.queueFuncOnce(288, ()->{
		camGame.visible = true;
		shake(0.005, 7.5);

		FlxTween.cancelTweensOf(camGame);
		camGame.zoom = 0.9;
		defaultCamZoom = 0.4125;

		fx.alpha = 1;
		FlxTween.tween(fx, {alpha: 0}, 1.8);

		vig.color = 0xFFde5a00;
		vig.blend = BlendMode.OVERLAY;

		black.alpha = 0;
		add2.alpha = 1;
		isCameraOnForcedPos = false;

		if(!ClientPrefs.lowQuality)
			FlxTween.tween(pillar1, {y: pillar1.y - pillar1.height}, 7.5);
	});

	modManager.queueFuncOnce(576, ()->{
		cameraSpeed = 12;
		camGame.zoom = defaultCamZoom = 0.8;
	});

	modManager.queueFuncOnce(579, ()->{
		cameraSpeed = 1;
		defaultCamZoom = 0.45;

		fx.alpha = 0.6;
		FlxTween.tween(fx, {alpha: 0}, 1.8);

		shake(0.005, 7.5);
		if(!ClientPrefs.lowQuality)
			FlxTween.tween(pillar2, {y: pillar2.y - pillar2.height}, 7.5);
	});

	modManager.queueFuncOnce(832, ()->{
		camGame.zoom += 0.4;

		fx.alpha = 0.6;
		FlxTween.tween(fx, {alpha: 0}, 1.8);

		shake(0.005, 7.5);
		if(!ClientPrefs.lowQuality){
			FlxTween.tween(pillar3, {y: pillar3.y - pillar3.height}, 7.5);
			FlxTween.tween(imp_group.members[0], {y: imp_group.members[0].y - FlxG.height * 2}, 3.5, {ease: FlxEase.backOut});
		}
	});

	if(!ClientPrefs.lowQuality){
		modManager.queueFuncOnce(864, ()->{
			FlxTween.tween(imp_group.members[1], {y: imp_group.members[1].y - FlxG.height * 2}, 3.5, {ease: FlxEase.backOut});
		});

		modManager.queueFuncOnce(912, ()->{
			FlxTween.tween(imp_group.members[2], {y: imp_group.members[2].y - FlxG.height * 2}, 3.5, {ease: FlxEase.backOut});
		});

		modManager.queueFuncOnce(944, ()->{
			FlxTween.tween(imp_group.members[3], {y: imp_group.members[3].y - FlxG.height * 2}, 3.5, {ease: FlxEase.backOut});
		});

		modManager.queueFuncOnce(1090, ()->{
			for(imp in imp_group.members){
				FlxTween.tween(imp, {y: imp.y - FlxG.height * 2.4}, FlxG.random.float(4.5, 5.5), {startDelay: FlxG.random.float(0, 0.5), ease: FlxEase.backIn});
				FlxTween.tween(imp, {x: imp.x + 1600 * (imp.flipX ? -1 : 1)}, 5.5, {startDelay: 0.5, ease: FlxEase.expoIn});
			}
		});
	}

	modManager.queueFuncOnce(1216, ()->{
		isCameraOnForcedPos = true;
		zoomTwn(0.4, 8, FlxEase.quartOut, () -> {});
		FlxTween.cancelTweensOf(camFollow);
		FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x + 620, y: getCharacterCameraPos(dad).y}, 11, {ease: FlxEase.quartOut});
		
	});

	modManager.queueFuncOnce(1248, ()->{
		bgIfu.animation.play('tele', true);
		FlxTimer.wait(0.3, ()->{bgIfu.visible = false;});
	});

	if(!ClientPrefs.lowQuality){
		Paths.sound('crunchin/tele1');
		Paths.sound('crunchin/tele2');

		modManager.queueFuncOnce(1256, ()->{
			final delay = 0.125; 
			final time = 0.5;
			for(i in 0...teleporters.length)
			{
				final face = teleporters[i];
				final pulse = circles[i];
			
				FlxTimer.wait(delay * i, ()->{
					face.alpha = 0.3;
					pulse.alpha = ClientPrefs.flashing ? 1 : 0.3;
					face.animation.play('tele', true);

					FlxTween.tween(pulse, {alpha: 0}, time * 0.8, {startDelay: 0.15});
					FlxTween.tween(pulse.scale, {x: pulse.scale.x * 6, y: pulse.scale.y * 6}, time, {ease: FlxEase.quadOut});
					FlxTween.color(face, time * 0.3, FlxColor.WHITE, 0xFFFF43B9);

					final xMove = face.x + (Math.pow(-1, face.ID) * (120 * (face.scale.x / 2)));
					final yMove = face.y - (Math.pow(-1, face.ID) * (130 * (face.scale.x / 2)));

					FlxTween.tween(face, {x: xMove, y: yMove}, time, {ease: FlxEase.cubeOut, onUpdate: ()->{
						pulse.centerOnObject(face);
					}});

					FlxTween.tween(face, {alpha: ClientPrefs.flashing ? 1 : 0.3}, time * 0.1, {onComplete: ()->{
						FlxTween.tween(face, {alpha: 0}, time * 0.7);
					}});

					FlxG.sound.play(Paths.sound('crunchin/tele1'), 0.7);
				});
			}
		});
	}

	modManager.queueFuncOnce(1262, ()->{
		gf.playAnim('tele', true);
		gf.specialAnim = true;
		gfGroup.visible = true;
		if(!ClientPrefs.lowQuality) FlxG.sound.play(Paths.sound('crunchin/tele2'), 1.3);
	});

	modManager.queueFuncOnce(1584, ()->{
		isCameraOnForcedPos = false;
		defaultCamZoom = 0.475;
	});

	addCharacterToList('ifu_human', 2);
	gf.onAnimationFinish.add((anim)->{
		switch(anim)
		{
			case 'trans':
				gf.canPlayAnimations = true;
				changeCharacter('ifu_human', 2);
		}
	});

	modManager.queueFuncOnce(1976, ()->{
		gf.playAnim('trans', true);
		gf.canPlayAnimations = false;
		gf.specialAnim = true;

		FlxTween.tween(gfGroup, {y: gfGroup.y - 350}, 1.5, {ease: FlxEase.quadInOut});
		FlxTween.tween(gfGroup, {x: gfGroup.x - 130}, 0.9, {startDelay: 0.45, ease: FlxEase.quadInOut});
	});

	if(!ClientPrefs.lowQuality){
		modManager.queueFuncOnce(1987, ()->{
			idi_small.playAnim('idi');
			idi_small.alpha = 1;
		});

		modManager.queueFuncOnce(2006, ()->{
			idi_medium.playAnim('idi');
			idi_medium.alpha = 1;
		});

		modManager.queueFuncOnce(2032, ()->{
			for(i in [idi_big, idi_big2, idi_big3]){
				i.playAnim('idi');
				i.alpha = 1;
			}
		});

		modManager.queueFuncOnce(2040, ()->{
			idi_chudlings.alpha = 1;
			idi_chudlings.playAnim('intro');
			idi_chudlings.onAnimationFinish.add((anim)->{
				idi_chudlings.playAnim('idle');
			});
		});

		modManager.queueFuncOnce(2112, ()->{
			idi_chudlings.playAnim('outro');
			idi_chudlings.onAnimationFinish.add((anim)->{
				idi_chudlings.alpha = 0;
			});
		});
	}

	modManager.queueFuncOnce(2256, ()->{
		dad.playAnim('slash', true);
		dad.specialAnim = true;
		dad.shader = null;
		dad.color = FlxColor.WHITE;
		dad.canDance = false;

		FlxTween.tween(camHUD, {alpha: 0}, 0.4);
		FlxTween.tween(camHUD, {alpha: 1}, 0.4, {startDelay: 2.0});

		camGame.zoom = defaultCamZoom = 0.7;
		camGame.bgColor = FlxColor.RED;
		snapCamToPos(getCharacterCameraPos(dad).x - 180, getCharacterCameraPos(dad).y);
		for(i in stage.members) if(i != null && i.visible != null)
			i.visible = false;

		dadGroup.visible = true;

		FlxTween.tween(dad, {alpha: 0}, 0.65, {startDelay: 1.6});
	});

	modManager.queueFuncOnce(2272, ()->{
		dadGroup.visible = false;
		boyfriendGroup.visible = true;
		boyfriendGroup.x -= 240;
		boyfriendGroup.y -= 50;

		ifuCore.visible = true;
		for(i in bg2)
			i.visible = true;

		camGame.bgColor = FlxColor.BLACK;
		camGame.flash(FlxColor.RED, 2);

		isCameraOnForcedPos = false;
		defaultCamZoom = 0.45;

		getFieldFromID(1).owner = fatty;
		getFieldFromID(2).owner = fatty;
		getFieldFromID(2).singers = [fatty];
	});

	modManager.queueFuncOnce(2418, ()->{
		beatsPerZoom = 999999;
		fatty.playAnim('smile', true);
		fatty.specialAnim = true;
		fatty.canDance = false;
		fatty.canPlayAnimations = false;

		fingers.playAnim('close fingers', true);
		palm.playAnim('palm close', true);
	});

	modManager.queueFuncOnce(2434, ()->{
		black_bg.alpha = 1;
		camHUD.visible = false;
		beatsPerZoom = 9999999;
		isCameraOnForcedPos = true;
		var ifu_array = [fatty, dress, palm, fingers];
		if(ClientPrefs.shaders && !ClientPrefs.lowQuality) {
			silhouette.data.col.value = [255 / 255, 0 / 255, 0 / 255];
			silhouette.setFloat("amount", 1);
			black_bg.color = FlxColor.BLACK;
			for(i in ifu_array){			
				i.shader = silhouette;
				i.active = false;
			}
		}
		else{
			for(i in ifu_array){
				i.color = FlxColor.BLACK;
				i.active = false;
			}
		}
	
		for(i in [spotlight, add2, fucker2]){
			i.visible = false;
		}

		FlxTimer.wait(1.5, () -> {
			camOther.fade(FlxColor.BLACK, 2, false);
		});
	});
}
function onEvent(name, v1, v2)
{
	switch(name)
	{
		case 'Song Events':
			switch(v1)
			{
				case "toaster": 
					if(!ClientPrefs.lowQuality) toaster.animation.play('toaster');
				case 'ifu':
					isCameraOnForcedPos = true;
					playHUD.iconP2.changeIcon("ifu");
					playHUD.healthBar.setColors(gf.healthColour);
					playHUD.timeBar.setColors(gf.healthColour, FlxColor.BLACK);
					camFollow.setPosition(
						getCharacterCameraPos(dad).x + 620,
						getCharacterCameraPos(dad).y
					);
				case 'gemjak':
					playHUD.iconP2.changeIcon("gem");
					playHUD.healthBar.setColors(dad.healthColour);
					playHUD.timeBar.setColors(dad.healthColour, FlxColor.BLACK);
			}
	}
}

function zoomTwn(zoom:Float, time:Float, ease:FlxEase, complete:Void->Void = null) {
	FlxTween.tween(camGame, {zoom: zoom}, time, {
		ease: ease,
		onUpdate: (t) -> {
			defaultCamZoom = camGame.zoom;
		},
		onComplete: complete
	});
}

final fade = 0.1;
var shakeTime:Float = 0;
var shakeAmount:Float = 0;

function shake(amnt:Float, time:Float) {
	shakeTime = time;
	shakeAmount = amnt;
}

var e = 0;
function onUpdate(elapsed)
{
	e += elapsed;
	if (shakeTime > 0)
		shakeTime -= elapsed;
	else if (shakeTime <= 0 && shakeAmount > 0) {
		shakeTime = 0;
		shakeAmount -= elapsed / 500;
	}
	if (shakeAmount < 0)
		shakeAmount = 0;

	camGame.shake(shakeAmount, 0.5);

	if(!ClientPrefs.lowQuality){
		if(ClientPrefs.shaders) lavaShader.setFloat('iTime', e);

		if((toaster.x > 2900 && toaster.velocity.x > 0) || (toaster.x < -1700 && toaster.velocity.x < 0)){
			toaster.velocity.x *= -1;
		}
	}
	
	getFieldFromID(2).autoPlayed = true;
	getFieldFromID(2).playerControls = false;
}

function onSectionHit()
{
	if(curSection % 2 == 0)
	{
		// taking a trick out of bikini horrors' playbook
		for(i in 0...4)
			FlxTween.num(modManager.getValue('xmod$i', 1), FlxG.random.float(0.6, 2.7), 2, {ease: FlxEase.quadInOut, onUpdate: (t)->{modManager.setValue('xmod$i', t.value, 1);}});
	}
}

function onBeatHit()
{
	fatty.onBeatHit(curBeat);
}