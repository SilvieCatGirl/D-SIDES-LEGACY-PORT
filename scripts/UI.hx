import flixel.text.FlxText;
import flixel.FlxObject;
import flixel.FlxCameraFollowStyle;

import funkin.utils.CameraUtil;
import funkin.FunkinAssets;

import funkin.Mods;

using StringTools;

if (Mods.currentModDirectory != modFolder) return;

function onCreatePost()
{
	// precaching pause assets
	if (!ClientPrefs.lowQuality)
	{
		Paths.image('menus/pause/overlay');
		Paths.image('menus/checker');
		Paths.image('menus/pause/side bars');
		Paths.image('menus/pause/bottom box');
		Paths.image('menus/pause/top box');
		Paths.getSparrowAtlas('menus/pause/pause buttons');
		Paths.image('menus/pause/PAUSE');
		Paths.image('menus/pause/overlay');
		Paths.image('menus/pause/cover vol 1');
		
		for (i in 1...10)
			Paths.sound('keys/keyClick' + i);
			
		Paths.music("breakfast");
		
		Paths.sound('keys/keyClick9');
		for (i in 1...8)
			Paths.sound('misses/miss' + i);
	}
	
	FlxG.mouse.visible = false;
	for (m in [playHUD.timeTxt, playHUD.scoreTxt])
	{
		m.setFormat(Paths.font("tomo.otf"), 24, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		m.borderSize = 3;
	}
	
	playHUD.scoreTxt.y -= 10;
	FlxG.mouse.load(Paths.image('UI/window/cursor1').bitmap, 0.325);
	
	if (FlxG.save.data.restarting)
	{
		camHUD.flash(FlxColor.BLACK, 1);
		FlxG.save.data.restarting = false;
	}
	


	if (FunkinAssets.exists(Paths.modFolders(StringTools.replace('songs/' + PlayState.SONG.song.toLowerCase() + '/data/lyrics.json', ' ', '-')))) initScript('data/scripts/Lyrics');
}

function onUpdatePost(elapsed)
{
	canAccessEditors = ClientPrefs.inDevMode;
	scoreTxt.scale.set(1, 1);
	
	if (FlxG.keys.justPressed.NINE) playHUD.iconP1.changeIcon('bf-old');
	
	if (ClientPrefs.inDevMode)
	{
		if (FlxG.keys.justPressed.THREE) playbackRate -= 0.1;
		if (FlxG.keys.justPressed.FOUR) playbackRate = 1;
		if (FlxG.keys.justPressed.FIVE) playbackRate += 0.1;
		
		if (playbackRate < 0.1) playbackRate = 0.1;
		else if (playbackRate > 3) playbackRate = 3;
	}
}

var lastSound = 0;

function noteMiss(note)
{
	if (!note.isSustainNote && !ClientPrefs.lowQuality)
	{
		var rand = FlxG.random.int(1, 7, [lastSound]);
		lastSound = rand;
		FlxG.sound.play(Paths.sound("misses/miss" + rand), 0.3);
	}
}

function onEvent(eventName)
{
	switch (eventName)
	{
		case 'Hey!':
			gf.playAnimForDuration('hey', 1);
	}
}

var camFollow:FlxObject;

function onGameOverStart()
{
	FlxTimer.wait(0.001, () -> {
		if (GameOverSubstate.instance.boyfriend != null)
		{
			switch(GameOverSubstate.characterName)
			{
				case 'modern_amy_die':
					FlxG.camera.zoom = 0.8;
					FlxG.camera.snapToTarget();		
				case 'bf-dead':
					camFollow = new FlxObject(GameOverSubstate.instance.boyfriend.x + 250, GameOverSubstate.instance.boyfriend.y + 220);
					FlxG.camera.follow(camFollow, FlxCameraFollowStyle.LOCKON, 0);
				case 'bf-troubleshoot':
					FlxG.camera.zoom = 3;
					FlxG.camera.scrollAngle = 0;
					camFollow = new FlxObject(GameOverSubstate.instance.boyfriend.getGraphicMidpoint().x - 20, GameOverSubstate.instance.boyfriend.getGraphicMidpoint().y - 40);
					FlxG.camera.follow(camFollow, FlxCameraFollowStyle.LOCKON, 0);
					FlxG.camera.snapToTarget();
			}
		}
	});
	
	if(Paths.sanitize(PlayState.SONG.song) != 'zanta')
	{
		var credits = [];
		switch (GameOverSubstate.characterName)
		{
			case 'mobian_bf-dead':
				credits = ['Game Over (JP)', 'squishyzumorizu', [24, 8, 800]];
			case 'pico-dead':
				credits = ['Game Over (Pico)', 'squishyzumorizu', [24, 8, 800]];
			case 'bf-troubleshoot':
				credits = ['Game Over (Troubleshootin\')', 'PurpleKav', [24, 8, 800]];
			default:
				credits = ["Game Over", 'theWAHbox, Sturm, Wrathstetic', [24, -5, 500]];
		}
		
		var songtxt = callOnPlugin('Utils', 'menuIntroCard', credits);
		songtxt.camera = CameraUtil.lastCamera;
		GameOverSubstate.instance.add(songtxt);
	}		
}

function onDestroy()
{
	FlxG.mouse.visible = true;
	
	Conductor.bpmChangeMap.resize(0);
	Conductor.bpm = 102;
}

var kills = ['Gum Note', 'Ice Note', 'GunshotNote', 'Accelerant Gun', 'AxeNote', 'Egg Note'];

function onSpawnNote(note)
{
	if (ClientPrefs.mechanics) return;
	
	for (i in kills)
	{
		if (note.noteType == i && note.lane == 0) return ScriptConstants.STOP_FUNC;
	}
}
