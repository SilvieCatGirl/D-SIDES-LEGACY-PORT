import haxe.Json;
import funkin.FunkinAssets;
import flixel.text.FlxText;
import funkin.backend.Conductor;
import funkin.backend.plugins.ModPlugin;

typedef LyricData = {
	lyric:String,
	timestamp:Float,
	color:String
}

function loadJson() {
	var rawJson = FunkinAssets.getContent(Paths.modFolders(StringTools.replace('songs/${PlayState.SONG.song.toLowerCase()}/data/lyrics.json', ' ', '-')));
	var data = Json.parse(rawJson);

	return data;
}

// {"lyric": "", "timestamp": 0},
var json = loadJson();
var data:Array<LyricData> = [];
var textGrp:FlxSpriteGroup;
var og_y: Float;
var diddy_offset: Float;

var tweentime: Float = 0.15;

function onLoad() {
	data = json.stuff;
	var og_y = playHUD.healthBar.y + (ClientPrefs.downScroll ? 65 : -65);

	subtitlemark = new FlxSprite(0,0).makeGraphic(1, 1, FlxColor.BLACK);
	//subtitlemark.visible = false;
	subtitlemark.zIndex = 998;
	//subtitlemark.alpha = 0.5;
	subtitlemark.camera = camOther;
	add(subtitlemark);

	poop = new FlxText();
	poop.setFormat(Paths.font('Pixim.otf'), 32, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
	poop.borderSize = 2.5;
	poop.text = "";
	poop.screenCenter(FlxAxes.X);
	poop.antialiasing = true;
	poop.camera = camOther;
	add(poop);
	poop.zIndex = 99999;
	refreshZ(playHUD);


	for (i in 0...data.length) {
		var j = data[i];

			if(poop.text != ""){
					poop.y = og_y -10;
			}

			modManager.queueFuncOnce(j.timestamp, (s, s2) -> {

				if(j.skip == false || j.skip == null){

				FlxTween.tween(poop, {y: og_y+10}, tweentime*0.5, {ease: FlxEase.cubeIn});
				FlxTween.tween(poop, {alpha: 0}, tweentime*0.5, {ease: FlxEase.cubeIn, onComplete: function(twn:FlxTween){

				poop.text = StringTools.replace(j.lyric, '\'', '');
				poop.color = FlxColor.fromString(j.color);
				poop.screenCenter(FlxAxes.X);

				subtitlemark.scale.set(poop.width + 20, poop.height+5);
				subtitlemark.updateHitbox();
				subtitlemark.x = (FlxG.width/2) - subtitlemark.width / 2;

				if(poop.text != ""){
					poop.y = og_y -10;
					FlxTween.tween(poop, {y: og_y}, tweentime, {ease: FlxEase.cubeOut});
					FlxTween.tween(poop, {alpha: 1}, tweentime, {ease: FlxEase.cubeOut});
				}
				}});
			}
				else{

				poop.text = StringTools.replace(j.lyric, '\'', '');
				poop.color = FlxColor.fromString(j.color);
				poop.screenCenter(FlxAxes.X);

				subtitlemark.scale.set(poop.width + 20, poop.height+5);
				subtitlemark.updateHitbox();
				subtitlemark.x = (FlxG.width/2) - subtitlemark.width / 2;

				// poop.y = og_y;
				// poop.alpha = 1;

				}
		});	
	}

	switch(songName.toLowerCase()){
		case 'try harder':
			poop.font = Paths.font('Sonic Advanced 2.ttf');
			poop.size += 10;
			diddy_offset = 4;

		case 'execution':
			poop.font = Paths.font('nintendo-nes-font.ttf');
			poop.size -= 7;
			diddy_offset = -2;

		case 'accelerant':
			poop.font = Paths.font('impact.ttf');
			poop.size += 10;

			case 'too slow':
			poop.font = Paths.font('Sonic Advanced 2.ttf');
			poop.size += 10;
			diddy_offset = 4;

		case 'no take backs':
			poop.font = Paths.font('snes.ttf');
			poop.size -= 20;
	}
}

function onGameOver()
{
	if(subtitlemark != null) subtitlemark.visible = false;
	if(poop != null) poop.visible = false;
}

function onUpdate(){
	subtitlemark.y = (((poop.y)+(poop.height/2)) - (subtitlemark.height /2))+ diddy_offset;
	subtitlemark.alpha = poop.alpha *0.5;
}