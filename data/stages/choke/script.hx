using StringTools;

final pref = 'backgrounds/crunchin/choke/';

final heat = newShader('heat');
heat.setFloat('iTime', 0);

function onLoad() {
	var bg = new FlxSprite().loadGraphic(Paths.image('${pref}bg'));
	bg.scrollFactor.set(0.2, 0.2);
	bg.scale.set(1.3, 1.3);
	bg.screenCenter();
	add(bg);

	var fence = new FlxSprite(0, 250).loadGraphic(Paths.image('${pref}floor'));
	fence.scale.set(1.8, 1.8);
	add(fence);

	if(ClientPrefs.shaders)
	{
		bg.shader = heat;
		fence.shader = heat;
	}

	blackBG = new FlxSprite().makeGraphic(3000,3000,FlxColor.BLACK);
	blackBG.screenCenter();
	blackBG.scrollFactor.set();
	blackBG.alpha = 0.001;
	add(blackBG);

	grill = new FlxSprite().loadGraphic(Paths.image('characters/Crunchin/grill'));
	grill.scale.set(1.2,1.2);
	grill.setPosition(172,390);
	grill.zIndex = 999;
	dadGroup.add(grill);

	welldone = new FlxSprite().loadGraphic(Paths.image('characters/Crunchin/wellDone'));
	welldone.setPosition(350,80);
	welldone.alpha = 0.001;
	welldone.y -= 30;
	welldone.angle -= 4;
	dadGroup.add(welldone);

	var fg1 = new FlxSprite(-100, 540).loadGraphic(Paths.image('${pref}frontprops'));
	fg1.scrollFactor.set(1.4, 1.1);
	fg1.scale.set(1.5, 1.5);
	fg1.zIndex = 999;
	add(fg1);

	var fg2 = new FlxSprite(2000, 700).loadGraphic(Paths.image('${pref}frontprops2'));
	fg2.scrollFactor.set(1.2, 1.1);
	fg2.scale.set(1.25, 1.25);
	fg2.zIndex = 999;
	add(fg2);

	overlay = new FlxSprite().makeGraphic(1280/defaultCamZoom,720/defaultCamZoom,FlxColor.RED);
	overlay.screenCenter();
	overlay.scrollFactor.set();
	overlay.blend = BlendMode.COLORBURN;
	overlay.zIndex = 999;
	overlay.alpha = 0.001;
	add(overlay);

	panel_group = new FlxTypedGroup();
	add(panel_group);

	panel_1 = new FlxSprite().loadGraphic(Paths.image('${pref}intro/panel_1'));
	panel_1.ID = 1;
	panel_2 = new FlxSprite().loadGraphic(Paths.image('${pref}intro/panel_2'));
	panel_2.ID = 2;
	for(i in [panel_1, panel_2]){
		i.camera = camOther;
		i.setGraphicSize(1250);
		i.updateHitbox();
		i.screenCenter();
		i.angle = -5;
		i.x -= FlxG.width / 1.25;
		i.alpha = 0;
		panel_group.add(i);	
	}

	next_button = new FlxSprite().loadGraphic(Paths.image('${pref}intro/begin'));
	next_button.loadGraphic(Paths.image('${pref}intro/next'));
	next_button.camera = camOther;
	next_button.setGraphicSize(150);
	next_button.updateHitbox();
	next_button.setPosition(FlxG.width - next_button.width - 20, FlxG.height - next_button.height - 20);
	next_button.alpha = 0;
	add(next_button);

	hud_mouse = new FlxSprite().makeGraphic(2, 2, FlxColor.RED);
	hud_mouse.camera = camOther;
	hud_mouse.alpha = 0;
	add(hud_mouse);

	songStartCallback = intro_stuff;
}

var curPanel = -1;
var panel_count = 2;
var can_next_panel:Bool = false;

