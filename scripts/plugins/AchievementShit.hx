import funkin.states.AwardsState;
import funkin.FunkinAssets;

var path = 'data/AchievementsList';

var hellYeahJigsaw;

function onStateSwitchPost()
{
	var game = FlxG.state;

	if (Std.isOfType(game, AwardsState))
	{
		hellYeahJigsaw = new FlxSprite(0, 0).loadGraphic(Paths.image('go', null, null, PathsTestMode.LOOSE));
		hellYeahJigsaw.scale.set(0.25, 0.25);
		hellYeahJigsaw.x = FlxG.width - 190;
		hellYeahJigsaw.y = -105;
		game.add(hellYeahJigsaw);
	}
}

function onUpdate()
{
	var game = FlxG.state;

	if (Std.isOfType(game, AwardsState))
	{
		if (hellYeahJigsaw == null) return;

		if (FlxG.mouse.overlaps(hellYeahJigsaw) && FlxG.mouse.justPressed && !game.lockMovement)
		{
			trace('it was clicked');
			game.lockMovement = true;
			Paths.overrideMode = PathsTestMode.LOOSE;
			FlxG.switchState(() -> new ScriptedState('AchievementsState'));
		}
	}
}

function unlockAchievement(achievement)
{
	if (!hasAchievement(achievement))
	{
		FlxG.save.data.d_achievements.set(achievement, true);
		FlxG.save.flush();
	}
}

function hasAchievement(achievement)
{
	final okay = FlxG.save.data.d_achievements.get(achievement) ?? false;

	return okay;
}

function achievementList()
{
	var _formatPath = Paths.getPath('$path.json5', null, PathsTestMode.LOOSE);

	var _funnyLost = FunkinAssets.parseJson5(FunkinAssets.getContent(_formatPath));

	var _achieveDataRetrieve = _funnyLost.dataList;

	return _achieveDataRetrieve;
}

function getSpecData(name)
{
	var _achieveData = achievementList();

	for (i in _achieveData)
	{
		if (i.name == name) return i;
		continue;
	}
	
	return {
		name: "Null achievement.",
		file: "SECRET",
		desc: "This achievement does not exist. Check spelling!",
		rating: 5
	};
}