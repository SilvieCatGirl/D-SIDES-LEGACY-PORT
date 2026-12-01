import openfl.filters.ShaderFilter;

import funkin.objects.Bopper;
import funkin.game.shaders.ColorSwap;

import openfl.filters.ShaderFilter;
import flixel.util.FlxDestroyUtil;
import flixel.math.FlxAngle;

var bg_pos:Array<Float> = [-630, -270];
var bg_string:String = "backgrounds/week1";

var eb1 = null;
var eb2 = null;
var lcd = null;
var heat = null;
var distort = null;
var screenshader = null;
var glitch = null;
var chroma = null;
var angel = null;
var bgScreenshader = null;
var didy = null;
var dies = null;

final FULLSHADERS = !ClientPrefs.lowQuality && ClientPrefs.shaders;


function setupShaders()
{
	eb1 = newShader('takebacks/eb1');
	eb1.setFloatArray('i_colour1', [137 / 255, 0, 137 / 255]);
	eb1.setFloatArray('i_colour2', [55 / 255, 89 / 255, 150 / 255]);

	eb2 = newShader('takebacks/eb2');
	eb2.setFloatArray('i_colour1', [37 / 255, 150 / 255, 190 / 255]);
	eb2.setFloatArray('i_colour2', [137 / 255, 0, 137 / 255]);
	eb2.setFloatArray('i_colour3', [55 / 255, 0, 55 / 255]);

	bgScreenshader = newShader('barrel');
	bgScreenshader.setFloat('dis1', -1.5);
	bgScreenshader.setFloat('dis2', -1.5);
	bgScreenshader.setFloat('zoom', -0.3);
	screenshader = newShader('barrel');

	if(FULLSHADERS)
	{
		lcd = newShader('lcd');
		heat = newShader('heat');
		distort = newShader('PanoPerspective');
		glitch = newShader('glitch');
		chroma = newShader('chromaticaberration');

		angel = newShader('angel');
		angel.setFloat('stronk', 1);
		angel.setFloatArray('pixel', [2, 2]);

		didy = newShader('takebacks/didy');
		didy.setFloat('iTime', 0);

		dies = newShader('takebacks/disintegrate');
		dies.setFloat('iTime', 0);
	}
}

var popupcounter: Float = 1;

var bgCam = FlxCamera;
var diddyPoses = FlxString = "-ALT";
var computer = FlxSprite;
var atem = FlxSprite;
var effectdidy:Float = 0;
var hudCameraThing:Float = 0.85;
var glitchvalue:Float;
var glitchvalue2:Float;
var yeah:Float;
var epic:Bool = false;
var camrotation:Bool = true;
var bgpoop:Array<FlxSprite> = [];
var housepoop:Array<FlxSprite> = [];
var eyespoop:Array<FlxSprite> = [];

var isEnding: Bool = false;
var glitch_ending: Float = 0.1;

