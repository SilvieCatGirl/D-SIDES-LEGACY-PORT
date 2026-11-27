import funkin.backend.plugins.ModPlugin;

var hasNormal:Bool = false;
var hasFC:Bool = false;

function onLoad()
{
    // hasNormal = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', ['You got what it takes!']);
    // hasFC = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', ['You\'ve HAD what it takes!']);
}

var list = [];
var accCheck = false;
var done = false;
function onEndSong()
{
    if(!done)
    {
        if(!hasNormal)
            list.push(['You got what it takes!', false]);

        if(!hasFC && songMisses == 0)
            list.push(['You\'ve HAD what it takes!', true]);
        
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

function onGameOverStart()
{
    if(!ModPlugin.instance.callOnPlugin('AchievementManager', 'get', ["...you\'re kidding"])){
        FlxTimer.wait(2.8,  ()->{
            var card = ModPlugin.instance.callOnPlugin('AchievementManager', 'makeCard', ["...you\'re kidding", false, true]);
            card.y = FlxG.height;
            GameOverSubstate.instance.add(card);
        });

    }
}

