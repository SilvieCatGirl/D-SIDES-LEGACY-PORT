import funkin.objects.Bopper;

using StringTools;

final doIntro = true;
var matt:Character;
var tom:Character;
var santa:Character;
var boppers = [];
var suffixes = new StringMap();
suffixes.set('tom', '-eyes');
suffixes.set('matt', '');
suffixes.set('edd', '');
var intro:Bopper;
var cage:Bopper;

var screens = [];
function makeScreen(anim:String)
{
	var screen = new Bopper();
	screen.loadAtlas('backgrounds/zanta/screens');
	screen.addAnimByPrefix('idle', anim, 30, true);
	screen.playAnim('idle', true);
	screen.scale.set(1.125,1.125);
	screens.push(screen);

	return screen;
}

function onLoad() {
	var bg = new Bopper(-620, 60);
	bg.loadAtlas('backgrounds/zanta/bg');
	bg.addAnimByPrefix('idle', 'zantabg', 30, true);
	bg.playAnim('idle');
	add(bg);

	if(!ClientPrefs.lowQuality)
	{
		var whatever = ['arcade', 'baconCola', 'neighbors-loop', 'asdfland', 'cinema-event', 'eddHouse', 'diner', 'eddDance', 'airport'];
		var row = 0;
		for(i in 0...9)
		{
			row++;
			if(row > 2)
				row = 0;

			var screen = makeScreen(whatever[i]);
			screen.setPosition(-265 + (120 * row), 110 + (Math.floor(i / 3) * 82.5));
			add(screen);
		}

		final cinema = screens[4];
		cinema.addAnimByPrefix("idle", "cinema-loop", 30, true);
		cinema.addAnimByPrefix('event', 'cinema-event', 30, true);
		cinema.playAnim('idle');

	}

	santa = new Character(640, 270, 'santa');
	add(santa);

	cage = new Bopper(690, 170);
	cage.loadAtlas('backgrounds/zanta/cageFront');
	cage.addAnimByPrefix('idle', 'cageFront-Static', 30, true);
	cage.addAnimByPrefix('fall', 'cageFront-Fall', 30, false);
	cage.playAnim('idle');
	add(cage);

	tom = new Character(-40, 310, "tom", true);
	tom.zIndex = 998;
	add(tom);

	matt = new Character(-180, 270, "matt", true);
	matt.zIndex = 999;
	add(matt);

	gunshot = new FlxSprite().loadGraphic(Paths.image('backgrounds/zanta/laser'));
	gunshot.zIndex = 1000;
	gunshot.visible = false;
	add(gunshot);

	rocks = new FlxSprite(-650).loadGraphic(Paths.image('backgrounds/zanta/rocks'));
	rocks.zIndex = 9999;
	rocks.scrollFactor.set(1.3, 1);
	add(rocks);

	black = new FlxSprite().makeGraphic(1280, 720, FlxColor.BLACK);
	black.screenCenter();
	black.alpha = 0;
	black.camera = camOther;
	add(black);

	intro = new Bopper();
	intro.loadAtlas('backgrounds/zanta/intro_holdIt');
	intro.addAnimByPrefix('anim', 'anim', 30, false);
	intro.playAnim('anim', true);
	intro.camera = camOther;
	intro.scale.set(1.5, 1.5);
	intro.screenCenter();
	intro.visible = false;
	add(intro);
}

