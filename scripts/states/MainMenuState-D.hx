import funkin.scripting.ScriptedState;
import funkin.game.shaders.OverlayShader;
import funkin.game.shaders.MadnessShaders.NTSCGlitch;
import funkin.game.shaders.MadnessShaders.Abberation;
import openfl.filters.ShaderFilter;
import flixel.text.FlxText;
import flixel.addons.transition.FlxTransitionableState;
import funkin.states.transitions.ScriptedTransition;
import funkin.states.TitleState;
import funkin.states.StoryMenuState;
import funkin.states.FreeplayState;
import funkin.states.options.OptionsState;
import funkin.states.CreditsState;
import funkin.game.shaders.GreenScreenShader;
import funkin.utils.WindowUtil;
import funkin.scripting.PluginsManager;
import funkin.api.DiscordClient;
import flixel.text.FlxBitmapText;
import flixel.graphics.frames.FlxBitmapFont;

var options = ['story mode', 'freeplay', 'options', 'gallery', 'credits', 'achievements'];
var transitioning = false;

var canSelect = true;
var curSelected = 0;
var controls = Controls.instance;

var xButton;

var buttons:FlxTypedGroup;
var chars:FlxTypedGroup;
var ad:FlxSprite;
var adX:FlxSprite;
var buttonOffsets = [[36, 6], [36, 6], [32, 0], [36, 11], [23, 1]];
var charOffsets = [[100, 73], [70, 40], [69, 79], [67, 55], [80, 62]];

var trophy:FlxSprite;

var clicksOnChars = 0;
var colorcorrection = newShader('colorcorrection');

var overlaps = [];

