import funkin.game.shaders.DropShadowShader;
import funkin.utils.MathUtil;
import funkin.states.FreeplayState;
import funkin.objects.Bopper;

import flixel.FlxObject;
import flixel.math.FlxRect;
import flixel.addons.text.FlxTypeText;

var bg_pos:Array<Float> = [-1230, -1270];
var bg_string:String = "backgrounds/stickmin";

function makeStageSprite(x, y, name) {
	var sprite = new FlxSprite(x, y);
	sprite.loadGraphic(Paths.image(bg_string + '/' + name));
	sprite.antialiasing = true;

	return sprite;
}

function makeAnimatedStageSprite(x, y, name, anim_name) {
	var sprite = new FlxSprite(x, y);
	sprite.frames = (Paths.getSparrowAtlas(bg_string + '/' + name));
	sprite.animation.addByPrefix('anim', anim_name, 12, true);
	sprite.animation.addByPrefix('double_time', anim_name, 32, true);
	sprite.animation.play('anim');
	sprite.antialiasing = true;

	return sprite;
}

function makeIntroPiece(x, y, anim_name) {
	var sprite = new FlxSprite();
	sprite.frames = (Paths.getSparrowAtlas(bg_string + '/TitularFullIntro'));
	sprite.animation.addByPrefix(anim_name, anim_name, 24, true);
	sprite.animation.play(anim_name);
	sprite.antialiasing = true;
	sprite.scale.set(0.666, 0.666);
	sprite.setPosition(FlxG.width / 2 - sprite.width / 2 + x, FlxG.height / 2 - sprite.height / 2 + y);
	return sprite;
}


var bg:FlxSprite;
var turbines:FlxSprite;
var speaker:FlxSprite;
var ropes:FlxSprite;
var overlay:FlxSprite;

function onLoad() {
	sky_backdrop = makeStageSprite(bg_pos[0] + 1480, bg_pos[1] + 1000, 'skybackdrop');
	sky_backdrop.scrollFactor.set(0.22, 0.22);
	sky_backdrop.scale.set(1.8, 1.8);
	add(sky_backdrop);

	if (!ClientPrefs.lowQuality) {
		camHenry = new FlxCamera(-700, 0, 640, 720);
		FlxG.cameras.insert(camHenry, FlxG.cameras.list.indexOf(camHUD), false);
		
		turbines = makeAnimatedStageSprite(sky_backdrop.x + 800, sky_backdrop.y + 815, 'backdropanimation', 'seawindmills');
		turbines.scrollFactor.set(0.22, 0.22);
		turbines.scale.set(1.8, 1.8);
		add(turbines);
	}

	charles_crash = new FlxSprite(710, 70);
	charles_crash.frames = (Paths.getSparrowAtlas(bg_string + '/CharlesCrash'));
	charles_crash.animation.addByPrefix("crash", "charlescrash", 24, false);
	charles_crash.animation.play("crash");
	charles_crash.antialiasing = true;
	charles_crash.scrollFactor.set(0.25, 0.25);
	charles_crash.scale.set(1.3, 1.3);
	charles_crash.alpha = 0.0001;
	add(charles_crash);

	backdrop = makeStageSprite(bg_pos[0] + 1080, bg_pos[1] + 1150, 'backdrop');
	backdrop.scrollFactor.set(0.25, 0.25);
	backdrop.scale.set(1.8, 1.8);
	add(backdrop);

	sky = makeStageSprite(bg_pos[0] + 490, bg_pos[1] + 730, 'sky');
	// sky.alpha = 0;
	sky.scrollFactor.set(0.1, 0.1);
	add(sky);
	sky.clipRect = new FlxRect(0, 0, Std.int(sky.width), Std.int(sky.height));
	sky.clipRect.height = sky.height;

	back_leaves = makeAnimatedStageSprite(bg_pos[0] + 1250, bg_pos[1] + 1370, 'backdropanimation', 'bushsway');
	back_leaves.scrollFactor.set(0.7, 0.7);
	back_leaves.scale.set(1.25, 1.25);
	add(back_leaves);

	leaves = makeAnimatedStageSprite(bg_pos[0] + 1650, bg_pos[1] + 1200, 'TitularAnimatedObjects', 'leavesway');
	add(leaves);

	palm_trees_upper = makeAnimatedStageSprite(bg_pos[0] + 940, bg_pos[1] + 45, 'TitularAnimatedObjects', 'palmtreesupper');
	add(palm_trees_upper);

	bg = makeStageSprite(bg_pos[0] - 100, bg_pos[1] + 60, 'stage');
	add(bg);

	if (!ClientPrefs.lowQuality) {
		speaker = new FlxSprite(1020, -110);
		speaker.frames = (Paths.getSparrowAtlas(bg_string + '/TitularAnimatedObjects'));
		speaker.animation.addByPrefix("talk", "speakertalk", 24, true);
		speaker.animation.addByPrefix("idle", "speakertalk0000", 24, true);
		speaker.animation.play('idle');
		speaker.antialiasing = true;
		add(speaker);

		ropes = makeAnimatedStageSprite(bg_pos[0] + 1100, bg_pos[1] + 530, 'TitularAnimatedObjects', 'ropes');
		add(ropes);

		overlay = makeStageSprite(bg_pos[0] + 1150, bg_pos[1] + 420, 'overlay');
		overlay.blend = BlendMode.ADD;
		overlay.zIndex = 20;
		overlay.scrollFactor.set(1.1, 1);
		add(overlay);

	}

	gf_bg = makeAnimatedStageSprite(bg_pos[0] + 2620, bg_pos[1] + 1050, 'TitularAnimatedObjects', 'GFloop');
	add(gf_bg);
	
	skipCountdown = true;
	songEndCallback = test;
}