function onLoad()
{
	setupShaders();
	camZooming = true;
	
	defaultCamZoom = 0.40;
	
	bgCam = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(bgCam, FlxG.cameras.list.indexOf(camGame), false);
	camGame.bgColor = 0x0;
	followingCams.push(bgCam);
	
	bgCam2 = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(bgCam2, FlxG.cameras.list.indexOf(camGame), false);
	bgCam2.bgColor = 0x0;
	followingCams.push(bgCam2);
	
	bgCam3 = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(bgCam3, FlxG.cameras.list.indexOf(camGame), false);
	bgCam3.bgColor = 0x0;
	followingCams.push(bgCam3);
	
	bgCam4 = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(bgCam4, FlxG.cameras.list.indexOf(camGame), false);
	bgCam4.bgColor = 0x0;
	// followingCams.push(bgCam4);
	
	monitor = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(monitor, FlxG.cameras.list.indexOf(camOther), false);
	monitor.bgColor = 0x0;
	
	staticCam = new FlxCamera(0, 0, 1280, 720, 1); // must be a FunkinCamera in your build
	staticCam.bgColor = 0x0;
	staticCam.crossCameraBlending = true;
	FlxG.cameras.insert(staticCam, FlxG.cameras.list.indexOf(monitor) + 1, false);

	
	overlayCam = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(overlayCam, FlxG.cameras.list.indexOf(camHUD), false);
	overlayCam.bgColor = 0x0;
	// followingCams.push(monitor);
	
	overlayCam2 = new FlxCamera(0, 0, 1280, 720, 1);
	FlxG.cameras.insert(overlayCam2, FlxG.cameras.list.indexOf(overlayCam), false);
	overlayCam2.bgColor = 0x0;
		
	bg = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/floor'));
	bg.scale.set(1.8, 1.8);
	bg.screenCenter(FlxAxes.X);
	bg.x += 80;
	bg.y -= 600;
	bg.antialiasing = false;
	add(bg);

	cactus = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/cactu'));
	cactus.zIndex = -3;
	housepoop.push(cactus);

	house1 = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/house1'));
	house1.zIndex = -4;
	housepoop.push(house1);

	house2 = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/house2'));
	house2.zIndex = -5;
	housepoop.push(house2);

	house3 = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/house3'));
	house3.zIndex = -6;
	housepoop.push(house3);

	house4 = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/house4'));
	house4.zIndex = -5;
	housepoop.push(house4);

	house5 = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/house5'));
	house5.zIndex = -6;
	housepoop.push(house5);

	door = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/door'));
	door.zIndex = -1;
	door.scale.set(1.8, 1.8);
	door.screenCenter(FlxAxes.X);
	door.x += 80;
	door.y -= 600;
	door.antialiasing = false;
	add(door);

	for(i in housepoop){
		i.scale.set(1.8, 1.8);
		i.screenCenter(FlxAxes.X);
		i.x += 80;
		i.y -= 600;
		i.antialiasing = false;
		i.shader = dies;
		add(i);
	}
	
	gradientBg = new FlxSprite(600, 150).loadGraphic(Paths.image('gradient'));
	gradientBg.zIndex = -1;
	gradientBg.scrollFactor.set(0.5, 0.5);
	gradientBg.scale.set(100, 0.8);
	gradientBg.color = FlxColor.BLACK;
	add(gradientBg);
	
	blackOverlay = new FlxSprite(0, 0).makeGraphic(FlxG.height * 3.5, FlxG.height * 3, FlxColor.BLACK);
	// fadeEnd.y = gradientBg.y + gradientBg.height;
	// fadeEnd.x = gradientBg.x - (gradientBg.width*100);
	blackOverlay.scrollFactor.set(0, 0);
	blackOverlay.screenCenter();
	blackOverlay.zIndex = 10;
	blackOverlay.cameras = [overlayCam];
	// blackOverlay.visible = false;
	add(blackOverlay);
	
	fadeEnd = new FlxSprite(300, 10).makeGraphic(gradientBg.width * 200, 500, FlxColor.BLACK);
	fadeEnd.y = gradientBg.y + gradientBg.height;
	fadeEnd.x = gradientBg.x - (gradientBg.width * 100);
	fadeEnd.zIndex = -1;
	add(fadeEnd);
	
	introText = new FlxText(0, 0, 0, "", 32);
	introText.scrollFactor.set(0, 0);
	introText.setFormat(Paths.font("snes.ttf"), 15, FlxColor.WHITE, FlxTextAlign.CENTER);
	introText.cameras = [overlayCam];
	introText.zIndex = 10;
	add(introText);
	
	atem = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/intro/atem'));
	atem.scrollFactor.set(0, 0);
	atem.setGraphicSize(Std.int(atem.width * 0.3));
	atem.screenCenter();
	atem.antialiasing = false;
	atem.cameras = [overlayCam];
	atem.zIndex = 11;
	atem.alpha = 0;
	// atem.color = FlxColor.BLACK;
	// atem.scale.set(0.5, 0.5);
	add(atem);
	
	logo = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/intro/logo'));
	logo.scrollFactor.set(0, 0);
	logo.screenCenter();
	logo.x -= 10;
	logo.y -= 10;
	logo.antialiasing = false;
	logo.cameras = [overlayCam];
	logo.zIndex = 11;
	logo.visible = false;
	add(logo);
	
	scare = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/intro/scare'));
	scare.scrollFactor.set(0, 0);
	// scare.setGraphicSize(Std.int(logo.width * 0.8));
	scare.screenCenter();
	scare.y += 10;
	scare.antialiasing = false;
	scare.cameras = [overlayCam];
	scare.zIndex = 11;
	scare.visible = false;
	add(scare);

	computer2 = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, 0xff0C0C0F);
	computer2.blend = BlendMode.ADD;
	computer2.cameras = [monitor];
	//computer2.alpha = 0;
	add(computer2);

	blackfade = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
	blackfade.cameras = [staticCam];
	blackfade.alpha = 1;
	blackfade.zIndex = 999;
	add(blackfade);
	
	computer = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/intro/screen'));
	computer.origin.set(computer.width / 2, computer.height / 2);
	computer.screenCenter(FlxAxes.X);
	computer.x -= 20;
	computer.cameras = [monitor];
	//computer.alpha = 0;
	add(computer);

	camHUD.bgColor = 0x0;

	bgCam4.crossCameraBlending = true;
	overlayCam2.crossCameraBlending = true;
	
	colorbg3 = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.WHITE);
	colorbg3.cameras = [overlayCam2];
	colorbg3.alpha = 0;
	add(colorbg3);
	
	colorbg1 = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.RED);
	// colorbg1.zIndex = -10;
	colorbg1.blend = BlendMode.COLOR;
	colorbg1.cameras = [overlayCam2];
	colorbg1.alpha = 0;
	add(colorbg1);
	
	invert = new FlxSprite().makeGraphic(1280, 720 / 0.25, FlxColor.WHITE);
	invert.scrollFactor.set();
	invert.screenCenter();
	invert.x = (FlxG.width / 2);
	invert.blend = BlendMode.EXCLUSION;
	invert.camera = overlayCam2;
	invert.alpha = 0.0;
	invert.origin.set(0, invert.height /2);
	invert.angle = 45;
	add(invert);
	
	colorbg2 = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.WHITE);
	colorbg2.blend = BlendMode.COLORBURN;
	colorbg2.cameras = [overlayCam2];
	colorbg2.alpha = 0;
	add(colorbg2);
	
	bgblack1 = new FlxSprite(0, 0).makeGraphic(FlxG.width * 4, FlxG.height * 4, FlxColor.BLACK);
	bgblack1.cameras = [bgCam2];
	bgblack1.zIndex = -999;
	bgblack1.screenCenter();
	bgblack1.alpha = 0;
	add(bgblack1);
	
	vid = new FunkinVideoSprite();
	vid.onFormat(() -> {
		vid.setGraphicSize(FlxG.width*1.01);
	});
	vid.load(Paths.video("NTB1"), [FunkinVideoSprite.muted]);
	vid.alpha = 0;
	vid.zIndex = 991;
	vid.cameras = [bgCam4];
	vid.blend = BlendMode.ADD;
	vid.y -= 30;
	add(vid);

	ending = new FunkinVideoSprite();
	ending.onFormat(() -> {
		ending.setGraphicSize(FlxG.width);
	});
	ending.load(Paths.video("NTB2"), [FunkinVideoSprite.muted]);
	ending.zIndex = 991;
	ending.cameras = [camHUD];
	//ending.screenCenter();
	add(ending);

	heads = new FlxBackdrop(Paths.image(""), FlxAxes.XY, 0, 0);
	//heads.color = 0xff363636;
	heads.frames = Paths.getSparrowAtlas("backgrounds/roots/no-take-backs/head spin");
	heads.scale.set(1.5, 1.5);
	heads.antialiasing = false;
	heads.animation.addByPrefix('idle', 'Headspin', 24, true);
	heads.animation.play('idle');
	//heads.shader = blur;
	heads.blend = BlendMode.EXCLUSION;
	//heads.alpha = 0.3;
	//heads.zIndex = -10;
	heads.velocity.x = 200;
	heads.y += 10;
	//heads.shader = lcd;
	heads.visible = false;
	heads.cameras = [overlayCam2];
	add(heads);

	didy2 = new FlxSprite().makeGraphic(FlxG.width*3,FlxG.height*3,FlxColor.BLACK);
	didy2.scrollFactor.set(0,0);
	didy2.screenCenter();
	didy2.alpha = 0;
	didy2.cameras = [overlayCam2];
	didy2.zIndex = 999;
	add(didy2);

	didy3 = new FlxSprite().makeGraphic(FlxG.width*3.5,FlxG.height*3.5,FlxColor.BLACK);
	didy3.scrollFactor.set(0,0);
	didy3.screenCenter();
	didy3.alpha = 0;
	didy3.x += 200;
	didy3.cameras = [camGame];
	didy3.zIndex = 999;
	add(didy3);

	sonisending = new FlxSprite().loadGraphic(Paths.image('backgrounds/roots/no-take-backs/ending'));
	//sonisending.zIndex = -3;
	//sonisending.scrollFactor.set(0.8, 0.8);
	sonisending.cameras = [camHUD];
	sonisending.screenCenter();
	sonisending.alpha = 0;
	add(sonisending);

	dance2 = new FlxBackdrop(Paths.image(""), FlxAxes.X, 50, 0);
	dance2.frames = Paths.getSparrowAtlas("backgrounds/roots/no-take-backs/ntb dance");
	dance2.scale.set(0.9, 0.9);
	dance2.antialiasing = false;
	dance2.animation.addByPrefix('idle', 'Dance', 5, true);
	dance2.animation.play('idle');
	dance2.velocity.x = 50;
	dance2.y += 120;
	dance2.color = 0xff632020;
	dance2.zIndex = -1;
	dance2.visible = false;
	add(dance2);

	dance = new FlxBackdrop(Paths.image(""), FlxAxes.X, 150, 0);
	dance.frames = Paths.getSparrowAtlas("backgrounds/roots/no-take-backs/ntb dance");
	dance.scale.set(1.1, 1.1);
	dance.antialiasing = false;
	dance.animation.addByPrefix('idle', 'Dance', 5, true);
	dance.animation.play('idle');
	dance.velocity.x = 100;
	dance.y += 120;
	dance.color = 0xffFA5C5C;
	dance.zIndex = -1;
	dance.visible = false;
	add(dance);

	for (i in 0...600)
	{
		poop = new FlxSprite(30, 10).makeGraphic(10, 500, FlxColor.WHITE);
		poop.scale.set(1, 0.5 + (FlxG.random.float(0, 10) * 0.02));
		poop.scrollFactor.set(0.3, 0.3);
		// poop.color = FlxColor.BLACK;
		poop.origin.set(poop.width / 2, poop.height);
		poop.cameras = [bgCam2];
		poop.zIndex = -20;
		poop.ID = i;
		poop.setPosition(-680 + (poop.ID * poop.width), poop.y + 300);
		
		FlxTween.tween(poop, {alpha: 0 + (FlxG.random.float(0, 10) * 0.05)}, 2 + ((FlxG.random.float(0, 20) * 0.5)), {type: 4, ease: FlxEase.expoInOut});
		FlxTween.tween(poop.scale, {x: 1, y: 0.5 + ((FlxG.random.float(0, 20) * 0.05))}, 1
			+ ((FlxG.random.float(0, 20) * 0.5)), {type: 4, ease: FlxEase.quintInOut});
		FlxTween.tween(poop, {x: poop.x - 1600}, 20, {type: 4});
		
		bgpoop.push(poop);
		add(poop);
	}
	
	for (i in bgpoop)
	{
		i.color = FlxColor.BLACK;
	}
	
	spawnTime = 5000;
	swapColors();
	
	for (i in 0...20)
	{
		eye = new Bopper(0, 250).loadAtlas('backgrounds/roots/no-take-backs/eyes');
		eye.addAnimByPrefix('open', 'Intro', 20, false);
		eye.addAnimByPrefix('1', 'Loop1', 10 + FlxG.random.int(0, 15), true);
		eye.addAnimByPrefix('2', 'Loop2', 10 + FlxG.random.int(0, 15), true);
		eye.addAnimByPrefix('3', 'Loop4', 10 + FlxG.random.int(0, 15), true);
		eye.addAnimByPrefix('close', 'Close', 20, false);
		eye.alpha = FlxG.random.float(0.3, 1);
		eye.setGraphicSize(Std.int(((eye.width * eye.alpha) + FlxG.random.float(0.0, 0.5)) * 3));
		eye.scrollFactor.set(eye.alpha + FlxG.random.float(0.0, 0.5), 0.3);
		eye.zIndex = -1;
		eye.ID = i;
		eye.x = -180 + (FlxG.random.int(0, 40) * 50);
		eye.y = 25 + (FlxG.random.int(-10, 10) * 30);
		eye.visible = false;
		
		eyespoop.push(eye);
		add(eye);
	}
	
	staticOverlay = new Bopper(0, 0).loadAtlas('backgrounds/roots/no-take-backs/staticNTB');
	staticOverlay.addAnimByPrefix('idle', 'static', 30, true);
	staticOverlay.playAnim('idle');
	staticOverlay.zIndex = 5;
	staticOverlay.cameras = [staticCam];
	staticOverlay.blend = BlendMode.OVERLAY;
	staticOverlay.setGraphicSize(FlxG.width, FlxG.height);
	staticOverlay.updateHitbox();
	staticOverlay.screenCenter();
	staticOverlay.alpha = 0.3;
	add(staticOverlay);

	
	bgCam.addShader(eb1);
	
	if(FULLSHADERS)
	{
		heat.setFloat('force', 0.5);
		camGame.addShader(distort);
		bgCam.addShader(lcd); // THIS LINE IS DIDDY
		
		camGame.addShader(lcd);
		
		camHUD.addShader(lcd);
	}

		camHUD.addShader(screenshader);
	
	if(FULLSHADERS)
	{

		bgCam2.addShader(heat);
		bgCam2.addShader(distort);
		bgCam2.addShader(lcd);

		bgCam3.addShader(glitch);
		bgCam3.addShader(lcd);
		overlayCam.addShader(lcd);
	}		
	bgCam.addShader(bgScreenshader);
	bgCam2.addShader(bgScreenshader);
	bgCam3.addShader(bgScreenshader);
	camGame.addShader(bgScreenshader);
	

	screenshader.setFloat('dis1', 0.6);
	screenshader.setFloat('dis2', 2.0);
	screenshader.setFloat('zoom', 0.15);
		
	if(FULLSHADERS)
	{
		distort.data.hr.value = [0.5];
		distort.data.vr.value = [1];
		distort.data.hfov.value = [220];
		distort.data.vfov.value = [61.875038];
		distort.data.z.value = [1];
		distort.data.ho.value = [(0.1 - (0 + 640) / 2560) * 0.25 + 0.5];
		distort.data.vo.value = [0.5];
		distort.data.to.value = [0];
		distort.data.to2.value = [0];
	}
	bgCam2.visible = false;
}

