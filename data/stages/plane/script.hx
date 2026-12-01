import funkin.objects.Bopper;

import openfl.filters.ShaderFilter;

import funkin.game.shaders.ColorSwap;
import funkin.game.shaders.DropShadowShader;

var bgDoods = [];
var colorcorrection = newShader('colorcorrection');
var distort = newShader('distortion');
var totalElapsed:Float = 0;
var rim = new DropShadowShader();

var henchmenIntro:Bopper;
var henchmen:Bopper;
var bgHenchmen:FlxTypedGroup;
var henchmenMoving:Bool = curSong != 'satin-panties';
var moveEase:Float = 1;

public var frontDoods = new Bopper();
public var frontPlane:FlxSprite;
public var clouds = [];
public var fireworks = [];
public var canFirework = true;
var rims = [];
var bgbros = [];

final curSong = Paths.sanitize(PlayState.SONG.song);

final dark = curSong == 'm.i.l.f';
// final dark = true;
final darkPrefix = dark ? 'dark/' : 'light/';
final offsetDancers = curSong == 'awooga' || curSong == 'satin-panties';
final OVERLAYCOLORS = [FlxColor.fromRGB(248, 69, 88, 0.3), FlxColor.fromRGB(94, 71, 197, 0.3)];

function fromHenchmen():Bopper
{
	var henchmen = new Bopper();
	henchmen.loadAtlas('backgrounds/week4/henchmen');

	return henchmen;
}