function test() {
	boyfriend.active = false;
	// last minute fix cuz fuck man
}

function numericForInterval(start, end, interval, func) {
	var index = start;
	while (index < end) {
		func(index);
		index += interval;
	}
}

var colorcorrection = newShader('colorcorrection');
var overlayShader = newShader('heat');
overlayShader.setFloat('force', 0.4);

function onCreatePost(){
	if (!ClientPrefs.lowQuality) {
		if(ClientPrefs.shaders) overlay.shader = overlayShader;

		modManager.queueEase(680, 686, "alpha", 1, "quadIn", 1);
		modManager.queueEase(816, 820, "alpha", 0, "quadIn", 1);
		numericForInterval(880, 1136, 4, (s) -> {
			modManager.queueSet(s, "transformY", 0);
			modManager.queueEase(s, s + 2, "transformY", 10, "cubeOut");
			modManager.queueEase(s + 2, s + 4, "transformY", 0, "quadIn");
		});

		camFollowHenry = new FlxObject(0, 0, 1, 1);
		camFollowHenry.setPosition(300, 400);
		add(camFollowHenry);

		for(i in stage.members) i.cameras = [camHenry, camGame];
		
		camHenry.zoom = 0.95;

		plan = new Bopper();
		plan.loadAtlas(bg_string + '/plan');
		plan.setPosition(0, 180);
		plan.addAnimByPrefix("plan", 'planfullanimation', 24, false);
		plan.alpha = 0.0001;
		plan.cameras = [camHUD];
		plan.zIndex = 20;
		plan.scale.set(0.56, 0.56);
		add(plan);

		camGame.zoom = 1.4;
		camFollow.setPosition(770, -3400);
		FlxG.camera.snapToTarget();
		isCameraOnForcedPos = true;
		camHUD.alpha = 0;
		camGame.visible = false;

		mic_get = makeStageSprite(30, 30, 'MicPopUp');
		mic_get.camera = camOther;
		mic_get.scale.set(1.5, 0);
		add(mic_get);
		
		// Shot 3
		shot3_sky = makeIntroPiece(-480, 160, 'shot3skybackdrop');
		shot3_sky.scale.set(0.7, 0.7);	
		shot3_trees = makeIntroPiece(-400, 160, 'palmtreesshot3');
		shot3_hideout = makeIntroPiece(-480, 190, 'shot3hideout');
		shot3_lighting = makeIntroPiece(-420, 0, 'suncoloureffect3');
		introText = new FlxTypeText(0, 600, 900, '1 hour before The Mission...');
		introText.setFormat(Paths.font("aller.ttf"), 50, 0xFFFFFFFF, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, 0xff000000);
		introText.borderSize = 3;
		introText.delay = 0.08;
		introText.screenCenter(FlxAxes.X);
		introText.sounds = [FlxG.sound.load(Paths.sound('stickmin_blip'))];

		for(i in [shot3_sky, shot3_trees, shot3_hideout, shot3_lighting, introText]){
			i.cameras = [camOther];
			add(i);
		}

		// Shot 2
		shot2_sky = makeIntroPiece(-680, 210, 'shot2skybackdrop');
		shot2_sky.scale.set(0.7, 0.7);	
		shot2_grasssway = makeIntroPiece(-680, 690, 'shot2grasssway');
		shot2_grasssway.scale.set(0.76, 0.76);
		shot2_plants = makeIntroPiece(-400, 160, 'shot2plants');
		shot2_coconut = makeIntroPiece(-440, 760, 'coconutblurry');
		shot2_coconut.scale.set(0.8, 0.8);	
		shot2_lighting = makeIntroPiece(-420, 100, 'suncoloureffect2');

		for(i in [shot2_sky, shot2_plants, shot2_grasssway, shot2_coconut, shot2_lighting]){
			i.cameras = [camOther];
			add(i);
		}

		// Shot 1
		shot1_sea = makeIntroPiece(-400, 100, 'shot1sea');
		shot1_sea.scale.set(0.75, 0.75);
		shot1_building = makeIntroPiece(-300, 100, 'buildingshot1');
		shot1_turbines = makeIntroPiece(300, 550, 'shot1windmills');

		if(ClientPrefs.shaders){
			turbine_rim = new DropShadowShader();
			turbine_rim.setAdjustColor(0, 0, 1, 0);
			turbine_rim.color = 0xFFfcf8c6;
			turbine_rim.angle = 45;
			turbine_rim.distance = 8;
			shot1_turbines.shader = turbine_rim;
			turbine_rim.attachedSprite = shot1_turbines;
			shot1_turbines.animation.onFrameChange.add(function() {
				turbine_rim.updateFrameInfo(shot1_turbines.frame);
			});	
		}
		
		shot1_lighting = makeIntroPiece(-420, 100, 'suncoloureffect1');

		leaf_transition = new FlxSprite(-100, 0);
		leaf_transition.frames = (Paths.getSparrowAtlas(bg_string + '/TitularLeafTransition'));
		leaf_transition.animation.addByPrefix("leaf", "leaftransition", 24, false);
		leaf_transition.alpha = 0.0001;
		leaf_transition.antialiasing = true;
		leaf_transition.scale.set(0.68, 0.68);
		leaf_transition.updateHitbox();

		for(i in [shot1_sea, shot1_turbines, shot1_building, shot1_lighting, leaf_transition]){
			i.cameras = [camOther];
			add(i);
		}

		black_overlay = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		black_overlay.camera = camOther;
		add(black_overlay);

		if(ClientPrefs.shaders){
			colorcorrection.setFloat('brightness', -0.05);
			colorcorrection.setFloat('contrast', 1.1);
			colorcorrection.setFloat('saturation', 0.93);
			colorcorrection.setFloat('customred', 0.01);
			colorcorrection.setFloat('customgreen', 0.04);
			colorcorrection.setFloat('customblue', 0.022);
	
			camGame.addShader(colorcorrection);
	
			modManager.queueFuncOnce(558, () -> {
				FlxTween.tween(overlay, {alpha: 0.8}, 5);
	
				FlxTween.num(-0.05, -0.25, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('brightness', t.value); }});							
				FlxTween.num(1.1, 1.25, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('contrast', t.value); }});							
				FlxTween.num(0.93, 0.82, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('saturation', t.value); }});							
				FlxTween.num(0.01, 0.07, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customred', t.value); }});							
				FlxTween.num(0.04, 0.12, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customgreen', t.value); }});							
				FlxTween.num(0.022, 0.105, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customblue', t.value); }});		
			});
	
			modManager.queueFuncOnce(680, () -> {
				FlxTween.tween(overlay, {alpha: 0.3}, 5);
				FlxTween.num(-0.25, -0.05, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('brightness', t.value); }});							
				FlxTween.num(1.25, 1.1, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('contrast', t.value); }});							
				FlxTween.num(0.82, 0.93, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('saturation', t.value); }});							
				FlxTween.num(0.07, 0.01, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customred', t.value); }});							
				FlxTween.num(0.12, 0.04, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customgreen', t.value); }});							
				FlxTween.num(0.105, 0.022, 5.5, {ease: FlxEase.quintOut, onUpdate: (t)->{ colorcorrection.setFloat('customblue', t.value); }});		
			});
		}
	}

	// game over screen stuff
	white_fail = makeStageSprite(0, 0, 'fail/vignette');
	fail = makeStageSprite(0, 0, 'fail/fail');
	fails = makeStageSprite(0, 0, 'fail/fails');
	fails.setPosition(FlxG.width - fails.width - 30, FlxG.height - fails.height - 20);
	fails_count = new FlxText(0, fails.y + 8, 500, '2').setFormat(Paths.font("aller.ttf"), 67, 0xFFFFFFFF, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, 0xFF000000);
	fails_count.borderSize = 2.4;
	fails_count.scale.set(0.8, 1);

	retry_arrow = makeStageSprite(0, 0, 'fail/retry_arrow');
	retry_arrow.setPosition(30, FlxG.height - retry_arrow.height - 20);
	retry_text = makeStageSprite(0, 0, 'fail/retry_text');

	menu_button = makeStageSprite(0, 0, 'fail/menu_button');
	menu_button.setPosition(225, FlxG.height - menu_button.height - 28);
	menu_text = makeStageSprite(0, 0, 'fail/menu_text');

	menu_text.setPosition(menu_button.x + 30, menu_button.y + 20);
	retry_text.setPosition(retry_arrow.x + 40, retry_arrow.y + 35);

	text = makeStageSprite(0, 0, 'fail/text_1');

	hud_mouse = new FlxSprite().makeGraphic(2, 2, FlxColor.RED);

	for(i in [white_fail, fail, fails, fails_count, retry_arrow, retry_text, menu_button, menu_text, text, hud_mouse]){
		i.camera = camOther;
		i.alpha = 0;
		add(i);
	}
}