function onLoad()
{
	persistentDraw = true;
	persistentUpdate = true;

	DiscordClient.changePresence('Browsing the Main Menu');

	add(new FlxSprite().makeGraphic(1280, 720, 0xFFF58FFF));

	bg = new FlxSprite().loadGraphic(Paths.image('menus/main/BGMenuDrawing'));
	bg.blend = BlendMode.DARKEN;
	add(bg);

	bgF = new FlxSprite().loadGraphic(Paths.image('menus/freeplay/bg'));
	bgF.x -= 1280;
	add(bgF);
	bgcut = new FlxSprite().loadGraphic(Paths.image('menus/freeplay/bgcut'));
	bgcut.x += 960;
	add(bgcut);

	sq = new FlxSprite(500).loadGraphic(Paths.image('menus/main/Squares'));
	sq.scale.set(1.3,1);
	sq.alpha = 0.8;
	add(sq);

	logo = new FlxSprite(650, 100).loadGraphic(Paths.image('menus/main/PinkLogo'));
	logo.blend = BlendMode.HARDLIGHT;
	logo.alpha = 0.3;
	add(logo);

	cd1 = new FlxSprite(500, 570).loadGraphic(Paths.image('menus/main/disc'));
	add(cd1);
	cd2 = new FlxSprite(1150, -100).loadGraphic(Paths.image('menus/main/disc'));
	add(cd2);
	bar = new FlxSprite(0, -45).loadGraphic(Paths.image('menus/main/bar'));
	add(bar);

	var black2 = new FlxSprite().makeGraphic(1280,720,FlxColor.PURPLE);
	black2.alpha = 0.25;
	black2.blend = BlendMode.SOFTLIGHT;
	add(black2);

	overlay = new FlxSprite(-5).loadGraphic(Paths.image('menus/main/BlackOverlay'));
	add(overlay);

	chars = new FlxTypedGroup();
	add(chars);

	accGroup = new FlxTypedGroup();
	add(accGroup);

	buttons = new FlxTypedGroup();
	add(buttons);

	buttonHitboxes = new FlxTypedGroup();

	for (i in 0...options.length-1)
	{
		var option = options[i];

		var button = new FlxSprite();
		button.frames = Paths.getSparrowAtlas('menus/main/menu buttons');
		button.animation.addByPrefix('idle', option + ' basic', 24, true);
		button.animation.addByPrefix('selected', option + ' white', 24, true);
		button.animation.play('idle');
		button.setPosition(-30, 10 + (( i > 2 ? 130 : 125) * i));
		button.scale.set(0.85, 0.85);
		button.updateHitbox();
		button.ID = i;
		button.antialiasing = true;
		buttons.add(button);

		// if (i == 3 && !fullAccess)
		// {
		// 	colorcorrection.setFloat('brightness', 0);
		// 	colorcorrection.setFloat('contrast', 1);
		// 	colorcorrection.setFloat('saturation', 0.5);
		// 	button.shader = colorcorrection;
		// 	button.color = 0xFF929292;
		// }

		var hitbox = new FlxSprite(button.x, button.y).makeGraphic(1, 1, FlxColor.RED);
		hitbox.scale.set(button.width * 0.9, button.height * 0.625);
		hitbox.updateHitbox();
		hitbox.centerOnObject(button);
		hitbox.x += 25;
		hitbox.ID = i;
		
		// i cant be bothered man
		if (i == options.length - 1) hitbox.y -= 25;

		buttonHitboxes.add(hitbox);

		var char = new FlxSprite();
		char.frames = Paths.getSparrowAtlas('menus/main/menu chars');
		char.animation.addByPrefix('idle', option + ' idle', 12, true);
		char.animation.addByPrefix('select', option + ' confirm', 24, false);
		char.animation.play('idle');
		char.scale.set(0.8, 0.8);
		char.updateHitbox();
		char.setPosition(logo.x + (logo.width - char.width) / 2, logo.y + (logo.height - char.height) / 2);
		char.visible = false;
		char.ID = i;
		char.antialiasing = true;
		chars.add(char);
	}
	buttons.members[4].y -= 25;

	xButton = new FlxSprite(1280, 20).loadGraphic(Paths.image('UI/window/x'));
	xButton.scale.set(0.5, 0.5);
	xButton.updateHitbox();
	xButton.x = FlxG.width - xButton.width - 10;
	add(xButton);

	trophy = new FlxSprite().loadGraphic(Paths.image('menus/main/trophy2'));
	trophy.loadGraphic(Paths.image('menus/main/trophy1'));
	trophy.scale.set(0.65, 0.65);
	trophy.updateHitbox();
	trophy.setPosition(10, FlxG.height - trophy.height);
	accGroup.add(trophy);

	final font = FlxBitmapFont.fromMonospace(Paths.image("menus/trophies/symbolgrid"), "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ%.-*", new FlxPoint(69, 80));

    achievements = new FlxBitmapText(0,0,'', font);
	achievements.color = FlxColor.WHITE;
    achievements.text = 'ACHIEVEMENTS';
    achievements.scale.set(0.5,0.5);
	achievements.updateHitbox();
	achievements.centerOnObject(trophy);
	achievements.x = (trophy.x + trophy.width);
    accGroup.add(achievements);

	clickCounter = new FlxText();
	clickCounter.setFormat(Paths.font('candy.otf'), 48, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	clickCounter.text = 'Clicks: ';
	clickCounter.setPosition(875, -clickCounter.height);
	add(clickCounter);

	trophyGrp = new FlxSpriteGroup();
	add(trophyGrp);

	ad = new FlxSprite().loadGraphic(Paths.image('menus/main/ad'));
	ad.scale.set(0.75,0.75);
	ad.updateHitbox();
	ad.setPosition(FlxG.width - ad.width - 20, FlxG.height - ad.height);
	add(ad);

	adX = new FlxSprite().makeGraphic(62, 55, FlxColor.RED);
	adX.setPosition(ad.x + ad.width - adX.width, ad.y);
	adX.alpha = 0.0001;
	add(adX);

	insults = new FlxText();
	insults.setFormat(Paths.font('candy.otf'), 20, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	insults.text = '..you have NOTHING better to do?';
	insults.setPosition(850, FlxG.height);
	add(insults);

	black = new FlxSprite().makeGraphic(1280, 720, FlxColor.BLACK);
	black.alpha = 0;
	add(black);

	confetti = new FunkinVideoSprite(0, 0, false);
	confetti.onFormat(() -> {
		confetti.setGraphicSize(1280);
		confetti.screenCenter();
		confetti.shader = new GreenScreenShader();
		confetti.alpha = 0;
	});

	confetti.load(Paths.video('confetti'));
	confetti.onStart(() -> {
		confetti.alpha = 1;
	});

	confetti.onEnd(() -> {
		confetti.alpha = 0;
	});

	add(confetti);
	confetti.play();
	confetti.pause();

	glitch = new NTSCGlitch(0);
	abb = new Abberation(0);

	var tempTrophies = [];
	if (FlxG.save.data.charClicks == null)
	{
		FlxG.save.data.charClicks = 0;
		FlxG.save.flush();
	}

	if (FlxG.save.data.trophyData != null)
	{
		for (i in 0...FlxG.save.data.trophyData.length)
		{
			if (!tempTrophies.contains(i))
			{
				giveTrophy(FlxG.save.data.trophyData[i], true);
				tempTrophies.push(i);
			}
		}
	}
	clicksOnChars = FlxG.save.data.charClicks;

	FlxG.camera.follow(null);
	PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [false]);
	FlxG.mouse.visible = true;
	FlxG.worldBounds.set(0, 720, 1280, 720);

	PluginsManager.callPluginFunc('Utils', 'saveFix', []);

	var save = FlxG.save.data.completedMenuShit.get('main');

	if (save == false || save == null)
	{
		FlxG.save.data.completedMenuShit.set('main', true);
		FlxG.save.flush();
	}

	// preloading freeplay so the transition dont freeze
	var p = 'menus/freeplay/';
	Paths.getSparrowAtlas(p + 'faces');
	Paths.getSparrowAtlas(p + 'tape');
	Paths.textureAtlas(p + 'vend');

	for (i in ['bg', 'bgcut', 'border', 'ctrl', 'arrow', 'score_square']) Paths.image(p + i);

	for (i in [
		'bf',
		'chester',
		'chica',
		'darnell',
		'dd',
		'dusk',
		'dwayne',
		'easter',
		'feast',
		'gf',
		'john',
		'lordx',
		'mack',
		'mm',
		'mighty',
		'pico',
		'retro',
		'sensei',
		'spoinky',
		'spookies',
		'sunky',
		'tenma',
		'test',
		'tricky',
		'ved',
		'whitty',
		'zardy',
		'zeus',
		'zanta',
		'mani'
	]) Paths.getSparrowAtlas(p + 'icons/' + i);

	overlaps = [xButton, trophy];

	for(i in chars.members) overlaps.push(i);
	for(i in buttonHitboxes.members) overlaps.push(i);
	for(i in accGroup.members) overlaps.push(i);

	changeSelection(0);
}

var whatever = 1;
var clicks = 0;
var clickTimer = 0;

function onUpdate(elapsed)
{
	if (FlxG.keys.justPressed.SEVEN && FlxG.keys.pressed.SIX && ClientPrefs.inDevMode)
	{
		FlxG.sound.music.volume = 0;

		vid = new FunkinVideoSprite(0, 0, false);

		vid.onFormat(() -> {
			vid.setGraphicSize(FlxG.width, FlxG.height);
			vid.updateHitbox();
			vid.screenCenter();
		});

		vid.load(Paths.video('beer'));

		vid.onEnd(() -> {
			FlxTransitionableState.skipNextTransIn = true;
			FlxTransitionableState.skipNextTransOut = true;

			FlxG.sound.music.volume = 0.4;
			FlxG.resetState();

			PluginsManager.callPluginFunc('Utils', 'fullSave', [true]);
            PluginsManager.callPluginFunc('AchievementManager', 'giveAll', []);
			FlxG.save.flush();
		});
		vid.play();
		add(vid);
	}

	if (canSelect)
	{
		if (controls.UI_UP_P) changeSelection(-1);
		if (controls.UI_DOWN_P) changeSelection(1);
		if (controls.ACCEPT) selectMenu();
		if (controls.BACK)
		{
			canSelect = false;
			FlxTransitionableState.skipNextTransOut = true;
			FlxG.sound.play(Paths.sound("cancelMenu-d"));
			FlxG.switchState(() -> new ScriptedState('TitleState-D'));
		}

		if (FlxG.mouse.wheel != 0) changeSelection(-FlxG.mouse.wheel);
		
		if (FlxG.mouse.overlaps(xButton))
		{
			xButton.loadGraphic(Paths.image("UI/window/x2"));

			if (FlxG.mouse.justPressed)
			{
				FlxTransitionableState.skipNextTransOut = true;
				FlxG.sound.play(Paths.sound("cancelMenu-d"));
				FlxG.switchState(() -> new ScriptedState('TitleState-D'));
			}
		}
		else xButton.loadGraphic(Paths.image("UI/window/x"));
		

		if (FlxG.mouse.overlaps(buttons) && !FlxG.mouse.overlaps(accGroup))
		{
			for (i in buttonHitboxes)
			{
				if (FlxG.mouse.overlaps(i))
				{
					if (i.ID == curSelected)
					{
						if (clicks == 1) selectMenu();
						else if (FlxG.mouse.justPressed) clicks += 1;
					}
					else if (FlxG.mouse.justPressed) changeSelection(i.ID - curSelected);

					// this way the mouse graphic properly loads :P
					break;
				}
			}
		}
		if ((FlxG.mouse.overlaps(achievements) || FlxG.mouse.overlaps(trophy)) && FlxG.mouse.justPressed)
		{
			if (curSelected != 5) changeSelection(5 - curSelected);
			else selectMenu();
		}

		if (FlxG.mouse.overlaps(chars) && !FlxG.mouse.overlaps(accGroup))
		{
			for (i in chars)
			{
				if (i.visible && FlxG.mouse.overlaps(i))
				{
					if (FlxG.mouse.justPressed) clickChar(i);
				}
			}
		}
	}

	clickTimer -= elapsed;

	if (clickTimer <= 0)
	{
		if (clickCounter.y >= 40)
		{
			FlxTween.tween(clickCounter, {y: -clickCounter.height}, 0.5, {ease: FlxEase.cubeIn});
			FlxTween.tween(insults, {y: FlxG.height}, 0.5, {ease: FlxEase.cubeIn});
		}

		clickTimer = 0;
	}

	if (glitch != null) glitch.update(elapsed);

	for (i in [cd1, cd2]) i.angle += (5 * whatever) * (60 * elapsed);	

	for (i in overlaps)
	{
		if (i != null)
		{
			if(FlxG.mouse.overlaps(i) && i.visible == true)
			{
				PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [true]);
				break;
			}
			else PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [false]);
		}
	}

	onUpdatePost(elapsed);
}