function onLoad()
{
	if(ClientPrefs.shaders){
		camGame.addShader(colorcorrection);
		
		colorcorrection.setFloat('brightness', -0.10);
		colorcorrection.setFloat('contrast', 1.15);
		colorcorrection.setFloat('saturation', 0.78);
		colorcorrection.setFloat('customred', 0.165);
		colorcorrection.setFloat('customgreen', 0.09);
		colorcorrection.setFloat('customblue', 0.155);
	}
	
	sky = new FlxSprite().loadGraphic(Paths.image('backgrounds/week4/${darkPrefix}sky'));
	sky.scrollFactor.set(0.05, 0.05);
	sky.screenCenter();
	sky.zIndex = -8;
	add(sky);
	
	cloudSky = new FlxSprite().loadGraphic(Paths.image('backgrounds/week4/${darkPrefix}cloud_sky'));
	cloudSky.scrollFactor.set(0.225, 0.225);
	cloudSky.screenCenter();
	cloudSky.y -= (cloudSky.height) / 2;
	cloudSky.zIndex = -7;
	add(cloudSky);
	
	cloudBack = new FlxSprite().loadGraphic(Paths.image('backgrounds/week4/${darkPrefix}cloud_back'));
	cloudBack.scrollFactor.set(0.15, 0.15);
	cloudBack.screenCenter();
	cloudBack.y -= (cloudBack.height) / 4;
	cloudBack.zIndex = -5;
	add(cloudBack);
	
	cloud4 = new FlxBackdrop(Paths.image('backgrounds/week4/cloud'), FlxAxes.X, 0);
	cloud4.scrollFactor.set(0.1, 0.4);
	cloud4.y = -80;
	cloud4.scale.set(3, 2);
	cloud4.updateHitbox();
	cloud4.blend = BlendMode.ADD;
	cloud4.alpha = 0.2;
	cloud4.color = 0xffFFABB8;
	cloud4.velocity.x = 3000;
	cloud4.y += 200;
	add(cloud4);
	
	if (!dark)
	{
		sun = new FlxSprite().loadGraphic(Paths.image('backgrounds/week4/sun'));
		sun.scrollFactor.set(0.125, 0.125);
		sun.screenCenter();
		sun.y += 50;
		sun.zIndex = -4;
		add(sun);
	}
	
	cloudFront = new FlxSprite().loadGraphic(Paths.image('backgrounds/week4/${darkPrefix}cloud_front'));
	cloudFront.scrollFactor.set(0.35, 0.35);
	cloudFront.screenCenter();
	cloudFront.zIndex = -4;
	add(cloudFront);

	if (!ClientPrefs.lowQuality) {
			bgHenchmen = new FlxSpriteGroup(825, -40);
		bgHenchmen.scrollFactor.set(0.2, 0.175);
		add(bgHenchmen);

		seat = fromHenchmen();
		seat.setPosition(seat.x + 75, seat.y - 70);
		seat.addAnimByPrefix('idle', 'SpeakerSeatBACK', 24, false);
		seat.playAnim('idle');
		seat.scale.set(0.5,0.5);
		seat.updateHitbox();
		bgHenchmen.add(seat);

		speakers = fromHenchmen();
		speakers.addAnimByPrefix("idle", "HenchmenBoomBoxBACK", 24, false);
		speakers.playAnim('idle');
		speakers.scale.set(0.5, 0.5);
		speakers.updateHitbox();
		bgHenchmen.add(speakers);
		bgDoods.push(speakers);

		henchmen = fromHenchmen();
		henchmen.setPosition(henchmen.x + 50, henchmen.y - 130);
		henchmen.addAnimByIndices(offsetDancers ? 'danceLeft' : 'danceRight', 'DJHENCHMENIDLE', [0, 1, 2, 3, 4], 24, false);
		henchmen.addAnimByIndices(offsetDancers ? 'danceRight' : 'danceLeft', 'DJHENCHMENIDLE', [5, 6, 7, 8, 9], 24, false);
		henchmen.addAnimByPrefix('ending', 'DJHENCHMENENDING', 24, false);
		henchmen.scale.set(0.75, 0.75);
		henchmen.updateHitbox();
		bgHenchmen.add(henchmen);
		bgDoods.push(henchmen);

		screen = fromHenchmen();
		screen.setPosition(screen.x + 137.5, screen.x + 65);
		screen.addAnimByPrefix("idle", 'JUMBOTRON', 24, true);
		screen.playAnim('idle');
		screen.scale.set(0.5,0.5);
		screen.updateHitbox();
		bgHenchmen.add(screen);
		
		for(i in bgHenchmen.members)
			if(i != screen) i.color = dark ? 0xFF885dc9 : FlxColor.WHITE;

		bgHenchmen.setPosition(825,-40);

		bgPlane = new FlxSprite(200, 250).setFrames(Paths.getSparrowAtlas('backgrounds/week4/bgPlane'));
		bgPlane.animation.addByPrefix('fuck', 'BG limo PINK', 20, true);
		bgPlane.animation.play('fuck');
		bgPlane.scrollFactor.set(0.3, 0.25);
		// bgPlane.zIndex = -4;
		bgPlane.color = dark ? 0xFF5E47C5 : FlxColor.WHITE;
		add(bgPlane);

		final doodCount = 4;
		
		for (i in 0...doodCount)
		{
			final id = ((i + 1) % 2 == 0 ? '2' : '1');
			
			var dood = new Bopper();
			dood.frames = (Paths.getSparrowAtlas("backgrounds/week4/back henchmen"));
			dood.addAnimByIndices(offsetDancers ? 'danceLeft' : 'danceRight', 'HenchmanIdle' + id, [0, 1, 2, 3, 4], 24, false);
			dood.addAnimByIndices(offsetDancers ? 'danceRight' : 'danceLeft', 'HenchmanIdle' + id, [5, 6, 7, 8, 9], 24, false);
			dood.addAnimByPrefix("oh", "HenchmanOh" + id, 24, false);
			dood.addAnimByIndices("oh-loop", "HenchmanOh" + id, [2,3,4,5], 24, true);
			dood.addOffset("oh", -10, -45);
			dood.addOffset("oh-loop", -10, -45);
			dood.playAnim('danceLeft');
			dood.danceEveryNumBeats = 2;
			dood.scrollFactor.set(bgPlane.scrollFactor.x, bgPlane.scrollFactor.y);
			dood.setPosition(bgPlane.x + 400 + (350 * i), bgPlane.y - (id == '1' ? 310 : 360));
			dood.color = dark ? 0xffd396ff : 0xffFF96AD;
			dood.useRenderTexture = true;
			add(dood);
			bgDoods.push(dood);
			bgbros.push(dood);

			dood.onAnimationFinish.add((anim)->{
				if(anim == 'oh')
					dood.playAnim("oh-loop", true);
			});
		}	
	
		if (!dark)
		{
			cloud3 = new FlxBackdrop(Paths.image('backgrounds/week4/cloud'), FlxAxes.X, 0);
			cloud3.scrollFactor.set(0.2, 0.6);
			cloud3.y = 150;
			cloud3.scale.set(2.7, 1.8);
			cloud3.updateHitbox();
			cloud3.alpha = 0.5;
			cloud3.color = 0xffFF9280;
			cloud3.velocity.x = 4000;
			add(cloud3);
		}

		if (songName.toLowerCase() == 'satin panties')
		{
			bgHenchmen.x -= 45;
			bgHenchmen.y -= 800;
			henchmenMoving = false;
			
			henchmenIntro = new Bopper(450, -700);
			henchmenIntro.loadAtlas('backgrounds/week4/henchmen');
			henchmenIntro.addAnimByPrefix('intro', 'INTRO', 24, false);
			henchmenIntro.playAnim('intro');
			henchmenIntro.pauseAnim();
			add(henchmenIntro);

			henchmenIntro.y += 500;

			henchmenIntro.onAnimationFrameChange.add((anim, frame)->{
				switch(frame){
					case 185:
						FlxTween.tween(henchmenIntro, {y: henchmenIntro.y - 900}, 2, {ease: FlxEase.backIn, onComplete: ()->{
							FlxTween.tween(bgHenchmen, {x: 825, y: -40}, 2.4, {ease: FlxEase.quadIn, onComplete: ()->{
								henchmenMoving = true;
								FlxTween.num(0.7, 1.0, 1.5, {onUpdate: (t)->{moveEase = t.value;}});
							}});
						}});
						for(i in [dad, gf, boyfriend, frontPlane, frontDoods])
							FlxTween.tween(i, {y: i.y - 450}, 1.5, {ease: FlxEase.circOut});

						FlxTween.tween(camGame, {zoom: 0.6}, 1.5, {ease: FlxEase.backInOut});
						FlxTween.tween(camFollow, {y: camFollow.y + 450}, 1.7, {ease: FlxEase.circOut, onComplete: ()->{isCameraOnForcedPos = false;}});
				}
			});

			henchmenIntro.onAnimationFinish.add((anim)->{
				henchmenIntro.visible = false;
			});

			henchmenIntro.color = 0xFFebbccf;
			henchmenIntro.useRenderTexture = true;
			
			if(ClientPrefs.shaders){
				var rim = new DropShadowShader();
				rim.color = 0xffFF5500;
				rim.distance = 10;
				rim.attachedSprite = stage.members[0];
				rim.angle = 90;
				rim.uFrameBounds.value = [-0.2, -0.9, 2, 2];
				rims.push(rim);
				
				henchmenIntro.shader = rim;
			}
		}
		
		if(curSong == 'm.i.l.f')
		{
			for(i in 0...4)
			{
				var firework = new Character(0,0,'fireworks');
				firework.screenCenter();
				firework.scale.set(1.5,1.5);
				firework.updateHitbox();
				firework.x += -200 + (500 * i);
				firework.y += 30;
				firework.scrollFactor.set(0.3, 0.3);
				firework.visible = false;
				add(firework);
				fireworks.push(firework);

				firework.onAnimationFinish.add((anim)->{
					if(anim != 'start')
						firework.visible = false;
				});
				firework.onAnimationFrameChange.add((anim, frame)->{
					switch(anim)
					{
						case 'start':
							switch(frame)
							{
								case 0:
									firework.y = 800;
								case 5:
									FlxTween.tween(firework, {y: -75}, 0.5);
							}
					}
				});
			}
		}
	}

	frontPlane = new Bopper(-640, 650).loadAtlas('backgrounds/week4/frontPlane');
	frontPlane.addAnimByPrefix('idle', 'Henchmen/limoDrive', 20, true);
	frontPlane.playAnim('idle');
	add(frontPlane);

	frontDoods = new Character(520, -70, 'henchmen');
	add(frontDoods);
	bgDoods.push(frontDoods);
	
	cloud1 = new FlxBackdrop(Paths.image('backgrounds/week4/cloud'), FlxAxes.X, 0);
	cloud1.scrollFactor.set(0.45, 1);
	cloud1.zIndex = 998;
	cloud1.y = 500;
	cloud1.scale.set(2.7, 1.7);
	cloud1.updateHitbox();
	cloud1.blend = BlendMode.ADD;
	cloud1.color = 0xff7D5550;
	cloud1.velocity.x = 8000;
	cloud1.alpha = 0.26;
	add(cloud1);
	
	cloud2 = new FlxBackdrop(Paths.image('backgrounds/week4/cloud'), FlxAxes.X, 0);
	cloud2.scrollFactor.set(0.45, 1);
	cloud2.zIndex = 999;
	cloud2.y = 700;
	cloud2.scale.set(3.7, 2.7);
	cloud2.updateHitbox();
	cloud2.blend = BlendMode.ADD;
	cloud2.color = 0xff73271E;
	cloud2.velocity.x = 20005;
	cloud2.alpha = 0.3;
	add(cloud2);
	
	clouds = [cloud1, cloud2];
	
	overlayLight = new FlxSprite().makeGraphic(1280 / 0.5, 720 / 0.5, FlxColor.WHITE);
	overlayLight.scrollFactor.set();
	overlayLight.screenCenter();
	overlayLight.zIndex = 999;
	overlayLight.blend = BlendMode.SATURATION;
	overlayLight.color = OVERLAYCOLORS[0];
	overlayLight.alpha = dark ? 0 : 0.3;
	add(overlayLight);
		
	overlayDark = new FlxSprite().makeGraphic(1280 / 0.5, 720 / 0.5, FlxColor.WHITE);
	overlayDark.scrollFactor.set();
	overlayDark.screenCenter();
	overlayDark.zIndex = 999;
	overlayDark.blend = BlendMode.SATURATION;
	overlayDark.color = OVERLAYCOLORS[1];
	overlayDark.alpha = dark ? 0.3 : 0.0;
	add(overlayDark);


	for (i in bgDoods)
		i.dance();

	if (songName.toLowerCase() == 'satin panties' || songName.toLowerCase() == 'awooga')
	{
		skipCountdown = true;
		countdownDelay = 0.9;
	}
	
	if (songName.toLowerCase() == 'awooga') makeAwoogaFade();
	
	if (dark)
	{
		cloud4.velocity.x = 2200;
		
		cloudBack.y -= 100;
	}
	
	holdSubdivisions = ClientPrefs.lowQuality ? 1 : 2;
}

