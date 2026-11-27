import funkin.backend.plugins.ModPlugin;

var hasGum:Bool = false;
var hasDick:Bool = false;

function onLoad() {
	hasGum = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', ['Stimulate your Senses']);
	hasDick = ModPlugin.instance.callOnPlugin('AchievementManager', 'get', ['Eat a dick.']);
}

var count = 0;
var dick = 0;

function goodNoteHit(note) {
	if (note.noteType != 'Gum Note')
		return ScriptConstants.CONTINUE_FUNC;

	if (!hasGum) {
		count++;

		if (count >= 4) {
			hasGum = true;

			var card = ModPlugin.instance.callOnPlugin('AchievementManager', 'makeCard', ['Stimulate your Senses', false, true]);
			card.y = FlxG.height;
			add(card);
		}
	}

	if (!hasDick && curStep >= 1240 && curStep <= 1252) {
		dick++;

		if (dick >= 3) {
			hasDick = true;

			var card = ModPlugin.instance.callOnPlugin('AchievementManager', 'makeCard', ['Eat a dick.', false, true]);
			card.y = FlxG.height;
			add(card);
		}
	}
}
