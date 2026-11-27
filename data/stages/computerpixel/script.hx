import funkin.objects.Bopper;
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

final path = 'backgrounds/troubleshootin/subzero/';
final intro = true;

var shader = newShader('sonic_trans');
shader.setFloat('percent', 1);
camGame.addShader(shader);
// 
function onLoad()
{
	var bg = new FlxSprite(160, 180).loadGraphic(Paths.image('backgrounds/troubleshootin/subzero/bg'));
	bg.scrollFactor.set(0.2, 0.2);
    bg.antialiasing = false;
	add(bg);

    screen = new Bopper().setFrames(Paths.getSparrowAtlas('${path}torrent_hacked'));
    screen.addAnimByPrefix('hacking', 'Hacking In', 24, true);
    screen.addAnimByPrefix('loading', 'Loading Bar', 24, true);
    screen.addAnimByPrefix('laugh', 'Laugh Pop Up', 24, false);
    screen.addAnimByPrefix('torrent', 'Torrent', 24, true);
    screen.addAnimByPrefix('bf', 'BF_GF', 24, true);
    screen.playAnim("hacking");
    screen.scrollFactor.set(0.19,0.19);
    screen.screenCenter();
    screen.x -= 56;
    screen.y -= 57;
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

var automatedScreens = false;

function onCreatePost()
{
    initScript('data/scripts/achievements/Troubleshootin');
    initScript('data/scripts/pixel_hud');
	initScript('data/scripts/achievements/Misc');

    if (intro)
    {
        // camGame.visible = false;
        camGame.scrollAngle = 22;
        camGame.zoom = 3;
        snapCamToPos(getCharacterCameraPos(dad).x + 100, getCharacterCameraPos(dad).y - 200, true);

        modManager.queueFuncOnce(38, ()->{
            screen.playAnim('loading', true);
        });
        modManager.queueFuncOnce(56, ()->{
            screen.playAnim('laugh', true);
            isCameraOnForcedPos = false;
            defaultCamZoom = 2.6;
        });

        modManager.queueFuncOnce(64, ()->{
            automatedScreens = true;
        });
    }
    gfGroup.scrollFactor.set(0.75, 0.75);
    FlxTween.tween(gfGroup, {y: gfGroup.y - 7}, 4, {ease: FlxEase.sineInOut, type: 4});
    FlxTween.tween(dadGroup, {y: dadGroup.y - 10}, 2, {ease: FlxEase.sineInOut, type: 4});
    FlxTween.tween(boyfriendGroup, {y: boyfriendGroup.y - 12}, 2.4, {ease: FlxEase.sineInOut, type: 4});
}

function onSectionHit()
{
    if(automatedScreens)
    {
        screen.playAnim(PlayState.SONG.notes[curSection].mustHitSection ? 'bf' : 'torrent', true);
    }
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