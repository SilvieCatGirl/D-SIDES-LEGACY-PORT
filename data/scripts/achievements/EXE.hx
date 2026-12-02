import funkin.backend.plugins.ModPlugin;

var hasNormal:Bool = false;
var hasFC:Bool = false;
var songs = ["try-harder", /*"no-rest",*/ "endless", "milk", "execution", "too-slow"]; // dumb fucks left no rest in this damn array
final normalAC = "My Childhood Nightmare";
final FCAC = "I'm ready for V8!";
final curSong = Paths.sanitize(PlayState.SONG.song);

function onLoad() {
	hasNormal = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', [normalAC]);
	hasFC = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', [FCAC]);
	songs[songs.indexOf(curSong)] = null;
}

var botplayCheck:Bool = false;

function onUpdate(e) {
	if (cpuControlled)
		botplayCheck = true;
}

var list = [];
var accCheck = false;
var done = false;

function onEndSong() {
	if (!done) {
		var give = true;

		if (!hasNormal) {
			for (song in songs) {
				if (song == null)
					continue;

				if (!FlxG.save.data.completedSongs.contains(song))
					give = false;
			}

			if (give)
				list.push([normalAC, false]);
		}

		if (!hasFC && give) {
			give = songMisses == 0;

			for (song in songs) {
				if (song == null)
					continue;

				final misses = FlxG.save.data.missTracker.get(song);
				if (misses != 0)
					give = false;
			}

			if (give)
				list.push([FCAC, true]);
		}

		if (list.length > 0 && !botplayCheck)
			accCheck = true;

		if (accCheck) {
			for (i in 0...list.length) {
				final data = list[i];

				FlxTimer.wait(2.8 * i, () -> {
					var card = ModPlugin.instance.callOnPlugin('AchievementManager', 'makeCard', [data[0], data[1], true]);
					card.y = FlxG.height;
					add(card);
				});
			}

			FlxTimer.wait(2.8 * list.length, () -> {
				done = true;
				endSong();
			});

			return ScriptConstants.STOP_FUNC;
		}
	}
}