function onSongStart(){
	if (ClientPrefs.lowQuality){
		sky.alpha = 0;		
		backdrop.scale.set(1.8, 1.8);
		back_leaves.y -= 40;
		back_leaves.scale.set(1.5, 1.5);
		return;
	}
	camOther.fade(FlxColor.WHITE, 1, false, () -> {
		black_overlay.alpha = 0;
		camOther.fade(FlxColor.WHITE, 2, true);
	});
}

var can_restart:Bool = false;
function onBeatHit(){
	if (ClientPrefs.lowQuality) return;
	if (camZooming && ClientPrefs.camZooms && curBeat % beatsPerZoom == 0)
	{
		camHenry.zoom += 0.015 * camZoomingMult;
	}	
}

var totalElapsed:Float = 0;
function onUpdate(elapsed){
	fails_count.x = fails.x - 200;

	if(can_restart){
		hud_mouse.setPosition(FlxG.mouse.gameX, FlxG.mouse.gameY);

		if(controls.ACCEPT) end_game_over('retry');
		if(controls.BACK) end_game_over('menu');

		retry_arrow.scale.set(FlxMath.lerp(retry_arrow.scale.x, (click_button(retry_arrow) ? 1.05 : 1), FlxMath.bound(0, 1, elapsed * 20)), retry_arrow.scale.x);
		retry_arrow.x = 30 + retry_arrow.width - retry_arrow.width * retry_arrow.scale.x;

		menu_button.scale.set(FlxMath.lerp(menu_button.scale.x, (click_button(menu_button) ? 1.05 : 1), FlxMath.bound(0, 1, elapsed * 20)), menu_button.scale.x);
		menu_button.x = 225 + menu_button.width - menu_button.width * menu_button.scale.x;

		if(!ClientPrefs.lowQuality && ClientPrefs.shaders){
			retry_arrow.shader.setFloat('contrast', click_button(retry_arrow) ? 20 : 1);
			menu_button.shader.setFloat('contrast', click_button(menu_button) ? 20 : 1);
		}

		menu_text.y = menu_button.y + 20;
		menu_text.alpha = menu_button.alpha;
		retry_text.y =  retry_arrow.y + 35;
		retry_text.alpha = retry_arrow.alpha;

		if(click_button(retry_arrow)){
			if(FlxG.mouse.justPressed){
				end_game_over('retry');
			}
		}
		else if(click_button(menu_button)){
			if(FlxG.mouse.justPressed){
				end_game_over('menu');
			}
		}
	}
	
	if (ClientPrefs.lowQuality) return;
	totalElapsed += elapsed;
	if(ClientPrefs.shaders) overlayShader.setFloat('iTime', totalElapsed);
	if (camZooming) camHenry.zoom = MathUtil.decayLerp(camHenry.zoom, 0.95, 6.25 * camZoomingDecay, elapsed);	
}

