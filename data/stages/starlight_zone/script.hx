import funkin.backend.Conductor;
import openfl.filters.ShaderFilter;
import funkin.objects.Bopper;
import funkin.objects.note.PlayField;

final stageDirection:String = 'backgrounds/exe/too-slow/';
var didy = newShader('heat');
var skew = newShader('3D Floor');
var colorcorrection = newShader('colorcorrection');
var camFollowPos:Float;
var totalElapsed:Float = 0;
var staticCounter:Bool = false;
var intro:Bool = true;
var black:FlxSprite;

function onLoad()
{
	initScript('data/scripts/NoteWarning');
	
	camZooming = true;
	camGame.addShader(colorcorrection);

	defaultCamZoom = intro ? 0.75 : 0.45;
	
	songStartCallback = () -> {
		new FlxTimer().start(1.3, (t:FlxTimer) -> {
			startCountdown();
		});
	}
	
	colorcorrection.setFloat('brightness', -0.1);
	colorcorrection.setFloat('contrast', 1.1);
	colorcorrection.setFloat('saturation', 0.6);
	colorcorrection.setFloat('customred', 0.05);
	colorcorrection.setFloat('customgreen', 0.05);
	colorcorrection.setFloat('customblue', 0.1);
	
	blackOverlay = new FlxSprite(-1280, -720).makeGraphic(FlxG.width * 3, FlxG.height * 3, FlxColor.WHITE);
	blackOverlay.color = FlxColor.BLACK;
	blackOverlay.scrollFactor.set(0, 0);
	blackOverlay.cameras = [camGame];
	// blackOverlay.blend = BlendMode.OVERLAY;
	blackOverlay.visible = true;
	blackOverlay.zIndex = 999;
	add(blackOverlay);
	
	mountain = new FlxSprite(-1300, -1200).loadGraphic(Paths.image(stageDirection + '8'));
	mountain.zIndex = -5;
	mountain.scrollFactor.set(0.4, 0.4);
	mountain.shader = skew;
	add(mountain);
	
	fog = new FlxSprite(-1210, -190).loadGraphic(Paths.image(stageDirection + '1'));
	fog.zIndex = 5;
	fog.scrollFactor.set(1.1, 1);
	fog.shader = didy;
	add(fog);
	
	road = new FlxSprite(-1210, 200).loadGraphic(Paths.image(stageDirection + '7'));
	road.zIndex = -1;
	road.scrollFactor.set(1, 1);
	add(road);
	
	shit1 = new FlxSprite(-900, 250).loadGraphic(Paths.image(stageDirection + '2'));
	shit1.zIndex = 3;
	shit1.scrollFactor.set(1, 1);
	add(shit1);
	
	shit2 = new FlxSprite(1500, 380).loadGraphic(Paths.image(stageDirection + '3'));
	shit2.zIndex = 4;
	shit2.scrollFactor.set(1, 1);
	add(shit2);
	
	thing = new FlxSprite(-520, 220).loadGraphic(Paths.image(stageDirection + '4'));
	thing.zIndex = 0;
	thing.scrollFactor.set(1, 1);
	add(thing);
	
	lights = new FlxSprite(-120, -730).loadGraphic(Paths.image(stageDirection + '6'));
	lights.zIndex = -1;
	lights.scrollFactor.set(1, 1);
	add(lights);
	
	lightoverlay = new FlxSprite(95, -920).loadGraphic(Paths.image(stageDirection + '5'));
	lightoverlay.zIndex = -1;
	lightoverlay.scrollFactor.set(1, 1);
	lightoverlay.blend = BlendMode.ADD;
	add(lightoverlay);
	
	fg = new FlxSprite(-1210, 600).loadGraphic(Paths.image(stageDirection + '0'));
	fg.zIndex = 5;
	fg.scrollFactor.set(1.2, 1.2);
	add(fg);
	
	bg1 = new FlxSprite(-1300, -900).loadGraphic(Paths.image(stageDirection + '9'));
	bg1.zIndex = -10;
	bg1.scrollFactor.set(0.3, 0.3);
	add(bg1);
	
	sky = new FlxSprite(-1500, -1000).loadGraphic(Paths.image(stageDirection + '10'));
	sky.zIndex = -15;
	sky.scrollFactor.set(0.1, 0.1);
	add(sky);

	if(!ClientPrefs.lowQuality)
	{
		shadow = new FlxSprite(-450, 350);
		shadow.frames = Paths.getSparrowAtlas(stageDirection + "tooslowbgassets");
		shadow.animation.addByPrefix('idle', 'shadowcorpse', 24, true);
		shadow.animation.play('idle');
		shadow.scrollFactor.set(1, 1);
		shadow.setGraphicSize(Std.int(shadow.width * 1.4));
		shadow.zIndex = 0;
		add(shadow);
	}
	
	floorshadow = new FlxSprite(-1350, 200).loadGraphic(Paths.image(stageDirection + '11'));
	floorshadow.zIndex = 0;
	floorshadow.blend = BlendMode.MULTIPLY;
	add(floorshadow);
	
	lightIntro = new FlxSprite(-350, -600).loadGraphic(Paths.image(stageDirection + '12'));
	lightIntro.zIndex = 2;
	lightIntro.alpha = 0.5;
	lightIntro.blend = BlendMode.ADD;
	// lightIntro.scrollFactor.set(0.1, 0.1);
	add(lightIntro);
	
	moon = new FlxSprite(130, -500).loadGraphic(Paths.image(stageDirection + '13'));
	moon.zIndex = -14;
	// moon.alpha = 0.5;
	moon.scrollFactor.set(0.1, 0.1);
	add(moon);
	
	overlay = new FlxSprite(0, 0).loadGraphic(Paths.image("vignette"));
	overlay.cameras = [camHUD];
	overlay.color = 0xff2E373B;
	overlay.alpha = 0.7;
	overlay.blend = BlendMode.OVERLAY;
	add(overlay);
	
	if(ClientPrefs.flashing)
	{
		staticEvil = new FlxSprite(-30, 0);
		staticEvil.frames = Paths.getSparrowAtlas(stageDirection + 'tooslow_Static');
		staticEvil.animation.addByPrefix('idle', 'staticexport', 24, true);
		staticEvil.animation.play('idle');
		staticEvil.cameras = [camHUD];
		staticEvil.zIndex = 10;
		add(staticEvil);
	}
	
	if(getOption("Jumpscares"))
	{
		uiJumpscare = new Bopper(0, 0).loadAtlas('characters/exe/xenophanes');
		uiJumpscare.addAnimByPrefix('ahh', 'JumpscareUI', 24, false);
		uiJumpscare.scale.set(0.8, 0.8);
		// uiJumpscare.zIndex = -5;
		uiJumpscare.cameras = [camOther];
		uiJumpscare.screenCenter();
		uiJumpscare.x += 5;
		uiJumpscare.visible = false;
		add(uiJumpscare);

		xenoAhh = new FlxSprite(0, 0).loadGraphic(Paths.image(stageDirection + 'xenojumpscare'));
		xenoAhh.cameras = [camHUD];
		xenoAhh.visible = false;
		add(xenoAhh);
	}

	if(!ClientPrefs.lowQuality)
	{
		poster = new FlxSprite(430, -10);
		poster.frames = Paths.getSparrowAtlas(stageDirection + "tooslowbgassets");
		poster.animation.addByPrefix('idle', 'sonicposterloop', 24, true);
		poster.animation.play('idle');
		poster.scrollFactor.set(1, 1);
		poster.zIndex = -1;
		add(poster);

		chicken = new FlxSprite(1150, -300);
		chicken.frames = Paths.getSparrowAtlas(stageDirection + "tooslowbgassets");
		chicken.animation.addByPrefix('idle', 'chickencorpse', 24, true);
		chicken.animation.play('idle');
		chicken.scrollFactor.set(1, 1);
		chicken.zIndex = -1;
		add(chicken);

		penguin = new FlxSprite(1820, 400);
		penguin.frames = Paths.getSparrowAtlas(stageDirection + "tooslowbgassets");
		penguin.animation.addByPrefix('idle', 'penguincorpse', 24, true);
		penguin.animation.play('idle');
		penguin.scrollFactor.set(1, 1);
		penguin.zIndex = 0;
		add(penguin);

		bird = new FlxSprite(640, 900);
		bird.frames = Paths.getSparrowAtlas(stageDirection + "tooslowbgassets");
		bird.animation.addByPrefix('idle', 'birdcorpse', 24, true);
		bird.animation.play('idle');
		bird.scrollFactor.set(1, 1);
		bird.setGraphicSize(Std.int(bird.width * 0.7));
		bird.zIndex = 1;
		add(bird);

		for(i in [chicken,penguin,bird,poster])
			i.color = FlxColor.BLACK;
	}

	for (i in [mountain, fog, shit1, shit2, fg, bg1, lights])
		i.color = FlxColor.BLACK;
		
	FlxTween.tween(fog, {alpha: 0.65}, 10, {type: 4, ease: FlxEase.cubeInOut});
	fog.x -= 10;
	FlxTween.tween(fog, {x: fog.x - 20}, 30, {type: 4, ease: FlxEase.cubeInOut});

	black = new FlxSprite().makeGraphic(1280,720,FlxColor.BLACK);
	black.camera = camHUD;
	black.alpha = 0;
	add(black);

	camHUD.crossCameraBlending = true;
}