function onCreatePost() {
	modManager.setValue("opponentSwap", 1, 1);
	modManager.setValue("opponentSwap", 1, 0);

	if (doIntro) {
		camGame.visible = false;
		camHUD.alpha = 0;

		dad.onAnimationFrameChange.add((anim, frame) -> {
			switch (anim) {
				case 'intro-glance':
					switch (frame) {
						case 1:
							santa.playAnim('intro', true);
							setIS(santa, '-intro', true);

						case 15:
							intro.playAnim('anim', true);
						case 21:
							intro.visible = true;
							black.alpha = 1;
					}
				case 'intro-hearts':
					switch (frame) {
						case 0:
							snapCamToPos(getCharacterCameraPos(dad).x + 220, getCharacterCameraPos(dad).y + 60, true);

							intro.visible = false;
							black.visible = false;
						case 50:
							FlxTween.tween(camGame, {zoom: 1.4}, 2, {ease: FlxEase.quadInOut});
							FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x - 100, y: getCharacterCameraPos(dad).y}, 2, {
								ease: FlxEase.quadInOut,
								onComplete: () -> {
									isCameraOnForcedPos = false;
								}
							});
						case 85:
							FlxTween.tween(camHUD, {alpha: 1}, 1);
						case 131:
							setIS(santa, '', true);
							setIS(dad, '', false);
					}
				case 'swaphats':
					switch (frame) {
						case 89:
							//FlxTween.tween(cage, {y: cage.y - 150}, 0.2);
							cage.playAnim('fall');
							FlxG.camera.shake(0.0075, 0.05);
							FlxG.sound.play(Paths.sound("metalhit"), 0.6);
							// case 123:
							// 	cage.visible = false;
							// 	FlxG.camera.shake(0.0075, 0.05);
							// 	FlxG.sound.play(Paths.sound("metalhit"));
					}
			}
		});
	} 

	addCharacterToList('zanta-hat', 1);
	dad.onAnimationFinish.add((anim) -> {
		switch(anim)
		{
			case 'intro-hearts':
				setIS(dad, '', true);
			case 'swaphats':
				isCameraOnForcedPos = false;
				changeCharacter('zanta-hat', 1);
				dad.camDisplacement = 5;
				tom.x -= 400;
				tom.cameraPosition[0] -= 100;

		}
	});

	boyfriend.onAnimationFinish.add((anim) -> {
		switch (anim) {
			case 'dunno':
				if(!ClientPrefs.lowQuality)
				{
					final cinema = screens[4];
					cinema.playAnim('event', true);
					FlxTimer.wait(1, ()->{
						cinema.playAnim('idle');
					});
				}

				matt.playAnim('gun-to-tom', true);
				setIS(matt, '-tom', false);

				boyfriend.playAnim('dunno-to-look', true);
				boyfriend.specialAnim = true;
			case 'turn':
				suffixes.set('edd', '-gun');
				setIS(boyfriend, '-gun', true);
			case 'wince':
				suffixes.set('edd', '');
				setIS(boyfriend, '', false);

				boyfriend.playAnim('wince-to-idiot', true);
				boyfriend.specialAnim = true;
			case 'wince-to-idiot':
				boyfriend.playAnim('idiot', true);
				boyfriend.specialAnim = true;

				matt.playAnim('react3', true);
				matt.specialAnim = true;
			case 'idiot':
				boyfriend.playAnim('idiot-loop', true);
				boyfriend.specialAnim = true;
		}
	});

	tom.idleSuffix = '-eyes';
	tom.recalculateDanceIdle();
	tom.dance();

	tom.onAnimationFinish.add((anim) -> {
		switch (anim) {
			case 'which':
				setIS(tom, '', true);
			case 'shoot1':
				tom.playAnim('shoot2', true);
				tom.specialAnim = true;
		}
	});

	tom.onAnimationFrameChange.add((anim, frame) -> {
		switch (anim) {
			case 'getShot':
				switch (frame) {
					case 6:
						tom.stunned = true;
						onEvent("Song Events", "switch", "");

						isCameraOnForcedPos = true;
						camFollow.setPosition(getCharacterCameraPos(boyfriend).x - 300, getCharacterCameraPos(boyfriend).y);

						tom.healthIcon = 'tomeyeless';
						FlxTween.tween(tom, {x: tom.x - 120, y: tom.y + 400, angle: -16}, 0.8, {ease: FlxEase.sineOut});
				}
		}
	});

	matt.onAnimationFinish.add((anim) -> {
		switch (anim) {
			case 'gun':
				matt.playAnim('gun-loop', true);
			case 'react1':
				FlxTimer.wait(0.2, () -> {
					matt.playAnim('react2', true);
				});
			case 'react2':
				matt.playAnim('react2-loop', true);
				matt.specialAnim = true;
			case 'react3':
				matt.playAnim('react3-loop', true);
				matt.specialAnim = true;
			case 'react4':
				matt.playAnim('react4-loop', true);
				matt.specialAnim = true;

				FlxTimer.wait(1, () -> {
					matt.playAnim('react5', true);
					matt.specialAnim = true;

					setIS(matt, '', false);
				});
		}
	});

	modManager.queueFuncOnce(2784, ()->{
		camGame.visible = false;
		FlxTween.tween(camHUD, {alpha: 0}, 1, {startDelay: 0.25});
	});

	dad.camDisplacement = boyfriend.camDisplacement = matt.camDisplacement = tom.camDisplacement = 5;

	for (char in [boyfriend, matt]) {
		char.onAnimationFinish.add((anim) -> {
			if (anim == 'idle' && curBeat > 32)
				setIS(char, '-alt', true);
		});
	}

	boppers.push([dad, dad.y]);
	boppers.push([boyfriend, boyfriend.y]);
	boppers.push([tom, tom.y]);
	boppers.push([matt, matt.y]);

	playHUD.flipBar();
	playHUD.reloadHealthBarColors();
}

function bopChar(data, amnt) {
	final char = data[0];
	final y = data[1];

	if (!char.stunned)
		char.y = y + amnt;
}

function onBeatHit() {
	if (curBeat > 32) {
		for (data in boppers) {
			if (data[0].getAnimName().contains('idle'))
				if (!data[1].stunned)
					bopChar(data, 7.5);
		}
	}
}

function goodNoteHit(note) {
	for (data in boppers) {
		final char = data[0];
		final y = data[1];

		for (i in 0...getFieldFromID(0).singers.length) {
			final singer = getFieldFromID(0).singers[i];

			if (singer.curCharacter == char.curCharacter) {
				bopChar(data, 20);
				// camFollow.y -= 30;
				setIS(singer, suffixes.get(singer.curCharacter), false);
			}
		}
	}
}

