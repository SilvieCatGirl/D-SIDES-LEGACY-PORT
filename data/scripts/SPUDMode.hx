import animate.internal.Layer;

var poop;
var angleAdd = 0;
// var offsets = [0, 0];
var singOffsets = [
	"idle" => [80, -40, 5],
	"singLEFT" => [56, 15, 0],
	"singDOWN" => [45, 0, -28],
	"singUP" => [-10, 35, -18],
	"singRIGHT" => [80, -40, -18],
];

function onLoad() {
	offsets = [40, 10];
	angleAdd = 22;
	// offsets = [-5, 30];

	poop = new FlxSprite(40, -50).loadGraphic(Paths.image('menus/credits/icons/SPUD'));
	poop.angle = 0;
	// poop.flipX = true;
	poop.setScale(0.9, 0.9);

	var syms = [];
	var symbs = [];

	switch(boyfriend.curCharacter)
	{
		case 'mobian_bf':
			syms = ['BF/Parts/Head'];
			symbs = ['BF/Parts/eyes', 'BF/Parts/Nose'];

			angleAdd = 0;
			singOffsets["idle"] = [60, -40, 5];
			singOffsets["singUP"] = [80, -50, 0];
			singOffsets["singRIGHT"] = [80, -40, 22];
		case 'mobian_bf_COLD':
			syms = ['BF/Parts/Head'];
			symbs = ['BF/Parts/eyes', 'BF/Parts/Nose'];

			angleAdd = 0;
			singOffsets["idle"] = [60, -40, 5];
			singOffsets["singUP"] = [80, -50, 0];
			singOffsets["singRIGHT"] = [80, -40, 22];
		case 'bf-beach':
			syms = ['BFParts/bfboard'];
			symbs = [];
			
			poop.setScale(0.9, 1.8);
			angleAdd = 22.5;

			for(i in singOffsets.keys())
				singOffsets[i] = [35,0,0];
		case 'grunt_bf':
			syms = ['BF/Parts/Head}', 'BF/BF/Parts/Head}', 'BFdodgeHeads'];
			symbs = ['BF/Parts/Hair', 'BF/BF/Parts/Hair'];
			angleAdd = 10;
			poop.setScale(1.2,1.2);

			for(i in singOffsets.keys())
				singOffsets[i] = [0,-90,0];
		default:
			angleAdd = 0;

			syms = ['BFParts/bfheadnew', 'BFParts/bfbackjwardhead'];
			symbs = [
				'BFParts/bffacenew',
				'BFParts/bffacenew2',
				'BFParts/bfscaredface',
				'BFParts/bffaceup',
				'BFParts/bffaceright',
				'BFParts/bffaceleft',
				'BFParts/bffacelaugh',
				'BFParts/bffacehey',
				'BFParts/bffacedown',
				'BFParts/bffacedodgeleft',
				'BFParts/bfdodgerightface',
				'facedowndodge',
				'faceupdodge'
			];
	}

	for (i in syms) {
		var gay = boyfriend.animateAtlas.library.getSymbol(i);
		var layers = gay.timeline.layers;

		for(layer in layers)
		{
			layer.forEachFrame((frame) -> {
				for (i in frame.elements)
					i.visible = false;
			});
		
			var keyframe = layer.getFrameAtIndex(0);
			var el = new FlxSpriteElement(poop);
			keyframe.add(el);
		}
	}

	for (i in symbs) {
		var sym2 = i;
		var g = boyfriend.animateAtlas.library.getSymbol(sym2);
		for(i in g.timeline.layers)
			i.visible = false;
	}
}

function onUpdate(elapsed) {
	if (poop != null && boyfriend != null) {
		// poop.setPosition(singOffsets)
		final offsets = singOffsets[boyfriend.getAnimName()];
		if(offsets != null)	
		{
			poop.setPosition(offsets[0], offsets[1]);
			poop.angle = angleAdd + offsets[2];		
		}

		// switch (boyfriend.getAnimName()) {
		// 	case 'singLEFT':
		// 		poop.setPosition(16 + offsets[0], 5 + offsets[1]);
		// 	case 'singDOWN':
		// 		poop.angle = -28 + angleAdd;
		// 		poop.setPosition(30 + offsets[0], -25 + offsets[1]);
		// 	case 'sing_dodgeDOWN':
		// 		poop.angle = -28 + angleAdd;
		// 		poop.setPosition(30 + offsets[0], -25 + offsets[1]);
		// 	case 'singUP':
		// 		poop.angle = -18 + angleAdd;
		// 		poop.setPosition(-10 + offsets[0], 35 + offsets[1]);
		// 	default:
		// 		poop.angle = -18 + angleAdd;
		// 		poop.setPosition(40 + offsets[0], -50 + offsets[1]);
		// }
	}
}
