import funkin.utils.CameraUtil;
import funkin.states.FreeplayState;
import funkin.game.shaders.GreenScreenShader;

var canInput = false;

function onLoad() {
	banner = new FlxSprite().loadGraphic(Paths.image("backgrounds/zanta/thumb"));
	banner.camera = CameraUtil.lastCamera;
	banner.scale.set(0.5, 0.5);
	banner.screenCenter();

	logo = new FlxSprite().loadGraphic(Paths.image('backgrounds/zanta/icon'));
	logo.camera = CameraUtil.lastCamera;
	logo.scale.set(0.5, 0.5);
	logo.screenCenter();

	banner.visible = logo.visible = false;

	buffer = new FunkinVideoSprite();
	buffer.onFormat(() -> {
		buffer.shader = new GreenScreenShader();
		buffer.camera = CameraUtil.lastCamera;
		buffer.setGraphicSize(1280, 720);
		buffer.updateHitbox();
		buffer.screenCenter();
		buffer.visible = false;
	});
	buffer.load(Paths.video("buffering"));
	buffer.tiedToGame = false;
	buffer.onEnd(() -> {
		isDead = canInput = true;

		banner.visible = true;
		logo.visible = true;

		FunkinSound.playMusic(Paths.music("gameOver"));
	});
	buffer.play();
	buffer.pause();
}

var can = true;

function onGameOver() {
	if (can) {
		final char = playerStrums.owner;

		char.stunned = true;
		PlayState.deathCounter++;

		paused = true;

		audio.stop();

		persistentUpdate = false;
		// persistentDraw = false;

		FlxTimer.globalManager.clear();
		FlxTween.globalManager.clear();

		openSubState(new GameOverSubstate(char));

		return ScriptConstants.STOP_FUNC;
	}
}

function onGameOverStart() {
	CameraUtil.lastCamera.bgColor = 0x0;

	Conductor.bpmChangeMap.resize(0);
	Conductor.bpm = 96;

	GameOverSubstate.instance.add(buffer);
	GameOverSubstate.instance.add(banner);
	GameOverSubstate.instance.add(logo);

	buffer.play();
	FlxTimer.wait(0.1, () -> {
		buffer.visible = true;
	});

	return ScriptConstants.STOP_FUNC;
}

function onGameOverConfirm()
	return ScriptConstants.STOP_FUNC;

var controls = Controls.instance;

function onUpdate(e) {
	if (canInput) {
		if (controls.ACCEPT) {
			FlxTween.cancelTweensOf(logo);

			FlxG.sound.music.stop();
			FlxG.sound.play(Paths.music("gameOverEnd"));

			FlxTimer.wait(0.5, () -> {
				CameraUtil.lastCamera.fade(FlxColor.BLACK, 1.4);

				FlxTimer.wait(1.5, FlxG.resetState);
			});
		}

		if (controls.BACK) {
			FlxG.sound.music.stop();
			FunkinSound.playMusic(Paths.music("freakyMenu"), 0.7);

			FlxG.switchState(() -> {
				new FreeplayState();
			});
		}
	}
}

function onBeatHit() {
	if (canInput) {
		FlxTween.cancelTweensOf(logo);
		logo.scale.set(0.525, 0.525);

		FlxTween.tween(logo.scale, {x: 0.5, y: 0.5}, 0.2, {ease: FlxEase.circOut});
	}
}
