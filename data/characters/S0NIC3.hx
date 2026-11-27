
var frameloop: Float = 0;
var framebool: Bool = false;
var yeah:Float;

function onLoad(){
    hand = new FlxSprite(0, 0);
	hand.frames = Paths.getSparrowAtlas("characters/roots/S0NIC3");
	hand.animation.addByPrefix('idle', 'Hand', 0, true);
	hand.animation.play('idle');
    hand.alpha = 0;
    add(hand);

    hand.x = dadGroup.x+760;
    hand.y = dadGroup.y-95;
}

function onUpdate(){
    hand.animation.curAnim.curFrame = frameloop;
}

function onBeatHit()
{
    if(framebool == false){
        framebool = true;
        frameloop = 0;
    }
    else{
        framebool = false;
        frameloop = 1;
    }
}

function onStepHit()
{
	switch (curStep)
	{
        case 3648:
			FlxTween.tween(hand, {alpha: 1}, 2);
        case 4160:
			FlxTween.tween(hand, {alpha: 0}, 4);
    }
}
