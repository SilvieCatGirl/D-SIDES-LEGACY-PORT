import funkin.backend.plugins.ModPlugin;

var hasNormal:Bool = false;
var hasFC:Bool = false;

var song = "soretro";
final normalAC = "Dude.. hes so..";
final FCAC = "Total Annihilation";

final curSong = Paths.sanitize(PlayState.SONG.song);

function onLoad()
{
    hasNormal = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', [normalAC]);
    hasFC = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', [FCAC]);
}

var list = [];
var accCheck = false;
var done = false;
function onEndSong()
{
    if (!done)
    {
        var give = true;

        if (!hasNormal)
        {
            if (!FlxG.save.data.completedSongs.contains(song)) give = false;

            if (give)
                list.push([normalAC, false]);
        }

        if (!hasFC && give)
        {
            give = songMisses == 0;

            final misses = FlxG.save.data.missTracker.get(song);
            if (misses != 0) give = false;

            if (give)
                list.push([FCAC, true]);
        }

        if(list.length > 0)
            accCheck = true;

        if(accCheck)
        {
            for(i in 0...list.length)
            {
                final data = list[i];

                FlxTimer.wait(2.8 * i, ()->{
                    var card = ModPlugin.instance.callOnPlugin('AchievementManager', 'makeCard', [data[0], data[1], true]);
                    card.y = FlxG.height;
                    add(card);
                });
            }

            FlxTimer.wait(2.8 * list.length, ()->{
                done = true;
                endSong();
            });

            return ScriptConstants.STOP_FUNC;
        }
    }
}