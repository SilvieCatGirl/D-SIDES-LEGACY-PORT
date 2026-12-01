import openfl.filters.ShaderFilter;
import funkin.game.shaders.ColorSwap;
import openfl.filters.ShaderFilter;
import funkin.game.shaders.DropShadowShader;
import flixel.math.FlxAngle;

function onLoad()
{
	holdSubdivisions = ClientPrefs.lowQuality ? 1 : 2;
}

function onSongStart() {

    playHUD.healthBar.bg.visible = false;
	playHUD.timeBar.bg.visible = false;
		playHUD.scoreTxt.setFormat(Paths.font('mag.ttf'), 30, 0xffFFE44F, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		playHUD.timeTxt.setFormat(Paths.font('mag.ttf'), 30, 0xffFFE44F, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
    	playHUD.scoreTxt.borderSize = 4;
    	playHUD.timeTxt.borderSize = 4;
		//m.y -= 10;

		playHUD.iconP1.zIndex = playHUD.iconP2.zIndex = playHUD.scoreTxt.zIndex = playHUD.timeTxt.zIndex = 3;

		refreshZ(playHUD);
}

function onCreatePost(){
	underlay = new FlxSprite().makeGraphic(1280,720,0xff000014);
	underlay.scrollFactor.set();
	underlay.screenCenter();
	underlay.camera = camHUD;
	underlay.alpha = 0;
	//underlay.blend = BlendMode.MULTIPLY;
	insert(members.indexOf(playFields), underlay);

	didy = new FlxSprite().makeGraphic(FlxG.width,FlxG.height,FlxColor.BLACK);
	didy.scrollFactor.set();
	didy.screenCenter();
	didy.cameras = [camHUD];
	didy.alpha = 0;
	//didy.zIndex = -999;
	add(didy);

	healthbarNTB = new FlxSprite(0, 0);
	healthbarNTB.loadGraphic(Paths.image("backgrounds/roots/rootsui/health"));
	healthbarNTB.scrollFactor.set(1, 1);
	healthbarNTB.cameras = [camHUD];
	healthbarNTB.zIndex = 1;
	healthbarNTB.origin.set(380, 115);
	playHUD.add(healthbarNTB);

	timebarNTB = new FlxSprite(0, 0);
	timebarNTB.loadGraphic(Paths.image("backgrounds/roots/rootsui/time"));
	timebarNTB.scrollFactor.set(1, 1);
	timebarNTB.cameras = [camHUD];
	timebarNTB.zIndex = 1;
	timebarNTB.scale.set(1, 0.8);
	playHUD.add(timebarNTB);

	pingas2 = new FlxSprite(0, 0).makeGraphic(FlxG.width * 0.01, FlxG.width * 0.01, FlxColor.RED);
	pingas2.visible = false;
    playHUD.add(pingas2);

	if(ClientPrefs.modcharts)
		loadModchart();	
}

function loadModchart()
{
	modManager.setValue("spiralZPeriod", 1);
	modManager.setValue("spiralXPeriod", 1);
	for(i in 0...2)
		modManager.queueEase(1970, 1978, 'transform${i}X', -45, 'circOut');
	for(i in 2...4)
		modManager.queueEase(1970, 1978, 'transform${i}X', 45, 'circOut');
	modManager.queueEase(1970, 1978, 'split', 1, 'circOut');
	modManager.queueEase(1970, 1978, 'alpha', 1, 'circOut', 1);
	
	var fuck = 1;
	numericForInterval(1984, 2240, 4, (step)->{
		fuck *= -1;
		modManager.queueSet(step, 'xmod', 0.6);
		modManager.queueEase(step, step + 3, 'xmod', 1, 'quadOut');

		final degs = 17;
		for(i in 0...4)
		{
			final mult = i >= 2 ? 1 : -1;
			modManager.queueSet(step, 'localrotate${i}X', mult * degs * fuck * FlxAngle.TO_RAD);
			modManager.queueSet(step, 'mini', 0.3 * mult);

			modManager.queueEase(step, step + 4, 'localrotate${i}X', 0, 'quadOut');
			modManager.queueEase(step, step + 4, 'mini', 0, 'quadOut');
		}
	});

	modManager.queueFuncOnce(2240, ()->{
		FlxTween.tween(underlay, {alpha: 0.5}, 1);
	});

	modManager.queueEase(2240, 2245, "split", 0, 'quadOut');
	for(i in 0...4)
		modManager.queueEase(2240, 2245, 'transform${i}X', 0, 'quadOut');
	modManager.queueEase(2240, 2245, "tipsy", 0.4);
	modManager.queueEase(2240, 2245, "beat", 0.6);

	var whatever = 0;
	numericForInterval(2290, 2304, 1, (step)->{
		whatever += (360 / 28);
		modManager.queueSet(step, "confusion", whatever);
	});
	modManager.queueEase(2305, 2308, "confusion", 0, 'circOut');

	modManager.queueEase(2290, 2300, "beat", 0.2, 'quadOut');
	modManager.queueEase(2290, 2304, "localrotateX", FlxAngle.TO_RAD * 250, 'quadIn');
	modManager.queueEase(2304, 2308, "localrotateX", FlxAngle.TO_RAD * 115, 'bounceOut');


	numericForInterval(2304, 2351, 16, (step)->{
		modManager.queueEase(step, step + 1, "localrotateZ", 22.5 * FlxAngle.TO_RAD, 'bounceOut');
		modManager.queueEase(step + 4, step + 7, "localrotateZ", 0, 'quintOut');
		modManager.queueEase(step + 8, step + 9, "localrotateZ", -22.5 * FlxAngle.TO_RAD, 'bounceOut');
		modManager.queueEase(step + 12, step + 15, "localrotateZ", 0, 'quintOut');
	});

	modManager.queueSet(2352, "localrotateX", FlxAngle.TO_RAD * ((360 * 6) + 115));
	modManager.queueEase(2352, 2368, "localrotateX", 0, 'quadIn');
	modManager.queueEase(2352, 2368, "tipsy", 0, 'quadIn');

	modManager.queueFuncOnce(2368, ()->{
		FlxTween.tween(underlay, {alpha: 0.0}, 0.5);
	});

	var whatever = 1;
	numericForInterval(2372, 2616, 4, (step)->{
		whatever *= -1;
		modManager.queueEase(step, step + 2, "transformX", 45 * whatever, 'elasticOut');
		modManager.queueEase(step, step + 2, 'localrotateZ', 10 * whatever * FlxAngle.TO_RAD, 'quintOut');
		for(i in 0...4)
		{
			final mult = i >= 2 ? 1 : -1;
			modManager.queueEase(step, step + 2, 'transform${i}Y', 22.5 * whatever * mult, 'elasticOut');
		}

		modManager.queueSet(step, "drunk", 2);
		modManager.queueEase(step, step + 4, "drunk", 0, 'quadOut');
		modManager.queueSet(step, "mini", -1);
		modManager.queueEase(step, step + 4, "mini", 0, 'quadOut');
	});

	for(i in ['transformX', 'localrotateZ', 'transform0Y', 'transform1Y', 'transform2Y', 'transform3Y'])
		modManager.queueEase(2616, 2620, i, 0, 'quadOut');
	
	modManager.queueFuncOnce(2624, ()->{
		camHUD.flash();
	});
	modManager.queueSet(2624, "beat", 0.0);
	modManager.queueSet(2624, "flip", -0.3);
	modManager.queueSet(2624, "transformY", ClientPrefs.downScroll ? 100 : -100);
	modManager.queueSet(2624, "transformZ", -0.3);
	modManager.queueSet(2624, "tornado", 0.4);
	modManager.queueSet(2624, "tipsy", 0.4);
	modManager.queueSet(2624, "drunk", 0.4);
	modManager.queueSet(2624, "spiralZ", 0.3);
	modManager.queueSet(2624, "boost", 0.7);

	for(i in ['flip', 'transformY', 'transformZ', 'tornado', 'tipsy', 'drunk', 'spiralZ', 'boost'])
		modManager.queueSet(2880, i, 0);

}

function numericForInterval(start, end, interval, func) {
	var index = start;
	while (index < end) {
		func(index);
		index += interval;
	}
}

var bgOffset = [0,0];
function onUpdate(){

	healthbarNTB.x = playHUD.healthBar.x-84;
	healthbarNTB.y = playHUD.healthBar.y-108;

	timebarNTB.x = playHUD.timeBar.x-80;
	timebarNTB.y = playHUD.timeBar.y-24;

	healthbarNTB.alpha = playHUD.healthBar.alpha;
	timebarNTB.alpha = playHUD.timeBar.alpha;

	healthbarNTB.angle = playHUD.healthBar.angle;

	pingas2.x = healthbarNTB.x + healthbarNTB.origin.x;
	pingas2.y = healthbarNTB.y + healthbarNTB.origin.y;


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
					case "epic2":

					case "hud1":
						yeah = 60 / Conductor.bpm;

						playHUD.updateIconPos = false;

						FlxTween.tween(playHUD.scoreTxt, {y: 1000}, yeah*3, {ease: FlxEase.cubeIn});

						FlxTween.tween(game, {health: 1}, 1.5, {ease: FlxEase.expoOut});

						FlxTween.tween(playHUD.iconP1, {x: 200}, yeah*4, {ease: FlxEase.quadOut});
						FlxTween.tween(playHUD.iconP2, {x: 1000}, yeah*4, {ease: FlxEase.quadOut});

						FlxTween.tween(playHUD.healthBar, {angle: 360}, yeah*3, {ease: FlxEase.quadOut});
						FlxTween.tween(playHUD.healthBar, {y: ClientPrefs.downScroll ? 700 : 200}, yeah*3, {ease: FlxEase.cubeOut});

						FlxTimer.wait(yeah*3, () -> {
							FlxTween.cancelTweensOf(playHUD.healthBar);

							playHUD.healthBar.angle = 0;

							FlxTween.tween(playHUD.healthBar, {y: (FlxG.height - playHUD.healthBar.height) / 2}, yeah, {ease: FlxEase.cubeIn});
							FlxTween.tween(playHUD.healthBar, {angle: -45}, yeah, {ease: FlxEase.quadIn, onComplete: function(twn:FlxTween){

								FlxTween.cancelTweensOf(playHUD.iconP1);
								FlxTween.cancelTweensOf(playHUD.iconP2);

								playHUD.iconP1.x = 833;
								playHUD.iconP1.y = 20;
								playHUD.iconP2.x = 304;
								playHUD.iconP2.y = 529;

							}});
						});

						case "hud2":
						FlxTween.tween(playHUD.healthBar, {angle: 0}, yeah*4, {ease: FlxEase.quadIn});
						FlxTween.tween(playHUD.healthBar, {y: 900}, yeah*4, {ease: FlxEase.cubeIn});
						FlxTween.tween(playHUD.iconP1, {y: 1000}, yeah*4, {ease: FlxEase.quadIn});
						FlxTween.tween(playHUD.iconP2, {y: 1000}, yeah*4, {ease: FlxEase.quadIn});

						case "fadeblack1":
						FlxTween.tween(didy, {alpha: 1}, yeah*16, {ease: FlxEase.quadInOut});

						case "vid ending":
							FlxTween.cancelTweensOf(didy);
							FlxTween.tween(didy, {alpha: 0}, yeah*4, {ease: FlxEase.quadOut});
					}
			}

	}
}