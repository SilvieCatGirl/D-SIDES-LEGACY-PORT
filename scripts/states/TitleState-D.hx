import funkin.Mods;
import funkin.FunkinAssets;
import funkin.audio.FunkinSound;
import funkin.backend.Conductor;
import funkin.states.TitleState;
import funkin.states.MainMenuState;
import funkin.utils.MathUtil;
import flixel.addons.display.FlxBackdrop;
import flixel.text.FlxText;
import funkin.scripting.PluginsManager;
import flixel.addons.transition.FlxTransitionableState;
import funkin.states.transitions.ScriptedTransition;
import funkin.audio.visualize.PolygonSpectogram;
import funkin.audio.visualize.PolygonSpectogram.VISTYPE;
import funkin.audio.visualize.SpectogramSprite.SPECDIRECTION;
import funkin.api.DiscordClient;
import funkin.game.shaders.ColorSwap;

var dance:FlxSprite;
var logo:FlxSprite;
var bg:FlxBackdrop;
var bg2:FlxBackdrop;
var skippedIntro:Bool = false;
var controls = Controls.instance;
var viz:PolygonSpectogram;
var colorTween:FlxTween;
var introTxt:FlxText;

// array of flavor text that appears during the intro sequence
var flavorText:Array<Array<String>> = [
	['my name', 'jeff'],
	['rule number one', 'always boss up'],
	['remember when we', 'used to'],
	['now we gay', 'and like boys'],
	['its eeffoc', 'and its funny'],
	['coffee spelt backwards', ' is eeffoc'],
	['2 cool', '4 skool'],
	['yes i love nightmarevision', 'how did you know'],
	['you know who it is', 'big boner'],
	['thank you speed', 'i needed that'],
	['"swap mod"', 'we are going to kill you'],
	['four guys from new jersey', 'want to hurt me'],
	['you know what that means!', 'fish!'],
	['what does the d', 'stand for'],
	['nawr nawr nawr', 'youre pibby'],
	['listen to', 'revengeseekerz'],
	['jane for life', 'i love hyperpop'],
	['d sides', 'v slice'],
	['friend me on fortnite', 'my user is louisross2012'],
	['i have just got to poo', 'sorry'],
	['calling out from springfield!', 'calling out from simpsons world'],
	['we are yellow like pee', 'we are so funny'],
	['meme:', 'approved!'],
	['please approve my meme', 'knucckelds pleasee'],
	['MRS BEE', 'FOCKIN ELL'],
	['bro is jeffy', 'bro is literally jeffy'],
	['THEY/THEM - OFF', 'D SIDES - ON'],
	['fuck air', 'fuck water'],
	['my mutuals are dumber than a pound of bricks', 'what day was it one days ago'],
	['anything is an fnf intro text', 'if you really try'],
	['hey d-sides', 'what doin?'],
	['its amazing', 'and.. it\'s digital!'],
	['secret pomni', 'easter eggs'],
	['bro is playing d sides', 'bro is playing d sides'],
	['at the movies', 'about to watch mufasa'],
	['i owe my life', 'to fifleo'],
	['what is this', 'd-sides blud doin'],
	['the d', 'stands for diddy'],
	['the d', 'stands for donkey'],
	['the d', 'stands for dih'],
	['the d', 'stands for diddy (kong)'],
	['the d', 'stands for Uhhh idk i forgot'],
	['the d', 'stands for d'],
	['the d', 'stands for dore'],
	['the d', 'stands for mmmm donuts'],
	['the d', 'stands for doodoo feces'],
	['the d', 'stands for domer'],
	['the d', 'stands for "dont ask what the d stands for"'],
	['the d', 'stands for dingaling'],
	['the d', 'stands for divorced'],
	['this does not', 'mama the mia'],
	['its time to ragebait', 'my favorite british television'],
	['you have to', 'bless me bro'],
	['im takin yo keys', 'im takin yo keys'],
	['BUDDY ON THE ROOF', 'THERES A BUDDY ON THE ROOF'],
	['say some gangster is dissin your fly girl', 'hit em with one of deez'],
	['alan.', 'we are SO fucked'],
	['that was cool', 'im gonna do her then TP the school'],
	['with help from', 'bikini bottom'],
	['dont say that', 'youre not supposed to say that kind of stuff'],
	['NO!!!!!!!', 'YOU CANNOT SAY THAT!!!'],
	['spongebob', 'patrick'],
	['huggy wuggy seek scary blue..', '....zumbo zauce'],
	['bro got tricked', 'by bob burger'],
	['rest in peace trixie', 'the dsides token cat'],
	['rest in peace buddy', 'best dog lowkey'],
	['repost if', 'chilling'],
	['repost if', 'killing'],
	['repost if', 'butt naked'],
	['repost if', 'diddy...']
];

