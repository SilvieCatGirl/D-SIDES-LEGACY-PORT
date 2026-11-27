import flixel.math.FlxAngle;

function numericForInterval(start, end, interval, func) {
	var index = start;
	while (index < end) {
		func(index);
		index += interval;
	}
}

var c = 1;
var d = 1;

function snare(step) {
	c *= -1;

	modManager.queueSet(step, "drunk", 0.5 * c);
	modManager.queueEase(step, step + 4, "drunk", 0, "circOut");
	for (i in 0...2) {
		modManager.queueSet(step, "confusion" + i, d * 15 * c);
		modManager.queueEase(step, step + 4, "confusion" + i, 0, "circOut");
	}
	for (i in 2...4) {
		modManager.queueSet(step, "confusion" + i, d * -15 * c);
		modManager.queueEase(step, step + 4, "confusion" + i, 0, "circOut");
	}
	modManager.queueSet(step, "flip", 0.12 * c);
	modManager.queueEase(step, step + 4, "flip", 0, "circOut");
}

function onCreatePost() {
	if (ClientPrefs.modcharts) {
		modManager.setValue("beat", 0.58);
		numericForInterval(72, 470, 8, (step) -> {
			d *= -1;
			snare(step + 4);
		});

		modManager.queueSet(472, "beat", 0);
		modManager.queueEase(472, 473.5, "localrotateZ", 10 * FlxAngle.TO_RAD, 'circOut');
		modManager.queueEase(476, 477.5, "localrotateZ", -10 * FlxAngle.TO_RAD, 'circOut');

		modManager.queueEase(480, 486, "localrotateZ", 0, 'quintOut');

		modManager.queueSet(488, "beat", 0.58);
		numericForInterval(488, 580, 8, (step) -> {
			d *= -1;
			snare(step + 4);
		});

		modManager.queueEase(584, 586, "beat", 0, 'quadOut');
		modManager.queueEase(584, 586, "tipsy", 0.4, 'quadOut');

		modManager.queueEase(606, 608, "beat", 1.3, 'quintOut');
		modManager.queueEase(606, 608, "tipsy", 0, 'quintOut');

		modManager.queueEase(616, 620, "beat", 0.58, 'quintOut');
		numericForInterval(616, 744, 8, (step) -> {
			d *= -1;
			snare(step + 4);
		});
	}
}