function end_game_over(select:String){
	switch(select){
		case "retry":
			FlxG.resetState();
		case "menu":
			FlxG.switchState(new FreeplayState());
			FunkinSound.playMusic(Paths.music('freakyMenu'));
	}
}

function click_button(button:FlxSprite):Bool
{
	return (hud_mouse.x > button.x && (button.x + button.width) > hud_mouse.x) && (hud_mouse.y > button.y && (button.y + button.height) > hud_mouse.y);
}	

function onEvent(eventName, value1, value2){
	switch(eventName){
		case 'Add Camera Zoom':
			if (ClientPrefs.lowQuality) return;
			if (ClientPrefs.camZooms && camHenry.zoom < 1.35)
			{
				var camZoom:Float = Std.parseFloat(value1);
				if (Math.isNaN(camZoom)) camZoom = 0.015;
				
				camHenry.zoom += camZoom;
			}

		case "Song Events":
			switch(value1){
				case "Intro":
					if (ClientPrefs.lowQuality) return;
					switch(value2){
						case "Shot 1":
							FlxTween.tween(shot1_building, {x: shot1_building.x - 50}, 5);
							FlxTween.tween(shot1_sea, {x: shot1_sea.x - 20}, 5);
							FlxTween.tween(shot1_turbines, {x: shot1_turbines.x - 20}, 5);
						case "Shot 2":
							for(i in [shot1_sea, shot1_building, shot1_turbines, shot1_lighting]) i.destroy();
							FlxTween.tween(shot2_coconut, {x: shot2_coconut.x + 120}, 5);
							FlxTween.tween(shot2_grasssway, {x: shot2_grasssway.x + 80}, 5);
							FlxTween.tween(shot2_plants, {x: shot2_plants.x + 50}, 5);
							FlxTween.tween(shot2_sky, {x: shot2_sky.x + 20}, 5);
						case "Shot 3":
							for(i in [shot2_coconut, shot2_grasssway, shot2_plants, shot2_sky, shot2_lighting]) i.destroy();
							FlxTween.tween(shot3_sky, {y: shot3_sky.y - 17}, 5);
							FlxTween.tween(shot3_trees, {y: shot3_trees.y - 25}, 5);
							FlxTween.tween(shot3_hideout, {x: shot3_hideout.x - 15, y: shot3_hideout.y - 30}, 5);

							FlxTween.tween(shot3_trees.scale, {x: 0.68, y: 0.68}, 5);
							FlxTween.tween(shot3_hideout.scale, {x: 0.69, y: 0.69}, 5);

							introText.start();

						case "Shot 3.5":
							leaf_transition.alpha = 1;
							leaf_transition.animation.play('leaf', true);
							FlxTimer.wait(1.04166666667, () -> {						
								for(i in [shot3_hideout, shot3_sky, shot3_trees, shot3_lighting, introText]) i.destroy();
							
								boyfriend.idleSuffix = '-intro';
								dad.idleSuffix = '-intro';
								overlay.alpha = 0;
								camGame.visible = true;
								camHenry.visible = false;
								FlxTween.tween(camFollow, {y: 500}, 4, {ease: FlxEase.quadInOut});
								FlxTween.tween(camGame, {zoom: 0.6}, 3.5, {ease: FlxEase.quadInOut});
								FlxTween.tween(overlay, {alpha: 0.33}, 1, {startDelay: 2.5, ease: FlxEase.quadInOut, onComplete: () -> {
									boyfriend.idleSuffix = '';
									dad.idleSuffix = '';
								}});
			
								FlxTween.num(sky.height, 0, 2.5, {startDelay: 2.7, onUpdate: (t) -> {
									sky.clipRect.height = t.value;
								}});
			
								for(i in [sky_backdrop, turbines]){
									i.y += 265;
									FlxTween.tween(i, {y: i.y - 265}, 1.8, {startDelay: 3, ease: FlxEase.smootherStepOut});	
								}
								backdrop.y += 250;
								FlxTween.tween(backdrop, {y: backdrop.y - 250}, 1.8, {startDelay: 3, ease: FlxEase.smootherStepOut});
								backdrop.scale.set(2, 2);
								FlxTween.tween(backdrop.scale, {x: 1.8, y: 1.8}, 2, {startDelay: 3, ease: FlxEase.smootherStepOut});
			
								back_leaves.y -= 90;
								back_leaves.scale.set(1.9, 2.5);
								FlxTween.tween(back_leaves, {y: back_leaves.y + 50}, 1.5, {startDelay: 2.8, ease: FlxEase.smootherStepOut});
								FlxTween.tween(back_leaves.scale, {x: 1.5, y: 1.5}, 2, {startDelay: 3, ease: FlxEase.smootherStepOut});
							});							

						case "Mic":
							FlxTween.tween(mic_get.scale, {x: 0.8, y: 0.8}, 0.15, {ease: FlxEase.bounceOut});
							FlxTween.tween(mic_get, {alpha: 0}, 0.8, {startDelay: 0.8});
					}
					
				case "Henry Camera":
					if (ClientPrefs.lowQuality) return;
					switch(value2){
						case "In":
							camHenry.x = -660;
							camHenry.visible = true;
							camHenry.width = 640;
							FlxTween.tween(camHenry, {x: 0}, 1.2, {ease: FlxEase.quartOut});
							isCameraOnForcedPos = true;
							camFollow.x -= 100;
							camFollow.y += 40;

						case "Full":
							FlxTween.tween(camHenry, {width: 1280}, 0.66, {ease: FlxEase.expoIn, onComplete: (t) -> {
								camGame.zoom = camHenry.zoom;
								defaultCamZoom = camHenry.zoom;
								// isCameraOnForcedPos = true;
								camFollow.setPosition(camFollowHenry.x + 320, camFollowHenry.y);
								FlxG.camera.snapToTarget();
								camHenry.visible = false;
								isCameraOnForcedPos = false;
								defaultCamZoom = 0.78;
							}});
					}

				case "Plan":
					if (ClientPrefs.lowQuality) return;
					switch(value2){
						case "on":
							black_overlay.camera = camHUD;
							FlxTween.tween(black_overlay, {alpha: 0.6}, 0.5);
							plan.alpha = 1;
							plan.playAnim('plan');
						case "off":
							FlxTween.tween(black_overlay, {alpha: 0}, 0.5);
							FlxTween.tween(plan, {alpha: 0}, 0.2, {startDelay: 0.3});
							FlxTween.tween(plan, {y: plan.y - 1000}, 1.6, {ease: FlxEase.backIn});
							FlxTween.tween(plan, {x: plan.x + 200}, 0.8, {ease: FlxEase.quadInOut});
							FlxTween.tween(plan, {angle: -8}, 0.2, {ease: FlxEase.cubeIn});
					}
				case "Greatest Plan":
					if(!ClientPrefs.lowQuality){
						switch(value2){
							case "start":
								speaker.animation.play("talk", true);
								charles_crash.alpha = 1;
								charles_crash.animation.play('crash');
							case "crash":
								speaker.active = false;
								FlxG.camera.shake(0.01, 0.2);
						}		
					}						

				case "Fail":
					camHUD.alpha = 0;
					canPause = false;
					FlxG.save.data.henryFailCharles = true;
					FlxG.save.flush();
					show_fail(false);

				case "BG Objects Speed":
					if (ClientPrefs.lowQuality) return;
					var objects = [turbines, ropes, leaves, back_leaves, gf_bg];
					switch(value2){
						case "fast": for(i in objects) i.animation.play('double_time', true);
						default: for(i in objects) i.animation.play('anim', true);
					}
			}
	}
}