function onBeatHit()
{
	for (i in bgDoods)
		i.dance(true);
	if(curSong == 'm.i.l.f')
	{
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
}

function onCountdownTick()
{
	for (i in bgDoods)
		i.dance(true);
}

function onUpdate(elapsed)
{
	if (!ClientPrefs.lowQuality) {
		if(henchmenMoving)
		{
			totalElapsed += elapsed * moveEase;
		
			final f1 = ((Math.sin(totalElapsed) / 2) * moveEase) + 1;
			final f2 = (Math.sin(totalElapsed * 2) * -1.5 * moveEase) + 1;

			bgHenchmen.x = FlxMath.lerp(bgHenchmen.x, 200 + (625 * f1), elapsed * 5);
			bgHenchmen.y = FlxMath.lerp(bgHenchmen.y, 30 + (-70 * f2), elapsed * 5);
		}
	}
}

function onSongStart()
{
	switch (curSong)
	{
		case 'satin-panties':
			if(ClientPrefs.lowQuality) return;
			henchmenIntro.playAnim('intro');

			// FlxTween.tween(henchmenIntro, {y:})

			FlxTween.tween(camFollow, {y: getCharacterCameraPos(boyfriend).y - 1200}, 3.6, {ease: FlxEase.quadOut});
			FlxTween.tween(camGame, {zoom: 0.785}, 4, {ease: FlxEase.quadOut});
			FlxTween.tween(henchmenIntro, {y: henchmenIntro.y - 500}, 2, {ease: FlxEase.quintOut, startDelay: 1});

			// // flxcolor broke ???
			camGame.flash(0xFF000000, 5);
			camGame.visible = true;
			
			FlxTimer.wait(7.5, () -> {
				FlxTween.tween(camHUD, {alpha: 1}, 1.5);
			});
		
		case 'awooga':
			henchmenMoving = false;
			
			camGame.flash(0xFF000000, 5);
			camGame.visible = true;
			FlxTween.tween(camGame, {zoom: 0.775}, 2.8, {ease: FlxEase.quadOut});
	}
}

function onStepHit()
{
	if(ClientPrefs.lowQuality) return;
	if (curSong == 'awooga')
	{
		switch (curStep)
		{
			case 1280:
				camGame.alpha = 0;
		}
	}
	if (curSong == 'high')
	{
		switch (curStep)
		{
			case 1024:
				camGame.alpha = 0;
		}
	}
}


function onCreatePost()
{
	if(ClientPrefs.lowQuality) return;

	switch (curSong)
	{
		case 'satin-panties':
			snapCamToPos(
				getCharacterCameraPos(boyfriend).x - 380, 
				getCharacterCameraPos(boyfriend).y - 600, 
			true);

			for(i in [dad, gf, boyfriend, frontPlane, frontDoods])
				i.y += 450;

			FlxG.camera.zoom = 1.8;
			camGame.visible = false;
			camHUD.alpha = 0;

			modManager.queueFuncOnce(744, ()->{
				henchmen.playAnim('ending', true);
				henchmen.canDance = false;

				dad.playAnim('fail', true);
				dad.specialAnim = true;

				gf.playAnim('fail', true);
				gf.specialAnim = true;

				for(i in bgDoods)
				{
					if(i != speakers)
					{
						i.playAnim("oh", true);
						i.canDance = false;
					}
				}

				FlxTween.num(1, 0.0, 1.5, {onUpdate: (t)->{moveEase = t.value;}, onComplete: (t)->{ 
					henchmenMoving = false;
					FlxTween.tween(bgHenchmen, {x: 730, y: 70}, 2, {ease: FlxEase.quartInOut});
				 }});
			});

			modManager.queueFuncOnce(760, ()->{
				FlxTween.tween(camHUD, {alpha: 0.1}, 1);

				isCameraOnForcedPos = true;
				FlxTween.tween(game, {defaultCamZoom: 1.2}, 2);
				FlxTween.tween(camFollow, {x: 2100, y: -1000}, 2);

				// for(i in [dad, gf, boyfriend, frontPlane, frontDoods])
				// 	FlxTween.tween(i, {y: i.y + 350}, 1.5, {ease: FlxEase.circOut});

				for(i in bgDoods)
					if (i != henchmen && i != bgHenchmen.members[1] && i != frontDoods) FlxTween.tween(i, {alpha: 0.3}, 1.3);

			});

			modManager.queueFuncOnce(810, ()->{
				dad.idleSuffix = '-mad';
				dad.animSuffix = '-mad';
				dad.recalculateDanceIdle();

				gf.playAnim('mad', true);
				gf.specialAnim = true;
				gf.canDance = false;

			});

			modManager.queueFuncOnce(830, ()->{
				for(i in bgDoods)
					if (i != henchmen && i != bgHenchmen.members[1] && i != frontDoods) FlxTween.tween(i, {alpha: 1}, 1.3);

				boyfriend.playAnim("laugh", true);
				boyfriend.specialAnim = true;
				dad.animSuffix = '-mad';

				FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x - 150, y: getCharacterCameraPos(boyfriend).y - 70}, 3, {ease: FlxEase.backInOut});
				FlxTween.tween(game, {defaultCamZoom: 0.75}, 3, {ease: FlxEase.backOut});
			});

			modManager.queueFuncOnce(860, ()->{
				FlxTween.tween(camHUD, {alpha: 1}, 1);
			});

			modManager.queueFuncOnce(885, ()->{
				gf.playAnim('end', true);
				gf.specialAnim = true;
				gf.canDance = true;
			});
		case 'awooga':
			snapCamToPos(getCharacterCameraPos(boyfriend).x - 180, getCharacterCameraPos(boyfriend).y - 350, true);
			FlxG.camera.zoom = 1.3;
			camGame.visible = false;
			henchmenMoving = false;

			var fuckers = bgbros.copy();
			fuckers.push(bgPlane);

			for(i in fuckers)
				i.x += 1400;

			bgHenchmen.y -= 500;

			final flower_data = [
				[50, 150, 1],
				[110, 550, 1.1],
				[350, 195, 1.2],
				[620, 435, 1],
				[770, 535, 0.95],
				[1170, 95, 0.95]
			];
			flowers_group = new FlxTypedGroup();
			add(flowers_group);

			var black_overlay = new FlxSprite(-FlxG.width, -FlxG.height).makeGraphic(FlxG.width * 3, FlxG.height * 3, FlxColor.BLACK);
			black_overlay.alpha = 0;
			black_overlay.scrollFactor.set(0, 0);
			add(black_overlay);

			var spotlightmm = new FlxSprite(230, -300).loadGraphic(Paths.image('backgrounds/week4/awooga_flair/spotlightmm'));
			spotlightmm.blend = BlendMode.ADD;
			spotlightmm.scale.set(2.2, 2.2);
			spotlightmm.updateHitbox();
			spotlightmm.alpha = 0;
			add(spotlightmm);

			var spotlightbf = new FlxSprite(1470, -300).loadGraphic(Paths.image('backgrounds/week4/awooga_flair/spotlightbf'));
			spotlightbf.blend = BlendMode.ADD;
			spotlightbf.scale.set(2.2, 2.2);
			spotlightbf.updateHitbox();
			spotlightbf.alpha = 0;
			add(spotlightbf);

			for(i in 0...flower_data.length){
				var flower = new FlxSprite(flower_data[i][0], flower_data[i][1]).loadGraphic(Paths.image('backgrounds/week4/awooga_flair/flowers' + Std.string(FlxG.random.int(1, 4))));
				flower.camera = camHUD;
				flower.scale.set(flower_data[i][2], flower_data[i][2]);
				flower.updateHitbox();
				flower.blend = BlendMode.ADD;
				flower.angularVelocity = FlxG.random.int(10, 30) * (FlxG.random.bool(50) ? 1 : -1);
				flower.alpha = 0;
				flowers_group.add(flower);
			}
			
			modManager.queueFuncOnce(128, () -> {
				for(i in fuckers)
					FlxTween.tween(i, {x: i.x - 1400}, 5, {ease: FlxEase.quadOut});

				FlxTween.tween(bgHenchmen, {x: 825, y: -40}, 4, {ease: FlxEase.quadIn, onComplete: ()->{
					// moveEase = 1;
					totalElapsed = 0;
					FlxTween.num(0.2, 1.0, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{moveEase = t.value;}});						
					henchmenMoving = true;
				}});

				if (!dark)
				{
					awoogaSunset();
				}
			});

			for(i in [384, 1024]){
				modManager.queueFuncOnce(i, () -> {
					for(flower in flowers_group.members) FlxTween.tween(flower, {alpha: 1}, 5);
					for(i in [spotlightbf, spotlightmm]) FlxTween.tween(i, {alpha: 0.95}, 4.5);
					FlxTween.tween(black_overlay, {alpha: 0.3}, 3.5);
	
					if(ClientPrefs.shaders){
						FlxTween.num(-0.10, -0.3, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('brightness', t.value); }});							
						FlxTween.num(1.15, 1.3, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('contrast', t.value); }});							
						FlxTween.num(0.78, 0.6, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('saturation', t.value); }});							
						FlxTween.num(0.165, 0.18, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customred', t.value); }});							
						FlxTween.num(0.09, 0.04, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customgreen', t.value); }});							
						FlxTween.num(0.155, 0.2, 1.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customblue', t.value); }});	
					}				
				});
			}			

			for(i in [512, 1160]){
				modManager.queueFuncOnce(i, () -> {
					for(flower in flowers_group.members) FlxTween.tween(flower, {alpha: 0}, 1.8);
					for(i in [spotlightbf, spotlightmm]) FlxTween.tween(i, {alpha: 0}, 3);
					FlxTween.tween(black_overlay, {alpha: 0}, 4);

					if(ClientPrefs.shaders){
						FlxTween.num(-0.3, -0.10, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('brightness', t.value); }});							
						FlxTween.num(1.3, 1.15, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('contrast', t.value); }});							
						FlxTween.num(0.6, 0.78, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('saturation', t.value); }});							
						FlxTween.num(0.18, 0.165, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customred', t.value); }});							
						FlxTween.num(0.04, 0.09, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customgreen', t.value); }});							
						FlxTween.num(0.2, 0.155, 2.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customblue', t.value); }});		
					}								
				});
			}
	}
	modManager.setValue("drunk", -0.15);
	
	for (i in [dad, gf, frontDoods])
		i.animateAtlas.useRenderTexture = true;
		
	for (i in [gf, boyfriend, dad, frontDoods])
	{
		i.color = dark ? 0xffa06fa3 : 0xffD199B0;

		var rim = new DropShadowShader();
		rim.color = 0xffFF5500;
		rim.distance = 10;
		rim.attachedSprite = i;
		rim.angle = 90;
		rim.uFrameBounds.value = [-0.2, -0.9, 2, 2];
		rims.push(rim);
				
		i.shader = rim;
	}

}