function onSpawnNotePost(note)
{
	if (note.lane == 1)
	{
		note.camera = bgCam3;
		note.scrollFactor.set(0.2, 0.2);
		note.setCustomColor([FlxColor.fromRGB(36, 186, 255), FlxColor.WHITE, FlxColor.fromRGB(137, 0, 137)]);
		
		note.alpha = 0;
		FlxTween.tween(note, {alpha: 1}, 1, {startDelay: (note.isSustainNote ? 1 : 0.001)});
	}
}

function onSpawnSustainSplash(splash)
{
	if (splash.player == 1) splash.visible = false;
}

function onCreatePost()
{
	messages = new Bopper(0, 250).loadAtlas("backgrounds/roots/no-take-backs/messages");
	messages.addAnimByPrefix('intro', 'Intro', 24, false);
	messages.addAnimByPrefix('idle', 'Message1', 24, true);
	messages.addAnimByPrefix('delete', 'Delete', 24, false);

	messages.addAnimByPrefix('idle1', 'Message1', 24, true);
	messages.addAnimByPrefix('idle2', 'Message2', 24, true);
	messages.addAnimByPrefix('idle3', 'Message3', 24, true);
	messages.addAnimByPrefix('idle4', 'Message4', 24, true);
	messages.addAnimByPrefix('idle5', 'Message5', 24, true);
	messages.addAnimByPrefix('idle6', 'Message6', 24, true);
	//messages.playAnim('idle');
	//messages.setGraphicSize(Std.int(messages.width * 1.1));
	messages.zIndex = 5;
	messages.cameras = [camHUD];
	messages.visible = false;
	playHUD.add(messages);

	addCharacterToList('PlayerAmy2', 0);
	addCharacterToList('S0NIC2', 1);
	addCharacterToList('S0NIC3', 1);
		
	getFieldFromID(1).camera = bgCam3;
	for (i in getFieldFromID(1).members)
	{
		i.scrollFactor.set(0.2, 0.2);
	}
	modManager.setValue("reverse", (ClientPrefs.downScroll ? 0 : 1), 1);
	modManager.setValue("transformX", 280, 1);
	modManager.setValue("transformY", 120, 1);
	modManager.setValue("flip", -2.4, 1);
	modManager.setValue("mini", -1.8, 1);
	modManager.setValue("alpha", 0.1, 1);
	modManager.setValue("dark", 1, 1);
	
	modManager.setValue("localrotate0X", -60 * FlxAngle.TO_RAD, 1);
	modManager.setValue("localrotate0Y", 30 * FlxAngle.TO_RAD, 1);
	modManager.setValue("transform0X", -100, 1);
	modManager.setValue("transform0Y", -280, 1);
	
	modManager.setValue("localrotate1X", -55 * FlxAngle.TO_RAD, 1);
	modManager.setValue("localrotate1Y", 15 * FlxAngle.TO_RAD, 1);
	modManager.setValue("transform1X", -100, 1);
	
	modManager.setValue("localrotate2X", -55 * FlxAngle.TO_RAD, 1);
	modManager.setValue("localrotate2Y", -15 * FlxAngle.TO_RAD, 1);
	modManager.setValue("transform2X", 100, 1);
	
	modManager.setValue("localrotate3X", -60 * FlxAngle.TO_RAD, 1);
	modManager.setValue("localrotate3Y", -30 * FlxAngle.TO_RAD, 1);
	modManager.setValue("transform3X", 100, 1);
	modManager.setValue("transform3Y", -280, 1);
	
	dad.shader = chroma;
	
	camHUD.y -= 20;
	modManager.setValue("opponentSwap", 0.5, 0);
	camHUD.alpha = 0;
	
	cameraSpeed = 2;
	beatsPerZoom = 0;
	overlayCam.zoom = 0.8;
}