function onStepHit()
{
	lightoverlay.alpha = 1 - (FlxG.random.float(0, FlxG.random.int(0, 1)));

	switch (curStep)
	{
		case 48:
			FlxTween.tween(blackOverlay, {alpha: 1}, .25);
		case 52:
			FlxTween.tween(blackOverlay, {alpha: 0}, 2.4);
		case 2628:
			blackOverlay.alpha = 1;
	}
}

function onUpdate(elapsed)
{
	camFollowPos = FlxMath.lerp(camFollowPos, camFollow.x, FlxMath.bound(elapsed * 3, 0, 1));
	var skew_pos:Float = 0.05 * ((camFollowPos - 625) * 0.014);
	
	totalElapsed += elapsed * -1;
	
	if(ClientPrefs.shaders)
	{
		skew.setFloat('curveX', (-0.05) + (skew_pos * 0.3));
		
		didy.setFloat('iTime', totalElapsed * 0.2);
		didy.setFloat('force', 1.0);		
	}
	
	lightIntro.alpha = (lightoverlay.alpha * floorshadow.alpha) * 0.5;
	
	if(ClientPrefs.flashing)
		staticEvil.alpha = staticCounter ? (FlxG.random.float(0.1, 0.3)) : 0;

}

var opp;

function onCreatePost()
{
	opp = getFieldFromID(1);
	playHUD.iconP2.changeIcon("xenoback");
	
	dad.playAnim("idle-alt", false);
	dad.specialAnim = true;
	
	boyfriend.color = 0xff695C59;
	gf.color = 0xff695C59;
	
	initScript('data/scripts/exe_hud');
	skipCountdown = true;
	
	if (intro)
	{
		isCameraOnForcedPos = true;
		camFollow.setPosition(550, -3900);
		FlxG.camera.snapToTarget();
	}

	opp.onNoteMiss.removeAll();
	opp.autoPlayed = false;

	opp.onNoteHit.removeAll();
	opp.onNoteHit.add(notehitRep);
}