var lims = [-30, 1300, 572.5, 0];

function onUpdatePost(elapsed)
{
	if (FlxG.mouse.overlaps(adX) && FlxG.mouse.justPressed && adX.visible) ad.visible = adX.visible = false;

	if (FlxG.mouse.overlaps(ad) && ad.visible && FlxG.mouse.justPressed) FlxG.openURL('https://www.makeship.com/products/girlfriend-d-sides-plush');

	if (trophyGrp.members.length > 0 && !transitioning)
	{
		for (i in trophyGrp.members)
		{
			// FlxG.collide(i, border);

			if (FlxG.mouse.overlaps(i))
			{
				if (FlxG.mouse.pressed)
				{
					canSelect = false;
					i.x += FlxG.mouse.deltaScreenX;
					i.y += FlxG.mouse.deltaScreenY;
					i.maxVelocity.set(2000, 2000);
					i.updateHitbox();
					break;
				}
				else
				{
					if (FlxG.mouse.justReleased)
					{
						i.velocity.set(FlxG.mouse.deltaScreenX * 350, FlxG.mouse.deltaScreenY * 350);
						canSelect = true;
					}

					i.drag.set(1000, 1000);
				}
			}

			i.x = FlxMath.bound(i.x, -30, lims[1] - i.width);
			i.y = FlxMath.bound(i.y, 0, lims[2]);

			if (i.x <= lims[0] || (i.x) >= (lims[1] - i.width)) i.velocity.x *= -1;

			if ((i.y) >= lims[2] || i.y <= lims[3]) i.velocity.y *= -1;
		}
	}
}

