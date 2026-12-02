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
			FlxG.sound.play(Paths.sound('confirmMenu'));
			FlxG.switchState(() -> new ScriptedState('AchievementsState'));
		}
	}
}

function unlockAchievement(achievement)
{
	FlxG.save.data.d_achievements.set(achievement, true);
	FlxG.save.flush();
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

function makeCard(name:String, special:Bool = false, doTweenOut:Bool = true)
{
	FlxG.sound.play(Paths.sound("achievement"), 0.6);

	var grp = new FlxSpriteGroup();
	grp.camera = CameraUtil.lastCamera;

	var box = new FlxSprite().loadGraphic(Paths.image('UI/Dachievment${special ? 2 : 1}'));
	box.setScale(0.625, 0.625);
	grp.add(box);

	final data = getSpecData(name);

	var icon = new FlxSprite(7, special ? 5 : 0).loadGraphic(Paths.image('menus/trophies/boxes/${data.file}'));
	icon.setScale(0.55, 0.55);
	grp.add(icon);

	var rating = new FlxSprite().loadGraphic(Paths.image('menus/trophies/pico/pico${data.rating}'));
	rating.setScale(0.225, 0.225);
	rating.setPosition(box.width - rating.width * 2, box.height - rating.height - 5);
	grp.add(rating);

	var txtName = new FlxText();
	txtName.setFormat(Paths.font("tomo.otf"), (name.contains("how to read") ? 22 : 30), FlxColor.WHITE, FlxTextAlign.LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	txtName.camera = CameraUtil.lastCamera;
	txtName.text = '"$name"';
	txtName.setPosition(icon.x + icon.width + 5, box.y + 45);
	txtName.fieldWidth = box.width - icon.width - 60;
	txtName.updateHitbox();
	grp.add(txtName);

	var txtDesc = new FlxText();
	txtDesc.setFormat(Paths.font("tomo.otf"), 18, FlxColor.WHITE, FlxTextAlign.LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	txtDesc.camera = CameraUtil.lastCamera;
	txtDesc.text = data.desc;
	txtDesc.setPosition(txtName.x + 5, txtName.y + txtDesc.height + 5);
	txtDesc.fieldWidth = txtName.fieldWidth;
	grp.add(txtDesc);

	grp.y = FlxG.height;
	FlxTween.tween(grp, {y: FlxG.height - box.height + 5}, 0.9, {ease: FlxEase.quartOut});

	if (doTweenOut) FlxTween.tween(grp, {y: FlxG.height}, 1.1, {ease: FlxEase.quartIn, startDelay: 1.5});

	unlockAchievement(name);
	return grp;
}