function intro_stuff(){
	FlxG.sound.playMusic(Paths.music('crunchin_comic'));
	camGame.visible = camHUD.visible = false;
	FlxTimer.wait(0.5, () -> {
		FlxG.mouse.visible = true;
		handle_panels();
	});
}

function onCreatePost()
{
	initScript('data/scripts/achievements/Misc');
	initScript('data/scripts/crunchin_hud');
	
	dad.onAnimationFinish.add((anim)->{
		if(anim == 'end') {
			dad.canDance = false;
			dad.playAnim('end-loop', true);

			camGame.fade(FlxColor.BLACK, 2);
		}
	});

	dad.onAnimationFrameChange.add((anim, frame)->{
		switch(anim){
			case 'end':
				switch(frame)
				{
					case 32:
						FlxTween.tween(welldone, {angle: 0, alpha: 1, y: welldone.y + 30}, 0.4, {ease: FlxEase.circOut});
					case 69:
						FlxTween.tween(welldone.scale, {x: 0.7, y: 0.65}, 1.3, {ease: FlxEase.quadIn});
						FlxTween.tween(welldone, {alpha: 0, angle: 8, y: welldone.y + 66}, 1.3, {ease: FlxEase.quadIn});
				}
		}
	});
}

var _e = 0;
var heatAmnt = 0;
function onUpdate(elapsed)
{
	hud_mouse.setPosition(FlxG.mouse.gameX, FlxG.mouse.gameY);
	if(can_next_panel){
		next_button.alpha = FlxMath.lerp(next_button.alpha, (click_button(next_button) ? 1 : 0.75), FlxMath.bound(0, 1, elapsed * 20));
		next_button.scale.set(FlxMath.lerp(next_button.scale.x, (click_button(next_button) ? 1.05 : 1), FlxMath.bound(0, 1, elapsed * 20)), next_button.scale.x);	

		if(click_button(next_button)){
			if(FlxG.mouse.justPressed){
				handle_panels();
			}
		}
	}

	_e += elapsed;
	heat.setFloat('iTime', _e);

	overlay.alpha = 0.6 * heatAmnt;
	blackBG.alpha = 0.15 * heatAmnt;
	if(ClientPrefs.shaders)
		heat.setFloat('force', 0.65 * heatAmnt);

	heatAmnt += (elapsed * 0.9) * (dad.getAnimName().contains('-alt') ? 1 : -1);
	heatAmnt = FlxMath.bound(heatAmnt, 0, 1.2);
}

function click_button(button:FlxSprite):Bool
{
	return (hud_mouse.x > button.x && (button.x + button.width) > hud_mouse.x) && (hud_mouse.y > button.y && (button.y + button.height) > hud_mouse.y);
}	

function handle_panels(){
	can_next_panel = false;
	FlxTween.tween(next_button, {alpha: 0}, 0.2);

	FlxG.sound.play(Paths.sound('crunchin/dialogue'), 1.3);
	curPanel += 1;
	var kill_this_panel:FlxSprite = panel_group.members[curPanel - 1];
	if(kill_this_panel != null) FlxTween.tween(kill_this_panel, {alpha: 0, y: 100, angle: 5}, 0.4, {ease: FlxEase.quadOut});

	var birth_this_panel:FlxSprite = panel_group.members[curPanel];
	if(birth_this_panel != null){
		birth_this_panel.alpha = 1;
		FlxTween.tween(birth_this_panel, {x: 15, angle: 0}, 1.2, {ease: FlxEase.backOut});
	}

	if(curPanel == panel_count){
		FlxG.sound.music.fadeOut(0.5);
		FlxTimer.wait(0.6, () -> {
			camGame.visible = camHUD.visible = true;
			camHUD.fade(FlxColor.BLACK, 1, true);
		});
		FlxG.mouse.visible = false;
		startCountdown();
	}
	else{
		FlxTimer.wait(3, () -> {
			if(curPanel + 1 == panel_count) next_button.loadGraphic(Paths.image('${pref}intro/begin'));
			can_next_panel = true;
		});
	}
}