var can = true;

function onGameOver() {
	if (can) {
		FlxG.save.data.henryFailGameOver = true;
		FlxG.save.flush();

		if(!ClientPrefs.lowQuality){
			camHenry.visible = false;
			if(ClientPrefs.shaders){
				for(i in [menu_button, retry_arrow]){
					var exposure = newShader('colorcorrection');
					exposure.setFloat('contrast', 1);
					exposure.setFloat('saturation', 1);
					i.shader = exposure;
				}
			}
		}
		
		
		sky.alpha = 0;
		boyfriend.stunned = true;
		dad.stunned = true;
		boyfriend.playAnim('gameover');
		PlayState.deathCounter++;

		playHUD.updateIconScale = false;
		camZooming = false;

		FlxTween.cancelTweensOf(game);
		FlxTween.cancelTweensOf(camFollow);
		defaultCamZoom = 0.95;
		FlxTween.tween(game, {defaultCamZoom: 1.2}, 0.4, {ease: FlxEase.bounceOut, onUpdate: (t) -> {
			camGame.zoom = defaultCamZoom;
		}});
		FlxG.sound.play(Paths.sound('fnf_loss_sfx'));

		isCameraOnForcedPos = true;
		camFollow.setPosition(boyfriend.getGraphicMidpoint().x - 20, boyfriend.getGraphicMidpoint().y);
		FlxG.camera.snapToTarget();

		FlxTimer.wait(0.5, () -> {
			FlxTween.tween(camHUD, {alpha: 0}, 1);
		});

		FlxTimer.wait(3, () -> {
			dad.playAnim('gameover');
			camFollow.setPosition(890, 450);
			FlxG.camera.snapToTarget();
			camGame.zoom = defaultCamZoom = 0.5;
			FlxTimer.wait(2, () -> {
				text.loadGraphic(Paths.image(bg_string + '/fail/text_2'));
				show_fail(true);
			});
		});		

		persistentUpdate = false;
		canPause = false;
		isDead = true;

		KillNotes();		
		for (i in [audio.playerVocals, audio.opponentVocals]) for (j in i) j.kill();
		audio.inst.kill();

		return ScriptConstants.STOP_FUNC;
	}
}

