import funkin.objects.Bopper;
using StringTools;
import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;

var deathSubtitles:Map<Int,String> = [
1 => 'LUL'
2 => 'Get hacked idiot!'
3 => 'Man, there\'s nothing even good on your computer!'
4 => 'Get a chance!'
5 => 'There\'s no way you\'re dying on a song that\'s only \n2 minutes long. Unless you just want to hear my \nbeautiful voice.'
6 => 'Lameeeee...'
7 => 'Come on, you could at least try a little harder.'
8 => 'Aww, it was just getting good!'
9 => 'Little cold in here? Just me?'
10 => 'What a sucker. Oh and your girl is ugly too.'
];

final path = 'backgrounds/troubleshootin/firewall/';
final intro = true;

var chance:Float = 0;
var popupSpam:Bool = false;

var spamPopups = [];
var notSpamPopups = [];
var shader = newShader('sonic_trans');
shader.setFloat('percent', 1);
camGame.addShader(shader);

var poopFartShit:Bool = true;


function onLoad()
{
	var bg = new FlxSprite(160, 180).loadGraphic(Paths.image('backgrounds/troubleshootin/firewall/bg'));
	bg.scrollFactor.set(0.2, 0.2);
    bg.antialiasing = false;
	add(bg);

    screen = new Bopper().setFrames(Paths.getSparrowAtlas('${path}caution'));
    screen.addAnimByPrefix('hacking', 'caution', 24, true);
    screen.playAnim("hacking");
    screen.scrollFactor.set(0.19,0.19);
    screen.screenCenter();
    screen.x -= 56;
    screen.y -= 37;
    screen.antialiasing = false;
    add(screen);

    bgPlatforms = new FlxSprite(80,170);
    bgPlatforms.loadGraphic(Paths.image('${path}bg-platforms'));
    bgPlatforms.scrollFactor.set(0.4,0.4);
    bgPlatforms.antialiasing = false;
    add(bgPlatforms);

    gfPlatform = new FlxSprite();
    gfPlatform.loadGraphic(Paths.image('${path}platform-2'));
    gfPlatform.screenCenter();
    gfPlatform.antialiasing = false;
    gfPlatform.scrollFactor.set(0.75, 0.75);
    add(gfPlatform);

    dadPlatform = new FlxSprite();
    dadPlatform.loadGraphic(Paths.image('${path}platform-1'));
    dadPlatform.screenCenter();
    dadPlatform.antialiasing = false;
    add(dadPlatform);

    bfPlatform = new FlxSprite();
    bfPlatform.loadGraphic(Paths.image('${path}platform-1'));
    bfPlatform.screenCenter();
    bfPlatform.antialiasing = false;
    bfPlatform.flipX = true;
    add(bfPlatform);
}

function onCreatePost()
{
    initScript('data/scripts/achievements/Troubleshootin');
    initScript('data/scripts/pixel_hud');
	initScript('data/scripts/achievements/Misc');

    dad.onAnimationFinish.add((anim)->{
        if(anim == 'glitch') dad.visible = false;
    });

    modManager.queueFuncOnce(1614, ()->{
        dad.playAnim('glitch');
        dad.specialAnim = true;
        dad.canPlayAnimations = false;
    });

    if (intro)
    {
        // camGame.visible = false;
        camGame.scrollAngle = 22;
        camGame.zoom = 3;
        snapCamToPos(getCharacterCameraPos(dad).x + 80, getCharacterCameraPos(dad).y - 200, true);

        modManager.queueFuncOnce(32, ()->{
            isCameraOnForcedPos = false;
            defaultCamZoom = 2.6;
        });
    }
    gfGroup.scrollFactor.set(0.75, 0.75);
    FlxTween.tween(gfGroup, {y: gfGroup.y - 7}, 4, {ease: FlxEase.sineInOut, type: 4});
    FlxTween.tween(dadGroup, {y: dadGroup.y - 10}, 2, {ease: FlxEase.sineInOut, type: 4});
    FlxTween.tween(boyfriendGroup, {y: boyfriendGroup.y - 12}, 2.4, {ease: FlxEase.sineInOut, type: 4});
}

function onSongStart()
{
    if (intro)
    {
        camGame.visible = true;
        FlxTween.tween(camGame, {zoom: 2, scrollAngle: 0}, 1.2, {ease: FlxEase.quadOut});
        FlxTween.tween(camFollow, {y: getCharacterCameraPos(dad).y - 20}, 1.2, {ease: FlxEase.quadOut});
        FlxTween.num(1, 0, 0.4, {onComplete: ()->{camGame.removeShader(shader);}, onUpdate: (t)->{shader.setFloat('percent', t.value);}});
    }
}