function clickChar(char)
{
	clicksOnChars += 1;
	clickTimer = 4;

	if (FlxG.save.data.charClicks == null) FlxG.save.data.charClicks = 0;

	FlxG.save.data.charClicks = clicksOnChars;
	FlxG.save.flush();

	FlxTween.cancelTweensOf(char, ["scale.x", "scale.y", "angle"]);
	char.angle = FlxG.random.int(-25, 25, [char.angle]);
	char.scale.set(FlxG.random.float(1.15, 1.45), FlxG.random.float(0.325, 0.9));
	FlxTween.tween(char.scale, {x: 0.8, y: 0.8}, 0.25, {ease: FlxEase.backOut});
	FlxTween.tween(char, {angle: 0}, 0.2, {ease: FlxEase.backOut});

	var squeakSound = FlxG.sound.play(Paths.sound("squeakytoy"));
	squeakSound.pitch = FlxG.random.float(0.45, 1.5);

	clickCounter.text = 'Squeaks: ' + clicksOnChars;
	clickCounter.angle = FlxG.random.int(-5, 5);
	FlxTween.cancelTweensOf(clickCounter, ["angle"]);
	FlxTween.tween(clickCounter, {angle: 0}, 0.25, {ease: FlxEase.circOut});

	// if(clickTimer > 5)
	if (clickCounter.y < 55 && clicksOnChars >= 10)
	{
		FlxTween.cancelTweensOf(clickCounter, ["y"]);
		FlxTween.tween(clickCounter, {y: 55}, 0.5, {ease: FlxEase.cubeOut});
	}

	if (clicksOnChars % 100 == 0)
	{
		var sound = FlxG.sound.play(Paths.sound('confirmMenu'));
		sound.pitch = 1.15;
	}

	if (clicksOnChars >= 50)
	{
		FlxTween.cancelTweensOf(insults);
		FlxTween.tween(insults, {y: 600}, 0.325, {ease: FlxEase.cubeOut});
	}

	switch (clicksOnChars)
	{
		case 67:
			if (FlxG.random.bool(6.7))
			{
				insults.text = "lol";
				insults.x = 990;
			}

		case 100:
			insults.text = 'Seriously, you don\'t have ANYTHING better to do?';
			insults.x = 775;

		case 200:
			insults.text = "You're just gonna sit here and click " + getCurCharName() + " all day?\nYour parents must be SO proud...";
			insults.x = 750;

		case 300:
			switch (getCurCharName())
			{
				case 'Boyfriend':
					insults.text = "So, is your favorite Boyfriend because you're a basic bitch\nor because you want girlfriend?";
					insults.x = 700;

				case 'Girlfriend':
					insults.text = "Girlfriend, huh? \nI don't even need to insult you, the jokes write themselves :P";
					insults.x = 710;
				case 'Pico':
					insults.text = "NOBODY IS AS COOL AS PICO. DON'T EVEN TRY PUNK\n...pico is my favorite :)";
					insults.x = 750;

				case 'Skid & Pump':
					insults.text = "Is there a lore reason why they taped a banana to the wall?\nAre they stupid?";
					insults.x = 700;

				case 'Chester':
					insults.text = "... I don't like this guy.\nCan we move on to a different character? Please?";
					insults.x = 750;
			}
		case 400:
			insults.text = "You could be playing literally any song right now, but\nYou're choosing to... click a character 400 times.";
			insults.x = 725;

		case 500:
			insults.text = "Alright, you've clicked " + getCurCharName() + " 500 TIMES.\nDo you REALLY think something special is going to happen..?";

		case 501:
			insults.text = "...ok fine something special happened.\nNow go away please";
			insults.x = 775;
			giveTrophy('bronce', false);

		case 600:
			insults.text = "That's all you're getting out of me buddy.\nYou should feel honored, Pico is my FAVORITE.\nYou're LUCKY to have that 1/1 plushie..";

		case 700:
			insults.text = "No no that's really all you're getting.";

			if (getCurCharName() != 'Pico')
			{
				insults.text = insults.text + "\nYou're not getting " + getCurCharName() + " buddy, sorry!";
				insults.x = 800;
			}
			else
			{
				insults.text = insults.text + "\nYou already have the best one, there's no need for more.";
				insults.x = 725;
			}
		case 800:
			insults.text = "I'm sure you had a LOT of friends in high school.\nHow about college? Any friends then either?\nOhhhh wait...\nHow about preschool?";
			insults.x = 800;

		case 900:
			insults.text = "Seriously dude, there is nothing left. At this point you're just\ntesting the game's limits.I don't have anything else to give you,\nyou'd be better off playing some of the songs.\nPlease.";
			insults.x = 675;

		case 950:
			insults.text = "Come on man. Please. I know you're better than this.";
			insults.x = 775;

		case 975:
			insults.text = "Please. Please stop. There's nothing left. I promise.";
			insults.x = 785;

		case 980:
			insults.text = "Please.";
			insults.x = 975;

		case 985:
			insults.text = "Please.\nPlease.";

		case 990:
			insults.text = "I DON'T KNOW WHAT YOU WANT FROM ME, BUT\nPLEASE STOP. I BEG YOU, STOP CLICKING "
				+ getCurCharName().toUpperCase()
				+ "\nWHY ARE YOU DOING THIS TO ME";
			insults.x = 800;

		case 995:
			insults.text = "DON'T MAKE ME DO THIS";
			insults.x = 900;

		case 999:
			insults.text = "coward.";
			insults.x = 985;

		case 1000:
			insults.text = "Fine, just take it. Guess you did it. Congrats on...\nwinning, or whatever. I don't know.\nPlease leave.";
			insults.x = 800;
			giveTrophy('silver', false);

		case 1100:
			insults.text = "You know what, I'm just gonna leave!\nI'm gonna stop talking to you.";
			insults.x = 830;

		case 1500:
			if (getCurCharName() == "Pico")
			{
				insults.text = "So... you like pico too?";
				insults.x = 875;
			}

		case 1999:
			insults.text = "You've made it so far, all for what?\nFor a BOYFRIEND PLUSH? REALLY?";
			insults.x = 850;

		case 2000:
			insults.text = "Here. Take it. I don't even care anymore.\nKeep going if you want, there's only two left.\nBut uh.. you don't want that last one.";
			insults.x = 775;
			giveTrophy('gold', false);

		case 3000:
			insults.text = "look man, this next one is all yours but..\nfor your sake you REALLY shouldn't get the last one.\nthere's still time to stop now";
			insults.x = 760;

		case 3500:
			insults.text = "Still time to cancel out of this man.";
			insults.x = 850;

		case 4000:
			insults.text = "She's drawing closer. Get that last trophy and get out of here.";
			insults.x = 700;

		case 4999:
			insults.text = "Alright, last warning. This next click is your last trophy.\nTake this one and stop. Please.\nI know I was harsh before but, you seriously don't want that last one.";
			insults.x = 650;

		case 5000:
			insults.text = "I hope you'll listen, because I'm out of here.\nGood luck soldier, if you value your life\nyou'll stop now.";
			insults.x = 720;
			giveTrophy('diamond', false);

		case 10000:
			giveTrophy('god', false);

		default:
			if (clicksOnChars > 5000 && clicksOnChars < 10000) insults.text = 10000 - clicksOnChars + " clicks away from meeting god.";
			else if (clicksOnChars >= 10000) insults.text = "";
	}
}