final sonicColor = [137 / 255, 0, 137 / 255];
final amyColor = [55 / 255, 89 / 255, 150 / 255];
var cols = [sonicColor, amyColor];
var counter = 1;

function swapColors()
{
	counter *= -1;
	final toColors = counter == 1 ? [sonicColor, amyColor] : [amyColor, sonicColor];
	
	for (i in 0...2)
	{
		for (j in 0...toColors[i].length)
		{
			FlxTween.num(cols[i][j], toColors[i][j], 0.9,
				{
					startDelay: 0.25 * (i + 1),
					onUpdate: (t) -> {
						cols[i][j] = t.value;
					}
				});
		}
	}
	
	FlxTimer.wait(1.41, swapColors);
}

function onEvent(eventName, value1, value2)
{
	switch (eventName)
	{
		case 'Song Events':
			switch (value1)
			{
				case 'NTB':
					switch (value2)
					{
						case "text1":
							introText.text = "ARE YOU LOST?";
							introText.screenCenter();
						case "text2":
							introText.text = "DO NOT FIGHT ME.";
							introText.screenCenter();
						case "text3":
							introText.text = "I CAN GUIDE YOU.";
							introText.screenCenter();
						case "text4":
							introText.text = "FOLLOW MY LEAD...";
							introText.screenCenter();
						case "text5":
							introText.text = "";
						case "atem":
							FlxTween.tween(atem, {alpha: 1}, 12, {ease: FlxEase.expoOut});
							FlxTween.tween(atem.scale, {x: 1, y: 1}, 24, {ease: FlxEase.expoOut});
						case "fadeout":
							FlxTween.tween(atem, {alpha: 0}, 4, {ease: FlxEase.expoIn});
						case "logo":
							logo.visible = true;
						case "logonot":
							logo.visible = false;
						case "songstart":
							for (i in [blackOverlay, atem, computer2])
								i.visible = false;
							
						case "zoomin":
							if(FULLSHADERS)
							{
								FlxTween.num(0, 5.55, 13.5, {ease: FlxEase.quadIn, onUpdate: (t)->{
									dies.setFloat('iTime', t.value);
								}, onComplete: ()->{
									dies = null;
									for(i in housepoop)
										i = FlxDestroyUtil.destroy(i);
								}});
							} else {
								for(i in housepoop)
								{
									FlxTween.tween(i, {alpha: 0, y: i.y + 125}, 13.5);
									FlxTimer.wait(14, ()->{i = FlxDestroyUtil.destroy(i);});
								}
							}

							FlxTween.tween(computer.scale, {x: 3, y: 3}, 13.5, {ease: FlxEase.expoIn});
							//FlxTween.tween(game, {defaultCamZoom: 0.56}, yeah * 32, {ease: FlxEase.cubeIn});
							FlxTween.tween(camHUD, {y: 0}, yeah * 32, {ease: FlxEase.quadIn});
							FlxTween.num(hudCameraThing, 1, yeah * 32,
								{
									ease: FlxEase.quadIn,
									onUpdate: (t) -> {
										hudCameraThing = t.value;
									}
								});
								
							tweenShaderThing('dis1', 0, yeah * 32);
							tweenShaderThing('dis2', 0, yeah * 32);
							tweenShaderThing('zoom', 0, yeah * 32);
						case "stop":
							camrotation = false;
						case "okay":
							camrotation = true;
						case "bgchange1":
							bgCam2.flash(FlxColor.WHITE, 3);
							
							bgCam.removeShader(eb1);
							eb1 = null;

							if(lcd != null)
								bgCam.removeShader(lcd);

							bgCam.addShader(eb2);
							if(lcd != null)
							{
								bgCam2.addShader(lcd);
								bgCam.addShader(lcd);
							}
							bgCam2.visible = true;
						case "bgchange2":
							camrotation = false;
							isCameraOnForcedPos = true;
							FlxTween.tween(camGame, {scrollAngle: 0}, yeah * 8, {ease: FlxEase.quartInOut});
							FlxTween.tween(camFollow, {x: dad.x + 460, y: dad.y + 150}, yeah * 8, {ease: FlxEase.cubeInOut});
							FlxTween.tween(game, {defaultCamZoom: 0.4}, yeah * 8, {ease: FlxEase.quartOut, startDelay: yeah * 2});
	
							for (i in bgpoop)
								colorTween(i, 6, i.color, FlxColor.RED, {ease: FlxEase.cubeInOut});
							
							FlxTween.tween(colorbg1, {alpha: 1}, yeah * 8, {ease: FlxEase.cubeInOut});
							FlxTween.tween(bgblack1, {alpha: 1}, yeah * 8, {ease: FlxEase.cubeOut});

							FlxTimer.wait(yeah * 10, ()->{
								eb2 = null;
							});
						case "bgvideo":
							FlxTween.tween(vid, {alpha: 1}, 4, {ease: FlxEase.quartOut});
							vid.play();

						case "bgchange3":
							FlxTween.tween(vid, {alpha: 0}, 2, {ease: FlxEase.quintOut});
							FlxTween.tween(game, {defaultCamZoom: 0.56}, 2, {ease: FlxEase.quartOut});
							isCameraOnForcedPos = false;
							
							for (i in eyespoop)
							{
								FlxTimer.wait(i.ID, () -> {
									i.visible = true;
									i.playAnim("open");
									i.animation.onFinish.add((anim) -> {
										i.playAnim(FlxG.random.int(1, 3));
									});
								});
							}
						case "fadeout1":
							//camGame.fade(FlxColor.BLACK, yeah * 4);
							FlxTween.tween(didy3, {alpha: 1}, yeah * 4, {ease: FlxEase.quartOut});
							FlxTween.tween(game, {defaultCamZoom: defaultCamZoom - 0.05}, 0.5, {ease: FlxEase.quartOut});
						case "epic1":

							changeCharacter('PlayerAmy2', 0);
							changeCharacter('S0NIC2', 1);
							boyfriendGroup.camera = camHUD;
							dadGroup.camera = camHUD;
							dad.x -= 55;
							boyfriend.x -= 70;
							dad.y = 1000;
							boyfriend.y = 1000;
							FlxTween.tween(dad, {y: -120}, yeah * 4, {ease: FlxEase.expoOut});
							FlxTween.tween(boyfriend, {y: 350}, yeah * 4, {ease: FlxEase.expoOut});

							
						case "epic2":
							colorbg2.alpha = 1;
							colorbg3.alpha = 1;
							FlxTween.tween(colorbg3, {alpha: 0}, yeah * 4, {ease: FlxEase.expoOut});
							FlxTween.tween(colorbg2, {alpha: 0}, yeah * 4, {ease: FlxEase.expoOut});
							
							FlxTween.tween(invert, {alpha: 1}, yeah * 4, {ease: FlxEase.expoOut});

							if(lcd != null)
								bgCam.removeShader(lcd);

							camGame.visible = false;
							bgCam3.crossCameraBlending = camHUD.crossCameraBlending = true;	
							// bgCam.visible = false;
							// bgCam2.visible = false;
		
							if(FULLSHADERS)
							{
								bgCam3.addShader(didy);
								bgCam3.addShader(angel);
								bgCam3.addShader(lcd);
								angel.setFloat('stronk', 0.2);
							}
							epic = true;


						case "epic3":
							colorbg2.alpha = 1;
							colorbg3.alpha = 1;
							FlxTween.tween(colorbg3, {alpha: 0}, yeah * 4, {ease: FlxEase.expoOut});
							FlxTween.tween(colorbg2, {alpha: 0}, yeah * 4, {ease: FlxEase.expoOut});
							
							if(FULLSHADERS)
								angel.setFloat('stronk', 0.2);
							heads.visible = true;

						case "bg fade ending":
							FlxTween.tween(didy2, {alpha: 1}, yeah * 16, {ease: FlxEase.cubeInOut});

						case "vid ending":
							ending.play();
							isEnding = true;

							boyfriend.visible = false;
							dadGroup.camera = camGame;

							defaultCamZoom = 0.55;
							camGame.zoom = 0.55;
							camGame.visible = true;
							camGame.color = FlxColor.WHITE;

							isCameraOnForcedPos = true;
							//camFollow.setPosition(getCharacterCameraPos(dad).x+176, getCharacterCameraPos(dad).y-2225);
							camFollow.setPosition(746, 23);
							FlxG.camera.snapToTarget();


							for (i in [bgCam,bgCam2,bgCam3,bgCam4,overlayCam2,bg,didy2,door]){
								i.visible = false;
							}

							changeCharacter('S0NIC3', 1);
							epic = false;
							//dad.screenCenter();
							// initScript("data/characters/S0NIC3");
							dad.shader = glitch;

							for(i in [dance,dance2]){
								i.visible = true;
								i.shader = glitch;
							}

						case "ending1":
							ending.visible = false;
							camZooming = false;
							//didy3.visible = false;
							FlxTween.tween(didy3, {alpha: 0}, yeah * 24, {ease: FlxEase.cubeOut});
							FlxTween.tween(game, {defaultCamZoom: defaultCamZoom - 0.75}, yeah*300, {ease: FlxEase.linear});

							introText.scale.set(0.8, 1);
						case 'popup':
							//trace(popupcounter);
							messages.visible = true;
							messages.playAnim("intro");
							messages.animation.onFinish.add((anim) ->{
								messages.playAnim("idle"+popupcounter);
								messages.visible = true;
								//messages.animation.curAnim.curFrame = popupcounter;
							});

						case 'popup end':
							popupcounter += 1;
							messages.playAnim("delete");
							messages.animation.onFinish.add((anim) ->{
								messages.visible = false;
								messages.playAnim("idle");
							});
													
						case 'scarytrue':
							scare.visible = true;
						case 'scaryfalse':
							scare.visible = false;
							
						case 'none':
							diddyPoses = "";
							camZoomingMult = 0;
						case 'alt':
							diddyPoses = "-ALT";
						case 'glitch':
							diddyPoses = "-GLITCH";
						case "fucked 1":
							diddyPoses = "-2";

							FlxTween.tween(computer.scale, {x: 1, y: 1}, yeah * 85, {ease: FlxEase.cubeInOut});
							//FlxTween.tween(game, {defaultCamZoom: 0.56}, yeah * 32, {ease: FlxEase.cubeIn});
							FlxTween.tween(camHUD, {y: -20}, yeah * 100, {ease: FlxEase.cubeInOut});
							FlxTween.num(hudCameraThing, 0.85, yeah * 100,
								{
									ease: FlxEase.cubeInOut,
									onUpdate: (t) -> {
										hudCameraThing = t.value;
									}
								});

							FlxTimer.wait(yeah * 45, ()->{
								tweenShaderThingEased('dis1', 0.6, yeah * 90);
								tweenShaderThingEased('dis2', 2.0, yeah * 90);
								tweenShaderThingEased('zoom', 0.15, yeah * 90);
							});

							glitch_ending += 0.15;

						case "fucked 2":
							diddyPoses = "-3";
							glitch_ending += 0.15;

						case "ending 2":
							FlxTween.tween(didy3, {alpha: 1}, yeah * 12, {ease: FlxEase.cubeOut});

						case "ending 3":
							FlxTween.num(0, 1, yeah * 24, {onUpdate: (t)->{modManager.setValue("alpha", t.value); }});
							FlxTween.tween(sonisending, {alpha: 1}, yeah * 24, {ease: FlxEase.cubeOut});
							introText.cameras = [camHUD];
							introText.size -=0.2;

						case "textending1":
							introText.text = "YOU KNOW...";
							introText.screenCenter();
						case "textending2":
							introText.text = "YOU WERE VERY PRIVILEDGED.";
							introText.screenCenter();
						case "textending3":
							introText.text = "TO HAVE LIVED FOR THIS LONG.";
							introText.screenCenter();
						case "textending4":
							introText.text = "YOU TOOK EVERYTHING FOR GRANTED...";
							introText.screenCenter();
						case "textending5":
							introText.text = "PATHETIC.";
							introText.screenCenter();
						case "textending6":
							introText.text = "WE WILL ALL ATONE.";
							introText.screenCenter();
						case "textending7":
							introText.text = "AND YOULL PLAY ALONG.";
							introText.screenCenter();
						case "textending8":
							introText.text = "THE WORLD WILL KEEP SPINNING.";
							introText.screenCenter();
						case "textending9":
							introText.text = "WITH OR WITHOUT YOU.";
							introText.screenCenter();
						case "textending10":
							introText.text = "PLAY YOUR PART.";
							introText.screenCenter();
						case "textending11":
							introText.text = "DO NOT TRY TO RUN.";
							introText.screenCenter();
						case "textending12":
							introText.text = "KNOW YOUR PLACE.";
							introText.screenCenter();


							FlxTween.tween(camHUD, {alpha: 0}, 2, {startDelay: 1});

					}
			}
	}
}