function show_fail(gameover:Bool){
	for(i in [gf_bg, leaves, ropes, palm_trees_upper, dad, boyfriend, back_leaves, turbines, charles_crash]) if(i != null) i.active = false;
	white_fail.alpha = 1;
	fail.alpha = 1;
	fail.setPosition(FlxG.width / 2 - fail.width / 2, 50);
	text.setPosition(FlxG.width / 2 - text.width / 2, 350);
	FlxG.sound.play(Paths.sound('henry_gameover_sound'));

	var total_fails:Int = 0;
	if(FlxG.save.data.henryFailCharles) total_fails += 1;
	if(FlxG.save.data.henryFailGameOver) total_fails += 1;

	fails_count.text = '${total_fails}';

	for(i in 0...7){
		FlxTimer.wait(0.2 - (i * 0.03), () -> {
			fail.setPosition(FlxG.width / 2 - fail.width / 2 - (FlxG.random.float(-3, 3) * i), 50 - (FlxG.random.float(-3, 3) * i));
		});
	}

	FlxTimer.wait(0.5, () -> {
		FlxG.mouse.visible = gameover;
		FlxTween.tween(text, {alpha: 1, y: 370}, 1, {ease: FlxEase.quadInOut});
		FlxTimer.wait(0.5, () -> {
			fails.x += 100;
			FlxTween.tween(fails_count, {alpha: 1}, 1, {ease: FlxEase.smootherStepInOut});
			FlxTween.tween(fails, {alpha: 1, x: fails.x - 100}, 1, {ease: FlxEase.smootherStepInOut});
			if(gameover){				
				for(i in [retry_arrow, menu_button]){
					i.y += 100;
					FlxTween.tween(i, {alpha: 1, y: i.y - 100}, 1, {ease: FlxEase.smootherStepInOut});
				}
				can_restart = true;
			}
		});
	});

	if(!gameover){
		persistentUpdate = false;
		paused = true;
		for (i in [audio.playerVocals, audio.opponentVocals]) for (j in i) j.kill();
		audio.inst.kill();

		FlxTimer.wait(3.5, () -> {
			camOther.fade(FlxColor.BLACK, 2, false, () -> {
				FlxTimer.wait(1.5, () -> {
					endSong();
				});
			});
		});
	}
}