var randChoice = ['test', 'test'];
var customCurBeat = -1;

var cheatArray:Array<Int> = [
    2, // Up
    2, // Up
    1, // Down
    1, // Down
    0, // Left
    3, // Right
    0, // Left
    3, // Right
];
var whatever = new ColorSwap();

var curCheatPos:Int = 0;
var cheatActive:Bool = false;

var startBeatingIt:Bool = false;

function onLoad()
{
	Paths.music('girlfriendsRingtone');
	Conductor.bpmChangeMap.resize(0);
	Conductor.bpm = 102;
	FlxG.camera.addShader(whatever.shader);

	PluginsManager.populate();
	PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [false]);
	DiscordClient.changePresence('Viewing the Title Screen');

	if (FlxG.sound.music != null) FlxG.sound.music.stop();

	customCurBeat = -1;

	startBeatingIt = false;

	FlxTimer.wait(1, () -> {
		FunkinSound.playMusic(Paths.music('freakyMenu-d'), 0.45);

		startBeatingIt = true;

		onBeatHit();

		viz = new PolygonSpectogram(FlxG.sound.music, FlxColor.WHITE, 1280, 2, SPECDIRECTION.HORIZONTAL);
		viz.waveAmplitude = 720 / 4;
		viz.thickness = 4;
		viz.y = 720 / 2;
		viz.color = 0xFF525252;
		viz.alpha = 0.6;
		viz.zIndex = 1;
		add(viz);

		refreshZ();
	});

	randChoice = flavorText[FlxG.random.int(0, flavorText.length - 1)];

	bg = new FlxBackdrop(Paths.image("menus/checker"), FlxAxes.XY, 0, 0);
	bg.scale.set(4, 4);
	bg.color = 0xFFaa11fc;
	bg.visible = false;
	bg.antialiasing = false;
	add(bg);

	dance = new FlxSprite(600);
	dance.frames = Paths.getSparrowAtlas('menus/titlebump');
	dance.animation.addByPrefix('bump', 'Title', 24, false);
	dance.animation.play('bump');
	dance.visible = false;
	dance.scale.set(0.45, 0.45);
	dance.updateHitbox();
	dance.antialiasing = true;
	dance.zIndex = 2;
	add(dance);

	logo = new FlxSprite().loadGraphic(Paths.image('menus/logo'));
	logo.scale.set(0.325, 0.325);
	logo.updateHitbox();
	logo.screenCenter(FlxAxes.Y);
	logo.visible = false;
	logo.antialiasing = true;
	logo.zIndex = 3;
	add(logo);

	titleText = new FlxSprite();
	titleText.frames = Paths.getSparrowAtlas('menus/titleEnter');
	titleText.animation.addByPrefix('idle', "Press Enter to Begin", 24);
	titleText.animation.addByPrefix('press', "ENTER PRESSED", 24, false);
	// titleText.screenCenter(FlxAxes.X);
	titleText.setPosition(100, 600);
	titleText.screenCenter(FlxAxes.X);
	titleText.animation.play('idle');
	titleText.updateHitbox();
	titleText.visible = false;
	titleText.zIndex = 4;
	add(titleText);

	bgFade = new FlxSprite().makeGraphic(1280, 720, 0xFFaa11fc);
	bgFade.alpha = 0;
	add(bgFade);

	bgDoodles = new FlxSprite().loadGraphic(Paths.image('menus/doodles'));
	bgDoodles.scale.set(0.75, 0.75);
	bgDoodles.updateHitbox();
	bgDoodles.screenCenter();
	bgDoodles.color = 0xFFf6ccff;
	bgDoodles.alpha = 0;
	bgDoodles.zIndex = 0;
	add(bgDoodles);

	introTxt = new FlxText();
	introTxt.setFormat(Paths.font('Pixim.otf'), 60, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	introTxt.text = 'TEST';
	introTxt.borderSize = 4;
	introTxt.antialiasing = true;
	introTxt.screenCenter();
	introTxt.visible = false;
	introTxt.zIndex = 2;
	add(introTxt);

	var songtxt = PluginsManager.callPluginFunc('Utils', 'menuIntroCard', ["Gettin' Freaky", 'Philiplol, selora789', [24, 7]]);
	add(songtxt);
}

var entered = false;

function onEnter()
{
	if (viz != null) viz.color = 0xFFaa11fc;

	entered = true;
	FlxG.sound.play(Paths.sound('confirmMenu-d'));
	FlxG.camera.flash(FlxColor.WHITE, 1);
	titleText.animation.play('press');
	bg.color = 0xFF1fcd4d;
	FlxTimer.wait(1.5, () -> {
		ScriptedTransition.setTransition('SimpleSticker');

		FlxG.switchState(() -> new ScriptedState('MainMenuState-D'));
	});
}