function opponentNoteHit(note) {
	for (data in boppers) {
		final char = data[0];
		final y = data[1];

		if (getFieldFromID(1).owner == char) {
			bopChar(data, 20);
			//camFollow.y -= 30;
		}
	}
}

function onUpdate(e) {
	for (data in boppers) {
		final char = data[0];
		final y = data[1];

		if (!char.stunned)
			char.y = FlxMath.lerp(char.y, y, e * 5);
	}
}

function setIS(char, suffix, forceDance) {
	char.idleSuffix = suffix;
	char.recalculateDanceIdle();
	if (forceDance)
		char.dance();
}

function onSongStart() {
	if (doIntro) {
		camGame.flash(FlxColor.BLACK, 3);
		camGame.zoom = 3;
		camGame.visible = true;

		setIS(dad, '-intro', true);
		snapCamToPos(getCharacterCameraPos(dad).x + 220, getCharacterCameraPos(dad).y - 150, true);

		FlxTween.tween(camGame, {zoom: 1.75}, 3, {ease: FlxEase.circOut});
		FlxTween.tween(camFollow, {y: camFollow.y + 190}, 3, {ease: FlxEase.quadOut});
	}
}

function onEvent(name, v1, v2) {
	switch (name) {
		case 'Play Animation':
			switch (v1) {
				case 'swaphats':
					isCameraOnForcedPos = true;

					camFollow.y = getCharacterCameraPos(dad).y;
					FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x + 125}, 2.6, {ease: FlxEase.linear});

					santa.playAnim('HatSwap', true);
					setIS(santa, '-swap', false);
			}
		case "Song Events":
			switch (v1) {
				case 'santa cam':
					isCameraOnForcedPos = true;
					camFollow.setPosition(getCharacterCameraPos(dad).x, getCharacterCameraPos(dad).y);
				case 'tom cam':
					isCameraOnForcedPos = false;

					FlxTimer.wait(0.5, () -> {
						if (dad.curCharacter != 'zanta')
							changeCharacter('zanta', 1);
					});
				case 'reset':
					suffixes.set('tom', '-lol');
					setIS(tom, '-lol', true);

					tom.animSuffix = '-lol';
					tom.x += 520;
					tom.angle = 0;
					tom.cameraPosition[0] += 100;

					FlxTween.tween(tom, {y: tom.y - 400}, 0.9, {
						onComplete: () -> {
							tom.stunned = false;
						},
						ease: FlxEase.sineOut
					});
				case 'which':
					tom.playAnim('which', true);
					tom.specialAnim = true;

					boyfriend.playAnim('turn', true);
					boyfriend.specialAnim = true;

					matt.playAnim('turn-tom', true);
					matt.specialAnim = true;
					setIS(matt, '-tom', false);
				case 'where':
					matt.playAnim('gun', true);
					matt.specialAnim = true;
				case 'dunno':
					boyfriend.playAnim('dunno', true);
					boyfriend.specialAnim = true;

				case 'shoot':
					boyfriend.playAnim('wince', true);
					boyfriend.specialAnim = true;

					tom.playAnim('shoot1', true);
					tom.specialAnim = true;
					tom.canDance = false;

					gunshot.visible = true;
					gunshot.centerOnObject(tom);
					gunshot.x += 25;
					gunshot.y -= 85;
					FlxTween.tween(gunshot, {x: gunshot.x + 890}, 0.15, {onComplete: ()->{gunshot.visible = false;}});

					matt.playAnim('react1', true);
					matt.specialAnim = true;

					santa.playAnim('shot', true);
					santa.specialAnim = true;
					setIS(santa, '-shot', false);
				case 'gun':
					gunshot.visible = true;
					gunshot.flipX = true;
					FlxTween.tween(gunshot, {x: gunshot.x - 890}, 0.15, {onComplete: ()->{gunshot.visible = false;}});

				case 'shot':
					tom.playAnim('getShot', true);
					tom.specialAnim = true;
					tom.canDance = true;

					FlxTimer.wait(1, () -> {
						matt.playAnim('react4', true);
						matt.specialAnim = true;
					});

				case 'switch':
					getFieldFromID(0).singers = [];
					var char = boyfriend;

					switch (v2) {
						case 'all':
							getFieldFromID(0).owner = tom;
							getFieldFromID(0).singers = [tom, matt, boyfriend];
						case 'tom':
							getFieldFromID(0).owner = tom;
							getFieldFromID(0).singers = [tom];
							char = tom;
						case 'matt':
							getFieldFromID(0).owner = matt;
							getFieldFromID(0).singers = [matt];
							char = matt;
						case 'matt, edd':
							getFieldFromID(0).owner = matt;
							getFieldFromID(0).singers = [matt, boyfriend];
						default:
							getFieldFromID(0).owner = boyfriend;
							getFieldFromID(0).singers = [boyfriend];
					}

					playHUD.iconP1.changeIcon(char.healthIcon);
					playHUD.healthBar.setColors(char.healthColour, dad.healthColour);
			}
	}
}
