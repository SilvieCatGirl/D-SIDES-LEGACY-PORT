using StringTools;
import funkin.objects.Bopper;
import funkin.game.shaders.GreenScreenShader;

var colorbro:String;
var oh : Float;

function onLoad()
{
	oh = FlxG.random.int(0, 1000);
	//trace(oh);

	defaultCamZoom = 0.2;
	camZooming = true;

	songStartCallback = () -> {
		new FlxTimer().start(15, (t:FlxTimer) -> {
			startCountdown();
		});
	}

	FlxTween.tween(game, {defaultCamZoom: 0.7}, 15, {ease: FlxEase.linear});

	jammer1 = new Bopper(0, 250).loadAtlas("backgrounds/jammer");
	jammer1.addAnimByPrefix('idle', 'jammer', 0, true);
	jammer1.playAnim('idle');
	jammer1.zIndex = -1;
	jammer1.animation.curAnim.curFrame = 0;
	add(jammer1);

	jammer2 = new Bopper(0, 248).loadAtlas("backgrounds/jammer");
	jammer2.addAnimByPrefix('idle', 'jammer', 0, true);
	jammer2.playAnim('idle');
	jammer2.zIndex = -1;
	jammer2.animation.curAnim.curFrame = 1;
	jammer2.blend = BlendMode.COLOR;
	add(jammer2);

	pingas = new FlxSprite(jammer1.x -40, jammer1.y - 5).makeGraphic(jammer1.width, jammer1.height, FlxColor.BLACK);
	pingas.zIndex = -2;
	add(pingas);

	pingas2 = new FlxSprite(jammer1.x -80, jammer1.y - 25).makeGraphic(jammer1.width*1.2, jammer1.height*1.06, FlxColor.WHITE);
	pingas2.zIndex = -3;
	add(pingas2);

	fade = new FlxSprite(-300, 0).makeGraphic(FlxG.width, FlxG.width, FlxColor.BLACK);
	fade.zIndex = 999;
	add(fade);

	FlxTween.tween(fade, {alpha: 0}, 15, {ease: FlxEase.cubeInOut});

	if(oh <= 10){

		nathan = new FunkinVideoSprite(-200,260);
		nathan.onFormat(() -> {
		nathan.setGraphicSize(nathan.width * 0.5);
		});
		nathan.load(Paths.video("nathan"), [FunkinVideoSprite.looping]);
		nathan.play();
		nathan.zIndex = 991;
		nathan.shader = new GreenScreenShader();
		add(nathan);
	}
}

function onCreatePost()
{
	for( i in [boyfriend,gf,dad]){
		i.visible = false;
	}

	isCameraOnForcedPos = true;
	camFollow.setPosition(jammer1.x+230, jammer1.y+200);
	FlxG.camera.snapToTarget();

	playHUD.healthBar.visible = playHUD.iconP1.visible = playHUD.iconP2.visible = playHUD.scoreTxt.visible = false;

	modManager.setValue("alpha", 0, 1);
	modManager.setValue("transformX", -320, 0);
	modManager.setValue("transformY", 2020, 1);

	boyfriend.onAnimationFrameChange.add((name,frame,index)->{
		switch(name)
		{
			case 'idle':
				jammer2.color = FlxColor.WHITE;
			default:
				jammer2.color = colorbro;
		}
	});
}

function goodNoteHit(note) {
	colorbro = note.rgbGraphics.r;
	//trace(colorbro);
}

function onBeatHit() {
	switch (game.curBeat) {
		case 128:
			jammer2.visible = false;
			jammer1.animation.curAnim.curFrame = 2;

			FlxTimer.wait(1, () -> {
			jammer2.visible = true;
			jammer1.animation.curAnim.curFrame = 0;
				
			});
	}
}