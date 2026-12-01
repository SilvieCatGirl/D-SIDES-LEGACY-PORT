import funkin.Mods;

if (Mods.currentModDirectory != modFolder) return;

function onCreatePost()
{
		DSIDESBF = (boyfriend.getFlag('variants')?.dsides ?? null);
		DSIDESGF = (gf.getFlag('variants')?.dsides ?? null);

		if (DSIDESBF != null)
		{
			// changeCharacter(DSIDESBF, 0);
		}

		if (DSIDESGF != null)
		{
			changeCharacter(DSIDESGF, 2);
		}
}