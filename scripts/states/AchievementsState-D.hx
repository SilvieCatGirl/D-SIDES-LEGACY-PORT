import funkin.Mods;
import funkin.input.TurboControl;
import funkin.states.AwardsState;
import flixel.text.FlxBitmapText;
import funkin.states.MainMenuState;
import funkin.scripting.PluginsManager;
import flixel.graphics.frames.FlxBitmapFont;
import funkin.input.TurboControl.TurboControlGroup;

var dataList;
var dataListLength;
var trophyGrp:FlxSpriteGroup;
var highlightGrp:FlxSpriteGroup;
var rows:FlxSpriteGroup;
var header2:FlxSprite;
var overlaps = [];
var inputs:Bool = true;
var curSelected = 0;

var turboGroup:TurboControlGroup;
var turboDown:TurboControl;
var turboUp:TurboControl;

using StringTools;

function onLoad()
{
	dataList = PluginsManager.callPluginFunc('AchievementShit', 'achievementList', []);

	dataListLength = dataList.length;

	add(new FlxSprite().loadGraphic(Paths.image('menus/trophies/wallpaper')));

	header = new FlxSprite(FlxG.width - 578, -2).loadGraphic(Paths.image('menus/trophies/achievementsuser'));
	add(header);

	rows = new FlxSpriteGroup();
	add(rows);

	highlightGrp = new FlxSpriteGroup(0, -22.5);
	add(highlightGrp);
	trophyGrp = new FlxSpriteGroup(0, -22.5);
	add(trophyGrp);

	final rowSpr = new FlxSprite().loadGraphic(Paths.image('menus/trophies/bar'));

	var rowCount = 3;
	var column = 0;

	for (i in 0...dataListLength)
	{
		final data = dataList[i];
		final row = Math.floor(i / 5);

		column++;

		if (i % 5 == 0)
		{
			rowCount++;
			column = 0;
		}

		final unlocked = checkAchievement(data.name);

		final file = unlocked ? 'menus/trophies/boxes/${data.file}' : 'menus/trophies/boxes/SECRET';

		var trophy = new FlxSprite().loadGraphic(Paths.image(file));
		trophy.scale.set(0.4, 0.4);
		trophy.updateHitbox();
		trophy.setPosition(57.5 + ((trophy.width * 1.125) * column), 21.5 + header.y + header.height + (rowSpr.height * row));
		trophy.ID = i;
		trophy.color = data.secret && !unlocked ? 0xFFffedab : FlxColor.WHITE;
		trophyGrp.add(trophy);

		var highlight = new FlxSprite(trophy.x, trophy.y).loadGraphic(Paths.image(file));

		if (data.secret) highlight.setColorTransform(1, 1, 1, 1, 150, 200, 50, 0);
		else highlight.setColorTransform(1, 1, 1, 1, 150, 150, 150, 0);

		highlight.scale.set(0.4, 0.4);
		highlight.updateHitbox();
		highlight.setPosition(trophy.x, trophy.y);
		highlight.scale.set(0.45, 0.45);
		highlight.alpha = 0.0001;
		highlightGrp.add(highlight);

		if (unlocked) overlaps.push(trophy);
	}

	for (i in 0...rowCount)
	{
		var row = new FlxSprite().loadGraphic(Paths.image('menus/trophies/bar'));
		row.setPosition(30, 20 + header.y + header.height + (row.height * i));
		rows.add(row);
	}

	header2 = (new FlxSprite(15, 45).loadGraphic(Paths.image('menus/trophies/achievementscollection')));
	add(header2);

	infoBack = new FlxSprite(700, 110).loadGraphic(Paths.image('menus/trophies/infobox'));
	add(infoBack);

	icon = new FlxSprite(infoBack.x, infoBack.y - 15).loadGraphic(Paths.image('menus/trophies/boxes/SECRET'));
	icon.scale.set(0.625, 0.625);
	icon.updateHitbox();
	add(icon);

	title = new FlxText();
	title.setFormat(Paths.font("Pixim.otf"), 34, FlxColor.WHITE, FlxTextAlign.LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	title.centerOnObject(icon);
	title.x = icon.x + icon.width;
	title.fieldWidth = infoBack.width - icon.width;
	title.text = 'No Achievement Selected.';
	title.updateHitbox();
	title.y = icon.y + 15;
	add(title);

	desc = new FlxText();
	desc.setFormat(Paths.font("newgrounds.otf"), 24, FlxColor.WHITE, FlxTextAlign.LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	desc.setPosition(infoBack.x + 15, icon.y + icon.height - 5);
	desc.text = 'Hint: Try playing the game.. you might get an achievement or two..';
	desc.fieldWidth = infoBack.width - 10;
	add(desc);

	rating = new FlxSprite().loadGraphic(Paths.image('menus/trophies/pico/pico0'));
	rating.scale.set(0.25, 0.25);
	rating.updateHitbox();
	rating.setPosition(infoBack.x + infoBack.width - rating.width - 10, desc.y - rating.height - 10);
	add(rating);

	final font = FlxBitmapFont.fromMonospace(Paths.image("menus/trophies/symbolgrid"), "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ%.-*", new FlxPoint(69, 80));

	friend = new FlxSprite(infoBack.x + 50, infoBack.y + 175).setFrames(Paths.getSparrowAtlas('menus/trophies/friends'));
	friend.animation.addByPrefix('idle', 'friend', 2, true);
	friend.animation.play('idle');
	friend.scale.set(0.375, 0.375);
	friend.updateHitbox();
	friend.centerOnObject(infoBack);
	friend.y = FlxG.height - friend.height + 25;
	add(friend);

	add(new FlxSprite(690, 70).loadGraphic(Paths.image('menus/trophies/achievementsinfo')));

	turboGroup = new TurboControlGroup();
	add(turboGroup);
	
	turboDown = TurboControl.fromControl('ui_down', 1/256);
	turboDown.initialDelay = 0.65;
	turboGroup.add(turboDown);
	
	turboUp = TurboControl.fromControl('ui_up', 1/256);
	turboUp.initialDelay = 0.65;
	turboGroup.add(turboUp);

	change(0);

	return ScriptConstants.CONTINUE_FUNC;
}

function checkAchievement(name:String)
{
	return PluginsManager.callPluginFunc('AchievementShit', 'hasAchievement', [name]);
}

var ity = 0;

function onUpdate(elapsed)
{
	if (inputs)
	{
		if (controls.BACK)
		{
			inputs = false;
			Paths.overrideMode = PathsTestMode.LOOSE;
			FlxG.sound.play(Paths.sound('cancelMenu-d'));
			FlxG.switchState(() -> new ScriptedState('MainMenuState-D'));
		}

		for (i in overlaps) 
		{
			if (i != null)
			{
				if (FlxG.mouse.overlaps(i) && i.visible == true)
				{
					if(FlxG.mouse.justPressed) change(i.ID - curSelected);

					PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [true]);
					break;
				}

				else PluginsManager.callPluginFunc('Utils', 'setMouseGraphic', [false]);
			}
		}

		ity += (FlxG.mouse.wheel * 25);

		if (turboUp.PRESSED) ity += 25 * (60 * elapsed);
		if (turboDown.PRESSED) ity -= 25 * (60 * elapsed);

		if (controls.UI_LEFT_P) hChange(-1);
		if (controls.UI_RIGHT_P) hChange(1); 
		if (controls.UI_UP_P && !turboUp.PRESSED) vChange(-1);
		if (controls.UI_DOWN_P && !turboDown.PRESSED) vChange(1);
	}


	ity = FlxMath.bound(ity, (45 * -(Math.floor(dataListLength / 5))), -22.5);

	trophyGrp.y = FlxMath.lerp(trophyGrp.y, ity, elapsed * 30);
	// trophyGrp.y = FlxMath.lerp(trophyGrp.y, FlxMath.bound(trophyGrp.y + (90 * FlxG.mouse.wheel), , -22.5), elapsed * 60);
	highlightGrp.y = trophyGrp.y + 22.5;
	rows.y = trophyGrp.y;
	header2.y = trophyGrp.y + 45;

	return ScriptConstants.CONTINUE_FUNC;
}

// change on horizontal axis
function hChange(amnt:Int = 0)
{
	final sanitized_cur = Math.floor(curSelected / 5);
	final sanitized_next = Math.floor((curSelected + amnt) / 5);

	if (sanitized_cur == sanitized_next) change(amnt);
	else if (sanitized_cur > sanitized_next) change(4);
	else if (sanitized_cur < sanitized_next) change(-4);
}

// change on vertical axis
function vChange(amnt:Int = 0)
{
	change(5 * amnt);
}

function change(changeAmnt:Int = 0)
{
	curSelected += changeAmnt;
	if (curSelected > dataListLength - 1) curSelected = 0;
	if (curSelected < 0) curSelected = dataListLength - 1;

	FlxG.sound.play(Paths.sound('scrollMenu-d'));

	// trace('curSelected: $curSelected');

	for (trophy in trophyGrp.members)
	{
		if (trophy.ID == curSelected)
		{
			final data = dataList[trophy.ID];
			final unlocked = checkAchievement(data.name);

			var tT = data.name;

			if (unlocked)
			{
				icon.loadGraphic(Paths.image('menus/trophies/boxes/${data.file}'));

				while (tT.contains("'")) tT = tT.replace("'", "");
			}
			else
			{
				icon.loadGraphic(Paths.image('menus/trophies/boxes/SECRET'));

				var s = [];

				for (i in 0...data.name.length)
				{
					final char = data.name.charAt(i);

					if (char != ' ') s.push('?');
					else s.push(' ');
				}

				tT = s.join();
			}

			rating.loadGraphic(Paths.image('menus/trophies/pico/pico${data.rating}'));
			desc.text = (data.secret && !unlocked) ? 'It\'s a secret. Find it out yourself buddy! Shouldn\'t be too hard ;)${FlxG.random.bool(10) ? ' also fuck you' : ''}' : data.desc;

			title.text = tT;
			title.updateHitbox();
			title.y = icon.y + 15;

			highlightGrp.members[trophy.ID].alpha = 0.4;
		}
		else
		{
			highlightGrp.members[trophy.ID].alpha = 0.001;
		}
	}
}

function onDestroy()
{
	Paths.overrideMode = null;
}