final FADE_TIME = 100;

function awoogaSunset()
{
	for (i in [cloudSkyDupe, cloudBackDupe, cloudFrontDupe])
		FlxTween.tween(i, {alpha: 1}, FADE_TIME);
		
	FlxTween.tween(skyDupe, {alpha: 1, y: sky.y}, FADE_TIME * 1.5);
	FlxTween.tween(sky, {alpha: 0}, FADE_TIME);
	
	for (i in [cloudSky, cloudBack, cloudFront])
		FlxTween.tween(i, {alpha: 0}, FADE_TIME / 2, {startDelay: FADE_TIME / 3});

	FlxTween.tween(overlayLight, {alpha: 0}, FADE_TIME / 2);
	FlxTween.tween(overlayDark, {alpha: 0.3}, FADE_TIME / 2, {startDelay: FADE_TIME / 4});
	
	FlxTween.tween(sun, {alpha: 0, y: sun.y + sun.height}, FADE_TIME / 1.5);
	FlxTween.tween(cloud3, {alpha: 0}, FADE_TIME / 4);
	
	for (i in bgDoods)
		if(i != henchmen && i != speakers) FlxTween.color(i, FADE_TIME, 0xffFF96AD, 0xffd396ff);
	
	for(i in bgHenchmen.members)
		FlxTween.color(i, FADE_TIME, FlxColor.WHITE, 0xFF885dc9);

	for (i in [gf, boyfriend, dad, frontDoods])
		FlxTween.color(i, FADE_TIME, 0xffD199B0, 0xffa06fa3);
		
	final fuck = new FlxSprite().makeGraphic(1, 1, FlxColor.WHITE);
	fuck.color = 0xffFF5500;
	
	FlxTween.color(fuck, FADE_TIME, 0xffFF5500, 0xFFFFFFFF,
		{
			onUpdate: (t) -> {
				for (i in rims)
					i.color = fuck.color;
			}
		});
		
	FlxTween.color(bgPlane, FADE_TIME, FlxColor.WHITE, 0xFF5E47C5);
}