var trophyToCharacter = new StringMap();
trophyToCharacter.set('bronce', 'Pico');
trophyToCharacter.set('silver', 'BF');
trophyToCharacter.set('gold', 'GF');
trophyToCharacter.set('diamond', 'Chester');
trophyToCharacter.set('god', 'GOD');

final trophy_scale = 0.6;

var trophyCount = 0;

function giveTrophy(trophyColor, skipAnim)
{
	trophyCount += 1;

	var trophy = new FlxSprite().loadGraphic(Paths.image('menus/main/trophies/' + trophyColor));
	trophy.ID = trophyCount;
	trophy.screenCenter();

	final pos = [915 - (115 * (trophyCount - 1)), 572.5];

	if (!skipAnim)
	{
		canSelect = false;

		add(trophy);
		confetti.play();
		confetti.alpha = 1;
		FlxG.sound.play(Paths.sound('happy happy joy joy'));

		var ogPos = [trophy.x, trophy.y];
		trophy.scale.set(0.1, 0.1);
		trophy.updateHitbox();
		trophy.screenCenter();
		trophy.y += FlxG.height;

		var trophyTxt = new FlxText();
		trophyTxt.setFormat(Paths.font('candy.otf'), 48, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		trophyTxt.text = "You got the " + trophyToCharacter.get(trophyColor) + " trophy for clicking " + clicksOnChars + " times!";
		trophyTxt.borderSize = 2;
		trophyTxt.screenCenter(FlxAxes.X);
		trophyTxt.y = -trophyTxt.height;
		add(trophyTxt);

		FlxTween.tween(black, {alpha: 0.8}, 0.8);
		FlxTween.tween(trophyTxt, {y: 20}, 0.8, {startDelay: 0.5, ease: FlxEase.cubeOut});
		FlxTween.tween(trophy, {
			x: ogPos[0],
			y: ogPos[1],
			"scale.x": 1,
			"scale.y": 1
		}, 1, {
			ease: FlxEase.cubeOut,
			onUpdate: (t) -> {
				trophy.updateHitbox();
			}
		});

		if (getOption("Streamer Mode")) WindowUtil.centerWindowOnPoint(FlxPoint.get(WindowUtil.monitorResolutionWidth / 2, WindowUtil.monitorResolutionHeight / 2));

		var ogWinPos = [FlxG.stage.window.x, FlxG.stage.window.y];
		var time = 4;

		if (trophyColor == "god")
		{
			time = 15;

			FlxG.camera.filters = [new ShaderFilter(glitch), new ShaderFilter(abb)];

			FlxTimer.wait(7, FlxG.sound.play(Paths.sound("god")));

			FlxTween.tween(FlxG.sound.music, {pitch: 0.2, volume: 0.1}, 5, {startDelay: 1});
			FlxTween.tween(FlxG.camera, {zoom: 1.5}, 15, {startDelay: 1, ease: FlxEase.cubeInOut});

			if (getOption("Streamer Mode"))
			{
				FlxTween.num(0, 1, 10, {
					startDelay: 5,
					onUpdate: (t) -> {
						FlxG.stage.window.x = ogWinPos[0] + (FlxG.random.int(-50, 50) * t.value);
						FlxG.stage.window.y = ogWinPos[1] + (FlxG.random.int(-50, 50) * t.value);
					}
				});
			}

			FlxTween.num(0, 15, 10, {
				startDelay: 5,
				ease: FlxEase.quadIn,
				onUpdate: (t) -> {
					glitch.setGlitch(t.value);
				}
			});

			FlxTween.num(0, 2, 8, {
				startDelay: 10,
				onUpdate: (t) -> {
					abb.setChrom(t.value);
				}
			});
		}

		FlxTimer.wait(time, () -> {
			FlxTween.cancelTweensOf(FlxG.sound.music);
			FlxTween.cancelTweensOf(FlxG.camera);
			FlxG.sound.music.pitch = 1;
			FlxG.sound.music.volume = 1;
			FlxG.camera.zoom = 1;
			FlxG.camera.filters = [];

			glitch.setGlitch(0);
			abb.setChrom(0);

			if (getOption("Streamer Mode")) WindowUtil.centerWindowOnPoint(FlxPoint.get(WindowUtil.monitorResolutionWidth / 2, WindowUtil.monitorResolutionHeight / 2));

			FlxTween.tween(black, {alpha: 0}, 1);
			FlxTween.tween(trophyTxt, {y: -trophyTxt.height}, 1, {ease: FlxEase.cubeIn});

			FlxTween.tween(trophy, {
				"scale.x": 0.3,
				"scale.y": 0.3,
				x: pos[0],
				y: pos[1]
			}, 1, {
				ease: FlxEase.cubeInOut,
				onUpdate: (t) -> {
					trophy.updateHitbox();
				},
				onComplete: () -> {
					remove(trophy);
					trophyGrp.add(trophy);
					canSelect = true;

					FlxTimer.wait(0.1, () -> {
						trophyTxt.destroy();
					});
				}
			});
		});

		if (FlxG.save.data.trophyData == null) FlxG.save.data.trophyData = [];

		FlxG.save.data.trophyData.push(trophyColor);
		FlxG.save.flush();
	}
	else
	{
		trophyGrp.add(trophy);
		trophy.scale.set(0.3, 0.3);
		trophy.updateHitbox();
		trophy.setSize(75, 100);
		trophy.setPosition(pos[0], pos[1]);
	}

	var char = trophyToCharacter.get(trophyColor).toLowerCase();
	var compsave = FlxG.save.data.trophyCompletion.get(char);

	if ((compsave == false || compsave == null))
	{
		FlxG.save.data.trophyCompletion.set(char, true);

		FlxG.save.flush();
	}
}

function changeSelection(change)
{
	if (!canSelect) return;

	FlxG.sound.play(Paths.sound('scrollMenu-d'));
	curSelected += change;

	if (curSelected > options.length - 1) curSelected = 0;
	if (curSelected < 0) curSelected = options.length - 1;

	// if(curSelected != 5)
	// {

		for (button in buttons.members)
		{
			if (button.ID == curSelected) 
			{
				button.animation.play('selected');
				button.offset.set(buttonOffsets[curSelected][0] * button.scale.x, buttonOffsets[curSelected][1] * button.scale.y);
				button.zIndex = 999;
			}
			else
			{
				button.zIndex = button.ID;
				button.animation.play('idle');
				button.offset.set(0, 0);
			}
		}

		if (curSelected == 5)
		{
			trophy.loadGraphic(Paths.image('menus/main/trophy2'));
			achievements.color = 0xfff6b2fd;
		}
		else
		{
			trophy.loadGraphic(Paths.image('menus/main/trophy1'));
			achievements.color = 0xffdf75e9;

			for (c in chars) c.visible = c.ID == curSelected;

		}
	// } else {
	// }

	refreshZ(buttons);
}

function selectMenu()
{
	// lock freeplay & gallery if you havent beaten weeks 1-3
	// if (options[curSelected] == 'gallery' && !fullAccess)
	// {
	// 	clicks = 0;

	// 	FlxG.sound.play(Paths.sound('menus/FLASHING_DISCLAIMER'), 0.4);
	// 	FlxTween.cancelTweensOf(FlxG.camera);
	// 	FlxG.camera.zoom = 1.1;
	// 	FlxG.camera.scrollAngle += 2;

	// 	FlxTween.tween(FlxG.camera, {zoom: 1, scrollAngle: 0}, 0.4, {ease: FlxEase.bounceOut});
	// 	return;
	// }

	canSelect = false;
	FlxG.sound.play(Paths.sound("menus/menu_" + Std.string(curSelected + 1)));
	var sound = FlxG.sound.play(Paths.sound('confirmMenu'), 0.7);

	for (i in 0...chars.members.length)
	{
		final char = chars.members[i];

		char.animation.play('select', true);
		char.offset.set(charOffsets[i][0], charOffsets[i][1]);
	}

	whatever = 3;
	bar.setColorTransform(1, 1, 1, 1, 100, 100, 100, 0);
	bg.blend = null;

	FlxTween.tween(FlxG.camera, {zoom: 1.06125}, 0.5, {ease: FlxEase.quintOut});

	FlxTimer.wait(0.625, () -> {
		switch (options[curSelected])
		{
			case 'story mode':
				FlxG.switchState(() -> {
					new StoryMenuState();
				});

			case 'freeplay':
				transitioning = true;
				FlxG.sound.play(Paths.sound('menus/2freeplay_transition'), 0.7);
				FlxG.save.data.fromMain = true;
				FlxTransitionableState.skipNextTransIn = true;
				FlxTransitionableState.skipNextTransOut = true;

				FlxTween.tween(FlxG.camera, {zoom: 1}, 0.5, {ease: FlxEase.backOut});

				FlxTween.tween(bgcut, {x: 10}, 0.6, {ease: FlxEase.quintOut, startDelay: 0.3});
				FlxTween.tween(bgF, {x: 0}, 0.6, {ease: FlxEase.quintOut, startDelay: 0.3});

				FlxTween.tween(bg, {alpha: 0}, 0.425, {ease: FlxEase.quintIn});
				FlxTween.tween(sq, {alpha: 0}, 0.425, {ease: FlxEase.quintIn});
				FlxTween.tween(ad, {alpha: 0}, 0.425, {ease: FlxEase.quintIn});
				FlxTween.tween(logo, {alpha: 0}, 0.625);
				FlxTween.tween(cd1, {y: cd1.y + 200}, 0.625, {ease: FlxEase.quintIn});
				FlxTween.tween(cd2, {y: cd2.y - 175}, 0.625, {ease: FlxEase.quintIn});
				FlxTween.tween(bar.scale, {x: 1.5, y: 1.5}, 0.625, {ease: FlxEase.quintIn});
				FlxTween.tween(overlay, {x: overlay.x - 700}, 0.625, {ease: FlxEase.quintIn});

				for (i in buttons.members) FlxTween.tween(i, {x: i.x - 800}, 0.6, {startDelay: 0.025 * i.ID, ease: FlxEase.backIn});

				FlxTween.tween(chars.members[curSelected], {x: 1280}, 0.625, {ease: FlxEase.backIn});

				for (i in trophyGrp.members) FlxTween.tween(i, {y: FlxG.height + i.height + 10, alpha: 0}, 0.4 + (0.05 * (i.ID)), {ease: FlxEase.backIn});

				for (i in [trophy, achievements]) FlxTween.tween(i, {y: FlxG.height + i.height + 10, alpha: 0}, 0.4, {ease: FlxEase.backIn});

				FlxTimer.wait(0.8, () -> {
					FlxG.switchState(() -> {
						new FreeplayState();
					});
				});

			case 'credits':
				openSubState(new ScriptedSubstate('CreditsRollSubState'));

			case 'options':
				OptionsState.onPlayState = false;
				FlxG.switchState(() -> {
					new OptionsState();
				});

			case 'gallery':
				FlxG.switchState(() -> {
					new ScriptedState('Gallery');
				});

			case 'achievements':
				FlxG.switchState(() -> {
					new ScriptedState('AchievementsState-D');
				});
		}
	});
}

function getCurCharName()
{
	var charName = '';

	switch (options[curSelected])
	{
		case 'story mode':
			charName = 'Boyfriend';

		case 'freeplay':
			charName = 'Girlfriend';

		case 'options':
			charName = 'Pico';

		case 'gallery':
			charName = 'Skid & Pump';

		case 'credits':
			charName = 'Chester';
	}
}