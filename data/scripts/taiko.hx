import flixel.math.FlxAngle;
import flixel.text.FlxText;
import funkin.input.InputEvent;
import haxe.Timer;

var SweatedNotes:FlxTypedGroup = new FlxTypedGroup();

function onLoad(){
    skipArrowStartTween = true;
}

function onCreatePost(){

    playHUD.remove(playHUD.iconP1);
    playHUD.remove(playHUD.iconP2);
    playHUD.remove(playHUD.timeBar);
    playHUD.remove(playHUD.timeTxt);
    playHUD.scoreTxt.size = 17;
    playHUD.scoreTxt.alignment = FlxTextAlign.LEFT;
    playHUD.scoreTxt.setPosition(804, 150);
    playHUD.healthBar.bg.setGraphicSize(417, 26);
    playHUD.healthBar.bg.setPosition(756, 173);



    for(i in 0...4)
        modManager.setValue('transform${i}Y', 111.5 * i, 0);
    modManager.setValue("localrotateZ", -FlxAngle.TO_RAD * 90, 0);
    modManager.setValue("reverse", (ClientPrefs.downScroll ? 1 : 0), 0);
    modManager.setValue('transformX', 150, 0);
    modManager.setValue('transformY', -517, 0);


    //modManager.setValue("receptorX", -160);
    modManager.setValue("receptor0X", -191);
    modManager.setValue("receptor1X", -180);
    modManager.setValue("receptor2X", -144);
    modManager.setValue("receptor3X", -135);

    modManager.setValue('transformZ', -0.2, 0);
    // modManager.setValue("sudden", 1, 1);
    // modManager.setValue("suddenOffset", 0.8, 1);

    modManager.setValue("opponentSwap", 1);
    modManager.setValue("alpha", 1, 1);
    getFieldFromID(1).underlayAlphaMult = 0;


    var bg = new FlxSprite(0, 0).loadGraphic(Paths.image('UI/game/taiko/taikoBd'));
    bg.cameras = [camHUD];

    insert(members.indexOf(playHUD), bg);

    var judgementLine = new FlxSprite(234, 0).loadGraphic(Paths.image('UI/game/taiko/judgementOutline'));
    judgementLine.cameras = [camHUD];
    judgementLine.alpha = 0.5;
    insert(members.indexOf(playHUD), judgementLine);

    insert(members.indexOf(playHUD), SweatedNotes);
}

function onUpdate(elapsed:Float)
{
    // trace(queueNotes[0].noteData);
}

function getDupe(noteData:Int):Int {
    switch(noteData) {
        case 0: return 3; 
        case 1: return 2; 
        case 2: return 1; 
        case 3: return 0; 
    }
}

// // this fucking sucks please dont laugh at me
// function checkDupe(a:Int, b:Int):Bool 
// {
//     if (a == 0)
//     {
//         if(b == 3 || b == 0) return true;
//     }
//     else if(a == 1)
//     {
//         if(b == 2 || b == 1) return true;
//     } 
//     else if (a == 2)
//     {
//         if (b == 1 || b == 2) return true;
//     } 
//     else if (a == 3)
//     {
//         if (b == 0 || b == 3) return true;
//     }
// }


// var can = true;
// function onInputPress(input)
// {
//     final nextData = queueNotes[0] != null ? queueNotes[0][2] : -1;

//     if (can)
//     {
//         can = false;
//         final data = getDupe(input.noteData);

//         game.onInputPress(new InputEvent(InputEvent.INPUT_PRESSED, false, true, data, input.device, input.inputID, input.timer));
//         can = true;
//     }
// }

var can = true;
function onInputRelease(input)
{
    if (can)
    {
        can = false;
        final data = getDupe(input.noteData);

        game.onInputRelease(new InputEvent(InputEvent.INPUT_RELEASED, false, true, data, input.device, input.inputID, input.timer));
        can = true;
    }
}


function onSpawnNotePost(note)
{
    if(note.lane == 1)
    {
        note.alpha = 0;

        final delay = note.isSustainNote ? 0.7 : 0.425;
        FlxTween.tween(note, {alpha: 1}, 0.2, {startDelay: delay, ease: FlxEase.circIn});
    }
}


function goodNoteHit(note){
    if (!note.isSustainNote)
    {
        var sweatedNote = new FlxSprite(0, 0);
        sweatedNote.frames = Paths.getSparrowAtlas('UI/game/taiko/taikoNotes');
        sweatedNote.animation.addByPrefix("left", "blueNote", 24, false);
        sweatedNote.animation.addByPrefix("down", "redNote", 24, false);
        sweatedNote.animation.addByPrefix("up", "redNote", 24, false);
        sweatedNote.animation.addByPrefix("right", "blueNote", 24, false);
        // sweatedNote.antialiasing = true;
        // sweatedNote.scale.set(0.8, 0.8);
        sweatedNote.centerOrigin();
        sweatedNote.alpha = 0.75;
        
        sweatedNote.setScale(0.8, 0.8);
        sweatedNote.setPosition(240, 50);
        

        sweatedNote.acceleration.x = 100;
        sweatedNote.velocity.x = -430;

        
        sweatedNote.acceleration.y = -1600;
        sweatedNote.velocity.y = 500;
        
        sweatedNote.cameras = [camHUD];
        
        switch (note.noteData)
        {
            case(0):
                sweatedNote.animation.play("left");
            case(1):
                sweatedNote.animation.play("down");
            case(2):
                sweatedNote.animation.play("up");
            case(3):
                sweatedNote.animation.play("right");
        }
        FlxTween.tween(sweatedNote, {alpha: 0}, 0.5, {ease: FlxEase.cubeIn, onComplete: function(shit:FlxTween){
                // remove(sweatedNote);
                sweatedNote.kill();
            }
        });
                
        SweatedNotes.add(sweatedNote);
    }
}

var can = true;
var lastPress = [-9999.0, -9999.0, -9999.0, -9999.0];
var SLAM_WINDOW = 50; // ms

function onInputPress(input)
{
    trace("press " + input.noteData + " | next: " + (queueNotes.length > 0 && queueNotes[0] != null ? queueNotes[0][2] : "none"));

    if (!can) return;

    final r = input.noteData;
    final dupe = getDupe(r);
    final now = Timer.stamp() * 1000;
    lastPress[r] = now;

    final next = (queueNotes.length > 0 && queueNotes[0] != null) ? queueNotes[0][2] : -1;
    if (next == -1) return;

    if (next == 2 || next == 3)
    {
        if (dupe == next) fire(dupe, input);
        return; // r == next: nothing extra; wrong color: ignore
    }

    if (r != next && r != getDupe(next)) return; // wrong color
    if (now - lastPress[dupe] > SLAM_WINDOW) return; // partner not pressed yet

    lastPress[r] = -9999;
    lastPress[dupe] = -9999;
    fire(next, input);
}

function fire(noteData:Int, input)
{
    can = false;
    game.onInputPress(new InputEvent(InputEvent.INPUT_PRESSED, false, true, noteData, input.device, input.inputID, input.timer));
    can = true;
}