function notehitRep(note, field)
{
	note.ignoreNote = true;

	PlayField.characterSing(dad, note, false);

	if (!note.isSustainNote)
	{
		for (sustain in note.tail)
			sustain.blockHit = false; 
	}

	FlxTimer.wait(0.6, ()->{
		note.wasGoodHit = true;

		opp.disposeNote(note);
	});
}

function onSongStart()
{
	if (intro == true)
	{
		FlxTween.tween(camFollow, {y: getCharacterCameraPos(boyfriend).y}, 8, {startDelay: 2.2, ease: FlxEase.expoInOut});
		FlxTween.tween(game, {defaultCamZoom: 0.7}, 9.5, {ease: FlxEase.cubeInOut});
		FlxTween.tween(blackOverlay, {alpha: 0}, 6.4, {ease: FlxEase.cubeOut});
		// camHUD.fade(FlxColor.BLACK, 5);
	}
}

function onEvent(eventName, value1, value2)
{
	switch (eventName)
	{
		case 'Song Events':
			switch (value1)
			{
				case 'TooSlow':
					switch (value2)
					{
						case 'Intro_cam':
							isCameraOnForcedPos = false;
						case 'cameraZoom1':
							isCameraOnForcedPos = true;
							defaultCamZoom -= 0.1;
							FlxTween.tween(camFollow, {x: dad.x + 150, y: dad.y + 185}, 4.5, {startDelay: 1.5, ease: FlxEase.quadOut});
							FlxTween.tween(game, {defaultCamZoom: defaultCamZoom + 0.12}, 4.5, {startDelay: 1.5, ease: FlxEase.quadIn});
						case 'xeno_turn':
							dad.playAnim("turn", true);
							dad.specialAnim = true;

							if(!getOption("Jumpscares"))
							{
								FlxTween.tween(black, {alpha: 1}, 1.2);
								FlxTween.tween(audio, {opponentVolume: 0.3}, 1.2);
							}
							
						case 'xeno_jumpscare':
							if(getOption("Jumpscares"))
							{
								dad.playAnim("jumpscare", true);
								dad.specialAnim = true;
								uiJumpscare.playAnim('ahh');
								uiJumpscare.visible = true;
							}
							
							introDone = true;
							opp.autoPlayed = true;
							
						case 'scary medias':
							defaultCamZoom -= 0.05;
							var stuff = [mountain, fog, shit1, shit2, fg, bg1, lights, boyfriend, gf];
							if(!ClientPrefs.lowQuality)
							{
								stuff.push(chicken);
								stuff.push(penguin);
								stuff.push(bird);
								stuff.push(poster);
							}
							for (i in stuff)
								FlxTween.color(i, 0.5, i.color, FlxColor.WHITE, {ease: FlxEase.quadOut});
							
							FlxTween.tween(floorshadow, {alpha: 0}, 0.5, {ease: FlxEase.quadOut});
							
							tweenColorThing('saturation', 1.0, 0.5);
							tweenColorThing('brightness', -0.1, 0.5);
							tweenColorThing('contrast', 1.0, 0.5);
							tweenColorThing('customred', 0.1, 0.5);
							tweenColorThing('customgreen', 0.1, 0.5);
							tweenColorThing('customblue', 0.1, 0.5);
							FlxTween.tween(game, {health: 1}, 1.5, {ease: FlxEase.expoOut});
							playHUD.iconP2.changeIcon("dxeno");

							boyfriend.playAnim("scared", true);
							boyfriend.specialAnim = true;

							if(!getOption("Jumpscares"))
							{
								FlxTween.tween(black, {alpha: 0}, 1.2, {startDelay: 1});
								FlxTween.tween(audio, {opponentVolume: 1}, 1.2, {startDelay: 0.8});
							}

							//gf.color = FlxColor.WIHTE;
							gf.animSuffix = "-DIE";
						case 'cameraAmy1':
							FlxTween.tween(camFollow, {x: boyfriend.x - 100}, 0.2, {ease: FlxEase.quadOut});
						case 'cameraFree':
							isCameraOnForcedPos = false;
							defaultCamZoom = 0.65;
						case 'lock_in':
							defaultCamZoom += 0.15;
							tweenColorThing('saturation', 0.6, 0.5);
							tweenColorThing('brightness', -0.1, 0.5);
							tweenColorThing('contrast', 1.1, 0.5);
							tweenColorThing('customred', 0.05, 0.5);
							tweenColorThing('customgreen', 0.05, 0.5);
							tweenColorThing('customblue', 0.1, 0.5);
						case 'static':
							if(ClientPrefs.flashing)
							{
								staticCounter = true;
								FlxG.sound.play(Paths.sound('tooslow_static'), 0.25);
									FlxTimer.wait(0.15, ()->{
									staticCounter = false;
								});
							}
						case 'lock_out':
							tweenColorThing('saturation', 1.0, 0.5);
							tweenColorThing('brightness', -0.1, 0.5);
							tweenColorThing('contrast', 1.0, 0.5);
							tweenColorThing('customred', 0.1, 0.5);
							tweenColorThing('customgreen', 0.1, 0.5);
							tweenColorThing('customblue', 0.1, 0.5);
							defaultCamZoom -= 0.225;
						case "cutscene_didy":
							dad.playAnim("dialogue", true);
							dad.specialAnim = true;

							FlxTimer.wait(2.3, ()->{
								boyfriend.playAnim("dialogue", true);
								boyfriend.specialAnim = true;	
							});
						case "ui_jumpscare":
							if(getOption("Jumpscares"))
							{
								staticCounter = true;
								xenoAhh.visible = true;
								FlxG.sound.play(Paths.sound('xenojumpscare'), 0.25);
									FlxTimer.wait(0.4, ()->{
									staticCounter = false;
									xenoAhh.visible = false;
								});
							}
					}
			}
	}
}

function tweenColorThing(variable, value, time)
{
	FlxTween.num(colorcorrection.getFloat(variable), value, time,
	{
		onUpdate: (t) -> {
			colorcorrection.setFloat(variable, t.value);
		}
	});
}