var e = 0;

function onUpdate(elapsed)
{
	e += elapsed;

	if(eb1 != null)
	{
		eb1.setFloat('iTime', e);
		eb1.setFloatArray('i_colour1', cols[0]);
		eb1.setFloatArray('i_colour2', cols[1]);
	}
	if(eb2 != null)
		eb2.setFloat('iTime', e);

	yeah = 60 / Conductor.bpm;
	
	//invert.angle = -camGame.scrollAngle;
	effectdidy += elapsed * 0.4;
	
	if(FULLSHADERS)
	{
		heat.setFloat('iTime', e * 2);
		glitch.setFloat('iTime', e / 2);
		didy.setFloat('iTime', FlxMath.lerp(didy.getFloat('iTime'), effectdidy, FlxMath.bound(elapsed * 6, 0, 1)));
		angel.setFloat('stronk', FlxMath.lerp(angel.getFloat('stronk'), 0, FlxMath.bound(elapsed * 6, 0, 1)));

		if(isEnding != true){
			glitch.setFloat('GlitchAmount', glitchvalue2);
		}
		else{
			glitch.setFloat('GlitchAmount', glitch_ending);
		}
		

		chroma.setFloat("distortValue", diddyPoses == "-GLITCH" ? glitchvalue : 0);
	}
	
	if (camrotation)
		camGame.scrollAngle = (dad.x + (camGame.scroll.x * 0.025)) - 160;
	bgCam3.scrollAngle = camGame.scrollAngle;
	
	
	dad.idleSuffix = dad.animSuffix = diddyPoses;
	
	defaultHudZoom = hudCameraThing;
	
	messages.screenCenter();
}

