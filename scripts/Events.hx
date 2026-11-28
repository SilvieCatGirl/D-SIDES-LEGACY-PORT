import funkin.utils.CoolUtil;

import funkin.Mods;
if (Mods.currentModDirectory != modFolder) return;

var mid = false;
var tweenCamZoomTwn:FlxTween;

function onEvent(eventName, value1, value2) {
	switch (eventName) {
		case 'Angle':
			FlxTween.cancelTweensOf(camGame);

			var poop = value1.split(',');
			var angle = Std.parseFloat(poop[0]);
			var time = Std.parseFloat(poop[1]);

			var ease = poop.length <= 2 ? FlxEase.quartInOut : CoolUtil.getEaseFromString(poop[2]);

			FlxTween.tween(camGame, {scrollAngle: angle}, time, {ease: ease});

		case 'Middle Camera':
			switch (value1.toLowerCase()) {
				case 'on': mid = true;
				case 'off': mid = false;
				default: mid = !mid;
			}
			var shit = value2.split(',');
			if (shit.length < 2) {
				for (i in shit.length...2)
					shit.push('0');
			}
			midCamera(shit);
		case 'tweenCamZoom':
			// camZooming = true;
			if (tweenCamZoomTwn != null)
				tweenCamZoomTwn.cancel();

			var intendedZoom = value1.split(',');

			tweenCamZoomTwn = FlxTween.tween(game, {defaultCamZoom: Std.parseFloat(intendedZoom[0])}, Std.parseFloat(intendedZoom[1]), {
				ease: CoolUtil.getEaseFromString(value2),
				onUpdate: function(f:FlxTween) {
					defaultCamZoom = FlxG.camera.zoom;
				}
			});
		case 'CamPosTween':
			var v1 = value1.split(',');
			var v2 = value2.split(',');

			var x = v1[0];
			var y = v1[1];

			var duration = v2[0];
			var ease = CoolUtil.getEaseFromString(v2[1]);

			tweenCamPos(x, y, duration, ease);
		case 'Lock On Camera':
			var pos:Dynamic;

			if (value1 != '') {
				var pos_array:Array<Dynamic> = value1.split(', ');
				pos = FlxPoint.get(pos_array[0], pos_array[1]);

				camFollow.setPosition(pos.x, pos.y);
				FlxG.camera.snapToTarget();

				if (value2 != '') {
					defaultCamZoom = Std.parseFloat(value2);
					FlxG.camera.zoom = defaultCamZoom;
				}
				isCameraOnForcedPos = true;
			} else {
				isCameraOnForcedPos = false;
				defaultCamZoom = stage.stageData.defaultZoom;
				moveCameraSection();
			}
	}
}

var zoom = PlayState.SONG.song.toLowerCase() == 'boom bash' ? 0.525 : stage.stageData.defaultZoom;
function midCamera(add:Array<Float>) {
	if (mid) {
		var pos = cameraCalc(add);

		camFollow.setPosition(pos.x, pos.y);
		defaultCamZoom = zoom;
		isCameraOnForcedPos = true;
	} else {
		isCameraOnForcedPos = false;
		defaultCamZoom = stage.stageData.defaultZoom;
		moveCameraSection();
	}
}

function tweenCamPos(x, y, duration, ease) {
	game.isCameraOnForcedPos = true;
	FlxTween.tween(game.camFollow, {"x": x}, duration, {ease: ease});
	FlxTween.tween(game.camFollow, {"y": y}, duration, {ease: ease});
}

function cameraCalc(add:Array<Float>):FlxPoint {
	var dadPos = getCharacterCameraPos(dad);
	dadPos.x += opponentCameraOffset[0];
	dadPos.y += opponentCameraOffset[1];

	var bfPos = getCharacterCameraPos(boyfriend);
	bfPos.x += boyfriendCameraOffset[0];
	bfPos.y += boyfriendCameraOffset[1];

	final firstX = dadPos.x > bfPos.x ? dadPos.x : bfPos.x;
	final secondX = dadPos.x < bfPos.x ? dadPos.x : bfPos.x;
	final firstY = dadPos.y > bfPos.y ? dadPos.y : bfPos.y;
	final secondY = dadPos.y < bfPos.y ? dadPos.y : bfPos.y;

	final _X = ((firstX + secondX) / 2) /* + Std.parseFloat(add[0])*/;
	final _Y = ((firstY + secondY) / 2) /* + Std.parseFloat(add[1])*/;
	return FlxPoint.get(_X, _Y);
}
