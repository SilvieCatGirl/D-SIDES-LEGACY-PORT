using StringTools;

final intro = true;

function onLoad()
{
	var sky = new FlxSprite().loadGraphic(Paths.image('backgrounds/lock/sky'));
	sky.scrollFactor.set(0.3,0.3);
	sky.setScale(1.5, 1.5);
	sky.screenCenter();
	add(sky);

	var city3 = new FlxSprite().loadGraphic(Paths.image('backgrounds/lock/city3'));
	city3.scrollFactor.set(0.4, 0.4);
	city3.setScale(1.5, 1.5);
	city3.screenCenter();
	city3.y-=100;
	add(city3);

	var city2 = new FlxSprite().loadGraphic(Paths.image('backgrounds/lock/city2'));
	city2.scrollFactor.set(0.5, 0.5);
	city2.setScale(1.5, 1.5);
	city2.screenCenter();
	add(city2);

	var city = new FlxSprite().loadGraphic(Paths.image('backgrounds/lock/city'));
	city.scrollFactor.set(0.55, 0.55);
	city.setScale(1.5, 1.5);
	city.screenCenter();
	add(city);

	var build = new FlxSprite(-700,-300).loadGraphic(Paths.image('backgrounds/lock/build'));
	build.scrollFactor.set(0.6, 0.6);
	build.setScale(1.5, 1.5);
	add(build);

	var smoke1 = new FlxSprite(420,-660);
	smoke1.frames = Paths.getSparrowAtlas("backgrounds/lock/LockjawSmoke");
	smoke1.animation.addByPrefix("idle", "smoke1", 24, true);
	smoke1.animation.play("idle");
	add(smoke1);

	var smoke2 = new FlxSprite(-1100,-750);
	smoke2.frames = Paths.getSparrowAtlas("backgrounds/lock/LockjawSmoke");
	smoke2.animation.addByPrefix("idle", "smoke2", 24, true);
	smoke2.animation.play("idle");
	add(smoke2);

	var floor = new FlxSprite().loadGraphic(Paths.image('backgrounds/lock/floor'));
	floor.setScale(1.5,1.5);
	floor.screenCenter();
	floor.x -= 75;
	floor.y += 150;
	add(floor);

	var grunt1 = new FlxSprite(0,330);
	grunt1.frames = Paths.getSparrowAtlas("backgrounds/lock/LockjawGrunts");
	grunt1.animation.addByPrefix("idle", "bgGrunt", 24, true);
	grunt1.animation.play("idle");
	grunt1.setScale(1.5,1.5);
	add(grunt1);
	
	var grunt2 = new FlxSprite(1400,280);
	grunt2.frames = Paths.getSparrowAtlas("backgrounds/lock/LockjawGrunts");
	grunt2.animation.addByPrefix("idle", "corndog", 24, true);
	grunt2.animation.play("idle");
	grunt2.setScale(1.5,1.5);
	add(grunt2);

	var grunt3 = new FlxSprite(750,1200);
	grunt3.frames = Paths.getSparrowAtlas("backgrounds/lock/LockjawGrunts");
	grunt3.animation.addByPrefix("idle", "fgGrunt", 24, true);
	grunt3.animation.play("idle");
	grunt3.setScale(1.5,1.5);
	grunt3.zIndex = 99;
	add(grunt3);

	red = new FlxSprite(-900).makeGraphic(3000, 600, FlxColor.RED);
	red.blend = BlendMode.OVERLAY;
	red.scrollFactor.set();
	red.alpha = 0;
	add(red);

	overlay = new FlxSprite().makeGraphic(1280/defaultCamZoom,720/defaultCamZoom,FlxColor.RED);
	overlay.screenCenter();
	overlay.scrollFactor.set();
	overlay.blend = BlendMode.HUE;
	overlay.zIndex = 999;
	overlay.alpha = 0.6;
	add(overlay);
}

function onEvent(name, v1, v2)
{
	switch(name)
	{
		case "Song Events":
			switch(v1.toLowerCase().trim())
			{
				case "swap":
					final field = getFieldFromID(0);
					switch(v2.toLowerCase().trim())
					{
						case 'gf':
							field.owner = gf;
							field.singers = [gf];

							playHUD.iconP1.changeIcon(gf.healthIcon);
							playHUD.healthBar.setColors(dad.healthColour, gf.healthColour);

						case 'duet':
							field.owner = boyfriend;
							field.singers = [boyfriend, gf];
						default:
							field.owner = boyfriend;
							field.singers = [boyfriend];

							playHUD.iconP1.changeIcon(boyfriend.healthIcon);
							playHUD.healthBar.setColors(dad.healthColour, boyfriend.healthColour);
					}
			}
	}
}