function onSongStart()
{
	FlxTween.tween(blackfade, {alpha: 0}, 24.0, {ease: FlxEase.quadOut});
}

function onBeatHit()
{
	if (epic)
	{
		for (i in [boyfriend, dad])
		{
			FlxTween.cancelTweensOf(i);
			i.y += 15;
			FlxTween.tween(i, {y: i.y - 15}, yeah, {ease: FlxEase.cubeOut});
		}
		effectdidy += 0.7;
	}
	
	if (game.curBeat > 56 && game.curBeat < 100 && game.curBeat % 1 == 0)
	{
		camHUD.alpha += 0.05;
		// trace("ahh");
	}
	
	glitchvalue2 = FlxG.random.float(0.2, 0.625);
}

function onStepHit()
{
	glitchvalue = FlxG.random.int(-1, 1) * 10;
}

function tweenShaderThing(variable, value, time)
{
	for (i in [bgScreenshader, screenshader])
	{
		if(i != null)
		{
			FlxTween.num(i.getFloat(variable), value, time,
				{
					onUpdate: (t) -> {
						i.setFloat(variable, t.value);
					}
				});
		}
	}
}


// IM SO FUCKIN FAT ADN LAZY BRAH
function tweenShaderThingEased(variable, value, time)
{
	for (i in [bgScreenshader, screenshader])
	{
		if(i != null)
		{
			FlxTween.num(i.getFloat(variable), value, time,
				{
					ease: FlxEase.cubeInOut,
					onUpdate: (t) -> {
						i.setFloat(variable, t.value);
					}
				});
		}
	}
}


function colorTween(spr, time, c1, c2, opts)
{
	var r1 = (c1 >> 16) & 0xFF;
	var g1 = (c1 >> 8) & 0xFF;
	var b1 = c1 & 0xFF;
	var r2 = (c2 >> 16) & 0xFF;
	var g2 = (c2 >> 8) & 0xFF;
	var b2 = c2 & 0xFF;
	
	return FlxTween.num(0, 1, time,
		{
			ease: opts.ease,
			onUpdate: (t) -> {
				var v = t.value;
				spr.color = FlxColor.fromRGB(Std.int(r1 + (r2 - r1) * v), Std.int(g1 + (g2 - g1) * v), Std.int(b1 + (b2 - b1) * v), spr.alpha);
			}
		});
}

//i want you all to know the cutscenes were finished a week before release and the song was coded in like 10 hours before release
//genuenly fuck thanksgiving bro most useless fucking holiday ever i am never grinding for anything like this ever
//hi im cam :  )