function makeAwoogaFade()
{
	final pref = 'backgrounds/week4/dark';
	
	skyDupe = makeDupe(sky);
	skyDupe.loadGraphic(Paths.image('$pref/sky'));
	skyDupe.y -= 300;
	
	cloudSkyDupe = makeDupe(cloudSky);
	cloudSkyDupe.loadGraphic(Paths.image('$pref/cloud_sky'));
	
	cloudBackDupe = makeDupe(cloudBack);
	cloudBackDupe.loadGraphic(Paths.image('$pref/cloud_back'));
	
	cloudFrontDupe = makeDupe(cloudFront);
	cloudFrontDupe.loadGraphic(Paths.image('$pref/cloud_front'));
	
	refreshZ();
}

function makeDupe(copy)
{
	var spr = copy.clone();
	spr.scale.set(spr.scale.x, spr.scale.y);
	spr.updateHitbox();
	spr.scrollFactor.set(copy.scrollFactor.x, copy.scrollFactor.y);
	spr.setPosition(copy.x, copy.y);
	spr.zIndex = copy.zIndex + 1;
	spr.alpha = 0.001;
	stage.add(spr);
	
	return spr;
}

var gameovervoiceline:FlxSound;

var voiceline_stuff:Array<Array<Dynamic>> = [
	["kick'n'scratch", 'ks_line_', 7],
	["kick'n'scratch", 'ks_line_', 7]
];
function deathAnimStart() {	
	var voice_to_play:Int = FlxG.random.int(0, 1);
	FlxTween.tween(FlxG.sound.music, {volume: 0.5}, 0.2);
	FlxTimer.wait(0.2, () -> {
		gameovervoiceline = FlxG.sound.play(Paths.sound('gameoverlines/' + voiceline_stuff[voice_to_play][0] + '/' + voiceline_stuff[voice_to_play][1] + FlxG.random.int(1, Std.int(voiceline_stuff[voice_to_play][2]))));
		gameovervoiceline.play();
		gameovervoiceline.onComplete = end_voiceline;
	});	
}

function onGameOverCancel() {
	if (gameovervoiceline != null)
		gameovervoiceline.stop();

	FlxTween.cancelTweensOf(FlxG.sound.music);
	FlxG.sound.music.volume = 1;

	return ScriptConstants.CONTINUE_FUNC;
}

function end_voiceline() {
	FlxTween.tween(FlxG.sound.music, {volume: 1}, 0.2);
}