function onCreatePost()
{
	gf.isPlayer = true;
	gf.flipX = !gf.flipX;
	initScript("data/scripts/NoteWarning");

	if(intro)
	{
		camGame.visible = false;
		camHUD.visible = false;

		modManager.queueFuncOnce(140, ()->{
			for(i in stage.members)
				i.visible = false;

			dadGroup.visible = true;
			dad.playAnim("intro-flash", true);

			FlxTween.cancelTweensOf(camGame);
			FlxTween.tween(camGame, {zoom: 0.79}, 0.1, {ease: FlxEase.circOut});
			FlxTween.tween(dad, {alpha: 0}, 0.175, {startDelay: 0.1});
			// FlxTimer.wait(0.4, ()->{dad.visible = false;});
		});

		modManager.queueFuncOnce(144, ()->{
			for(i in stage.members)
				i.visible = true;


			FlxTween.cancelTweensOf(dad);
			dad.alpha = 1;
			dad.canDance = true;
			gf.canDance = true;
			gf.idleSuffix = '';
			gf.recalculateDanceIdle();
			gf.dance();

			isCameraOnForcedPos = false;
			camHUD.visible = true;
			camOther.flash(FlxColor.RED, 1);
		});
	}

	boyfriend.onAnimationFrameChange.add((anim, frame)->{
		switch(anim)
		{
			case 'intro':
				switch(frame)
				{
					case 204:
						gf.playAnim('intro-thumb', true);
						gf.specialAnim = true;
						gf.canDance = false;
				}
		}
	});

	dad.onAnimationFinish.add((anim)->{
		switch(anim)
		{
			case 'intro-flash':
				dad.visible = false;
			case 'trans':
				dad.canPlayAnimations = true;
				dad.idleSuffix = '-alt';
				dad.animSuffix = '-alt';
				dad.recalculateDanceIdle();
			case 'end':
				dad.playAnim("end-loop", true);
				dad.specialAnim = true;
		}
	});

	modManager.queueFuncOnce(464, ()->{
		dad.canPlayAnimations = true;
		dad.playAnim('trans', true);
		dad.specialAnim = true;
		dad.canPlayAnimations = false;
	});

	modManager.queueFuncOnce(2032, ()->{
		FlxTween.tween(scoreTxt, {alpha: 0}, 3);
	});

	modManager.queueFuncOnce(2096, ()->{
		for(item in healthBar){
			FlxTween.tween(item, {alpha: 0}, 3);
		}
		for(item in [iconP1, iconP2]){
			FlxTween.tween(item, {alpha: 0},3);
		}
	});

	modManager.queueFuncOnce(2160, ()->{
		FlxTween.tween(camHUD, {alpha: 0}, 2);
	});

	modManager.queueFuncOnce(2128, ()->{
		for(i in [dad, gf, boyfriend])
		{
			i.playAnim('end', true);
			i.specialAnim = true;
			i.canDance = false;
		}
	});

	modManager.queueFuncOnce(2216, ()->{
		camGame.visible = camHUD.visible = false;
		camOther.flash(FlxColor.WHITE, 1);
	});
}

function onSongStart()
{
	if (intro)
	{
		boyfriend.playAnim('intro', true);
		boyfriend.specialAnim = true;

		gf.idleSuffix = '-intro';
		gf.recalculateDanceIdle();

		dad.playAnim("intro-loop", true);
		dad.specialAnim = true;
		dad.canDance = false;

		snapCamToPos(getCharacterCameraPos(boyfriend).x + 240, getCharacterCameraPos(boyfriend).y + 80, true);
		camGame.zoom = 1.3;

		final TIME = 15;
		FlxTimer.wait(2, ()->{
			camGame.visible = true;
			camGame.flash(FlxColor.BLACK, TIME);

			FlxTween.tween(camFollow, {x: getCharacterCameraPos(boyfriend).x + 120, y: getCharacterCameraPos(boyfriend).y}, TIME, {ease: FlxEase.quintOut});
			FlxTween.tween(camGame, {zoom: 0.975}, TIME, {ease: FlxEase.quadOut});
		});

		FlxTimer.wait(12, ()->{
			FlxTween.cancelTweensOf(camFollow);
			FlxTween.cancelTweensOf(camGame);
			FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x - 260, y: getCharacterCameraPos(dad).y}, 7, {ease: FlxEase.quadInOut});
			FlxTween.tween(camGame, {zoom: 0.775}, 8, {ease: FlxEase.quadOut});
		});

	}
}

var what = 1;
function flash()
{
	what *= -1;
	FlxTween.cancelTweensOf(red);
	FlxTween.cancelTweensOf(red.scale);

	red.alpha = 1;
	red.angle = 5 * what;
	red.scale.y = 1;

	FlxTween.tween(red, {alpha: 0, angle: 0}, 0.6, {ease: FlxEase.circOut});
	FlxTween.tween(red.scale, {y: 0.001}, 0.7, {ease: FlxEase.circOut});
}

function goodNoteHit(note)
{
	if(note.noteType == "AxeNote")
	{
		if(dad.getAnimName() != 'trans')
			dad.playAnimForDuration((dad.animSuffix == '-alt' ? 'swing2' : 'swing'), 0.15, true);

		if(ClientPrefs.flashing)
			flash();

		for(i in getFieldFromID(0).singers)
			i.playAnimForDuration('block', 0.2, true);
	}
}


function noteMiss(note)
{
	if(note.noteType == "AxeNote")
	{
		if(dad.getAnimName() != 'trans')
			dad.playAnimForDuration((dad.animSuffix == '-alt' ? 'swing2' : 'swing'), 0.15, true);

			for(i in getFieldFromID(0).singers)
				i.playAnimForDuration('hit', 0.3, true);

			health -= 0.3;
	}
}