function onUpdate(elapsed)
{
	if (FlxG.sound.music != null && FlxG.sound.music.playing) Conductor.songPosition = FlxG.sound.music.time;

	if (controls.ACCEPT || FlxG.mouse.justPressed)
	{
		if (!skippedIntro) skipIntro();
		else if (!entered) onEnter();
	}

	if (bg != null)
	{
		bg.x += 2.5 * (elapsed * 60);
		bg.y += 2.5 * (elapsed * 60);
	}

	FlxG.camera.zoom = MathUtil.decayLerp(FlxG.camera.zoom, 1, 6.25, elapsed);

	if (!cheatActive && skippedIntro) cheatCodeShit();
	
}

function changeTxt(text:String)
{
	introTxt.text = text;
	introTxt.screenCenter();
}

function onBeatHit()
{
	if (!startBeatingIt) return; // -_-

	customCurBeat += 1;

	if (cheatActive && customCurBeat % 2 == 0) whatever.hue += 0.125;

	if (!skippedIntro)
	{
		switch (customCurBeat)
		{
			case 0:
				changeTxt('DastardlyDeacon\nFifLeo\nEllisBros\nDuskieWhy\n ');
				introTxt.visible = true;
				FlxG.camera.zoom += 0.05;
				FlxTween.tween(bgDoodles, {alpha: 0.8}, 15, {startDelay: 1});
			case 2:
				changeTxt('DastardlyDeacon\nFifLeo\nEllisBros\nDuskieWhy\nPRESENT');
			case 4:
				changeTxt('Based off the Rhythm Game\n ');
				FlxG.camera.zoom += 0.05;
			case 6:
				changeTxt('Based off the Rhythm Game\nFRIDAY NIGHT FUNKIN');
			case 8:
				FlxTween.tween(bgFade, {alpha: 0.6}, 10);
				changeTxt(randChoice[0] + '\n \n ');
				FlxG.camera.zoom += 0.05;
			case 10:
				changeTxt(randChoice[0] + '\n \n' + randChoice[1]);
			case 12:
				FlxTween.tween(FlxG.camera, {zoom: 1.1}, 4, {ease: FlxEase.quadInOut});
				changeTxt('FRIDAY\n \n \n ');
			case 13:
				changeTxt('FRIDAY\nNIGHT\n \n ');
			case 14:
				changeTxt('FRIDAY\nNIGHT\nFUNKIN\n ');
			case 15:
				changeTxt('FRIDAY\nNIGHT\nFUNKIN\nD-SIDES');
			case 16:
				FlxG.camera.zoom += 0.05;
				skipIntro();
		}
	}

	if (dance != null) dance.animation.play('bump', true);

	if (logo != null)
	{
		logo.scale.set(0.325, 0.325);
		FlxTween.tween(logo.scale, {x: 0.3, y: 0.3}, 0.3, {ease: FlxEase.expoOut});
	}
}

function skipIntro()
{
	if (!skippedIntro)
	{
		skippedIntro = true;
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxG.camera.zoom = 1;

		if (viz != null) viz.color = 0xFF1fcd4d;

		FlxTween.cancelTweensOf(bgFade);
		FlxTween.cancelTweensOf(bgDoodles);
		bgFade.alpha = 0;
		bgDoodles.alpha = 0;
		introTxt.alpha = 0;

		FlxG.camera.flash(FlxColor.WHITE, 1);
		dance.visible = true;
		logo.visible = true;
		bg.visible = true;
		titleText.visible = true;
	}
}

function cheatCodeShit()
{
    if (controls.NOTE_LEFT_P || controls.UI_LEFT_P) codePress(0);
    if (controls.NOTE_DOWN_P || controls.UI_DOWN_P) codePress(1);
    if (controls.NOTE_UP_P || controls.UI_UP_P) codePress(2);
    if (controls.NOTE_RIGHT_P || controls.UI_RIGHT_P) codePress(3);
}

function codePress(input:Int)
{
    if (input == cheatArray[curCheatPos])
    {
        curCheatPos += 1;
        if (curCheatPos >= cheatArray.length) startCheat();
	}
    else curCheatPos = 0;
}


function startCheat()
{
	Conductor.bpmChangeMap.resize(0);
	Conductor.bpm = 155;
    cheatActive = true;

	viz.color = 0xFF1fcd4d;
	
    FunkinSound.playMusic(Paths.music('girlfriendsRingtone'), {
        startingVolume: 0.0,
        overrideExisting: true,
        restartTrack: true
    });

    FlxG.sound.music.fadeIn(4.0, 0.0, 1.0);
	FlxG.sound.play(Paths.sound('confirmMenu-d'));

    FlxG.camera.flash(FlxColor.WHITE, 1);
}