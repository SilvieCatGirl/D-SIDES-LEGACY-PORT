final yAdjust = -50;

var last = 0;
function onSpawnNoteSplash(splash) {
	final rand = FlxG.random.int(1, 3, [last]);
	last = rand;

	splash.playAnim('note0-$rand', true);
	splash.blend = BlendMode.SCREEN;
}

function onCreatePost()
{
    camGame.pixelPerfectRender = true;
    camHUD.pixelPerfectRender = true;

    // this is temporary
    playHUD.ratingPrefix = 'UI/game/pixel/ranks/';
    playHUD.comboPrefix = 'UI/game/pixel/combo/';

    playHUD.scoreTxt.size = 16;
    playHUD.scoreTxt.font = Paths.font('PressStart2P.ttf');

    playHUD.healthBar.bg.loadGraphic(Paths.image('UI/game/pixel/health'));
    playHUD.healthBar.bg.setScale(2.75,2.5);
    playHUD.healthBar.bg.antialiasing = false;
	playHUD.healthBar.setBGOffset(-25, -10);

    for(i in [dadGroup, boyfriendGroup])
    {
        for(spr in i.members)
            spr.camDisplacement = 5;
    }
}

function onPopUpScorePost(note, rating, ratingGraphic, ratingNumGrp)
{
    FlxTween.cancelTweensOf(ratingGraphic, ["scale.x", "scale.y"]);
    
    ratingGraphic.setScale(1,1);
    ratingGraphic.y += yAdjust/2;
    ratingGraphic.antialiasing = false;
    ratingGraphic.scale.set(1.1,1.1);
    FlxTween.tween(ratingGraphic.scale, {x: 1, y: 1}, 0.6, {ease: FlxEase.circOut});


    var daLoop = 0;
	for (numScore in playHUD.ratingNumGroup.members) {
        FlxTween.cancelTweensOf(numScore, ["scale.x", "scale.y"]);
		numScore.antialiasing = false;
		numScore.setScale(2, 2);
		numScore.y += yAdjust;
	}
}