function onUpdate()
{
    dadPlatform.setPosition(dadGroup.x - 100, dadGroup.y + 310);
    bfPlatform.setPosition(boyfriendGroup.x - 95, boyfriendGroup.y + 290);
    gfPlatform.setPosition(gfGroup.x - 27, gfGroup.y + 66);
}

function onBeatHit()
{
    switch(curBeat){
        case 40:
            chance = 5;
        case 104:
            chance = 10;
        case 168:
            chance = 15;
        case 216:
            popupSpam = true;
            chance = 30;
        case 232:
            killSpam();
            chance = 5;
        case 328:
            chance = 15;
        case 392:
            popupSpam = true;
            poopFartShit = false;
            chance = 100;    
        case 400:
            killSpam();
            chance = 0;

    }
    if(FlxG.random.bool(chance) && poopFartShit)
    {
        spawnPopUp();
    }

}

function onStepHit(){
    if(FlxG.random.bool(chance) && !poopFartShit && curStep % 2 == 0 && !ClientPrefs.lowQuality){
        spawnPopUp();
    }
}

function spawnPopUp(){ // thank you iceptual #myfavoriteghostcoder #icefordsides #icegroudonwouldbefirekyogreinthedsidesuniverse // HEY. //hethog for D sides // holy shit you guys are so annoying -cam
    if(!ClientPrefs.lowQuality)
    {
        var popup = new Bopper();
        popup.frames = Paths.getSparrowAtlas('backgrounds/troubleshootin/firewall/popups');

        popup.addAnimByPrefix('appear', 'Appear', 12, false);
        popup.addAnimByPrefix('variant', 'Variant' + Std.string(FlxG.random.int(1, 7)), 12, false);
        popup.onAnimationFinish.add((anim)->{
            if(anim.startsWith('appear'))
                popup.playAnim('variant', true);
        });

        popup.camera = camOther;
        popup.antialiasing = false;
        popup.scale.set(2, 2);
        popup.setPosition(FlxG.random.float(10, FlxG.width - popup.width), FlxG.random.float(10, FlxG.height - popup.height));
        popup.playAnim('appear');
        add(popup);
        if(!popupSpam) {
            notSpamPopups.push(popup);
            FlxTween.tween(popup, {y: popup.y + 10, alpha: 0}, 2, {startDelay: 5.0, ease: FlxEase.expoIn, onComplete:function(){
                popup.kill();
            }});
        } else 
            spamPopups.push(popup);
    }
}


function killSpam(){
    if(!ClientPrefs.lowQuality)
    {
        popupSpam = false;
        poopFartShit = true;
        for(thing in spamPopups){
            FlxTween.tween(thing, {y: thing.y + FlxG.random.float(6, 25), alpha: 0}, 2, {ease: FlxEase.expoOut});
        }
        for(thing in notSpamPopups){
            FlxTween.cancelTweensOf(thing);
            FlxTween.tween(thing, {y: thing.y + FlxG.random.float(6, 25), alpha: 0}, 2, {ease: FlxEase.expoOut});
        }        
    }
}


function deathAnimStart() {
	FlxTween.tween(FlxG.sound.music, {volume: 0.5}, 0.2);
	FlxTimer.wait(0.2, () -> {
        var randInt = FlxG.random.int(1, 10);
		gameovervoiceline = FlxG.sound.play(Paths.sound('gameoverlines/torrent/torrent_vox-' + randInt));
		gameovervoiceline.play();
		gameovervoiceline.onComplete = end_voiceline;

        subtitleTxt = new FlxText(-195, 440, 1280, 36, true); // y = 122
        subtitleTxt.setFormat(Paths.font("PressStart2P.ttf"), 8, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, 0xFFf16745, true);
        subtitleTxt.text = deathSubtitles[randInt];
        subtitleTxt.antialiasing = false;
        if(randInt == 5) subtitleTxt.size = 7;
        subtitleTxt.y = subtitleTxt.y - 10;
        subtitleTxt.alpha = 0.0001;
        FlxTween.tween(subtitleTxt, {y: 440, alpha: 1}, 1.25, {ease: FlxEase.expoOut});
        GameOverSubstate.instance.add(subtitleTxt);

	});
}

function end_voiceline() {
    FlxTween.cancelTweensOf(subtitleTxt);
    FlxTween.tween(subtitleTxt, {y: subtitleTxt.y - 10, alpha: 0}, 1.25, {ease: FlxEase.expoIn});
	FlxTween.tween(FlxG.sound.music, {volume: 1}, 0.2);
}