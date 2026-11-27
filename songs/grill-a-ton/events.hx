// function onLoad()
// {
//     black = new FlxSprite().makeGraphic(1280 * 2,720 * 2,FlxColor.BLACK);
//     black.scrollFactor.set(0,0);
//     black.screenCenter();
//     add(black);

//     camHUD.alpha = 0;
//     camGame.zoom = 1.1;
// }

// function onSongStart()
// {
//     snapCamToPos(getCharacterCameraPos(gf).x, getCharacterCameraPos(gf).y, true);

//     FlxTween.tween(camGame, {zoom: 0.65}, 2.3, {ease: FlxEase.quadOut});
//     FlxTween.tween(black, {alpha: 0}, 2.3);
//     FlxTween.tween(camHUD, {alpha: 1}, 2.3, {startDelay: 2});
//     FlxTween.tween(camFollow, {x: getCharacterCameraPos(dad).x, y: getCharacterCameraPos(dad).y}, 2.3, {onComplete: ()->{isCameraOnForcedPos = false;}});
// }