
function onLoad() {
	introSoundsSuffix = '-crunchin';
	countdownPrefix = 'backgrounds/crunchin/hud/countdown/';
	playHUD.ratingPrefix = 'backgrounds/crunchin/hud/ratings/';
    playHUD.comboPrefix = 'backgrounds/crunchin/hud/combo/';

	black_bg = new FlxSprite().makeGraphic(FlxG.width * 1.1, FlxG.height * 1.1, FlxColor.BLACK);
	black_bg.camera = camOther;
	black_bg.alpha = 0;
	add(black_bg);

	die = new FlxSprite().loadGraphic(Paths.image('backgrounds/crunchin/hud/crunchin_game_over' + (!getOption("Jumpscares") ? '_noscary' : '')));
	die.camera = camOther;
	die.scale.set(0.5, 0.5);
	die.updateHitbox();
	die.screenCenter();
	die.alpha = 0;
	add(die);

}

var can = true;
var fuck = false;

function onGameOver() {
	if (can) {
		FlxG.sound.playMusic(Paths.music('crunchin_epic_game_over_music'));
		camZooming = false;
		can = false;
		fuck = false;
		canPause = false;

		KillNotes();
		volumeMult = 0;

		camGame.visible = camHUD.visible = false;
		die.alpha = 1;
	}

	return ScriptConstants.STOP_FUNC;
}

function onUpdate(elapsed) {
	if (!can && !fuck) {
		if (FlxG.keys.justPressed.ENTER) {
			fuck = true;

			FlxG.sound.play(Paths.sound('crunchin/thankyou'), 0.5);
			FlxG.sound.music.fadeOut(2);
			camOther.fade(FlxColor.BLACK, 4);
			FlxTimer.wait(4.1, FlxG.resetState);
		}
	}
}