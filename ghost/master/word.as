function afork
{
	return Random.Select([
		"a fork",
		"a rock",
		"a lightbulb",
		"a straw",
		"a squirrel",
		"an evil acorn waiting for me to lower my guard before it erupts into an enormous tree in seconds",
		"an icicle",
		"a knife",
		"a snowball",
		"a candle",
		"cotton",
		"candy",
		"sand",
		"a hotdog",
		"an egg",
		"a worm",
		"a fish",
		"a snowglobe",
		"a pinecone",
		"a bunch of tiny snowbricks",
		"a snail",
		"bones",
		"a crisp $20",
		"a twig",
		"a colony of snow-ants",
	]);
}

function asnowburger
{
	return Random.Select([
		"a snowburger",
		"snowflakes and milk",
		"canned soup",
		"snac 'n sneese",
	]);
}

function carrots
{
	return Random.Select([
		"carrots",
		"apples",
		"cucumbers",
		"scarves",
		"bananas",
		"grapes",
		"trees",
		"shovels",
		"geese",
		"mittens",
		"lumps of coal",
		"icicles",
	]);
}

function cats
{
	return Random.Select([
		"cats",
		"snow",
		"sticks",
		"clouds",
		"worms",
		"ice cubes",
		"self-defense classes",
		"the loneliest whale in the world not actually being that lonely because it turns out all the other whales can hear it just fine",
		"soup",
		"the difference between rabbits and hares",
		"where does hair come from",
		"if that bush over there gets shaken really hard, would anything come out of it",
		"grass",
		"legless lizards",
		"how the mitochondria is the powerhouse of the cell ",
		"charcuterie boards",
		"pine trees",
		"hotdogs",
	]);
}

function fingersandtoes
{
	return Random.Select([
		"fingers and toes",
		"ears",
		"noses",
		"knees and elbows",
		"dandruff",
		"like... SO many thumbs",
	]);
}

// i will be extremely impressed if this one can be worked into multiple dialogues
function howmanyinahivemind
{
	return Random.Select([
		"Uhh... like 12, I guess.",
		"We'll find out when you make enough!",
		"2 because I'm already all-powerful, so someone just needs to bring the hivemind.",
	]);
}

function youvemadeahivemind
{
	return Random.Select([
		"Uhh... how many of us are here now?",
	]);
}

function notface
{
	return Random.Select([
		"leg",
		"arm",
		"belly button",
	]);
}

function snorange
{
	return Random.Select([
		"snorange",
		"snellow",
		"snreen",
		"snue",
		"snavy",
		"snurquoise",
		"sned",
		"snyan",
		"sniolet",
		"snagenta",
		"snauve",
		"snartreuse",
		"snaroon",
		"snown",
		"snurple",
		"snink",
		"snay",
		"snearl",
		"snarcoal",
		"snumber",
		"sneach",
		"snavender",
		"snaquamarine",
		"snthalo snue",
	]);
}

function social
{
	return Random.Select([
		"social",
		"economic",
		"environmental",
		"fine dining",
		"hygenic",
		"engineering",
		"medical",
	]);
}

function standing
{
	return Random.Select([
		"standing",
		"being a wintry scarecrow",
		"staying in one place for hours",
		"freezing",
		"camouflage",
	]);
}

function summer
{
	return Random.Select([
		"summer",
		"spring",
		"fall",
		"my first volcanic eruption",
		"a thunderstorm",
		"a solar eclipse",
	]);
}

function taller
{
	return Random.Select([
		"taller",
		"smaller",
		"more square",
		"angular",
		"a mobius strip",
		"crab shaped",
	]);
}

function thebeach
{
	return Random.Select([
		"the beach",
		"a shopping mall",
		"college",
	]);
}

function vegetable
{
	return Random.Select([
		"vegetable", 
		"fruit",
		"grain",
		"metal",
		"house pet",
		"natural disaster",
		"drink",
		"building material",
	]);
}

function thingsthatarecold
{
	return Random.Select([
		"Me",
		"Snow",
		"Ice",
		"Frost",
		"My knees",
		"My head",
		"My insides",
		"My fingers",
		"My toes",
		"Frozen fruit",
		"Snowflakes",
		"Making a snowman and then leaving it outside while you go in and drink hot chocolate",
		"Abandoning your snow children to the winter storm", //??????
		"The ocean",
		"Unused firewood",
		"Worms",
	]);
}

function howlresponse(type)
{
	local list;
	if (type == "pain")
	{
		list = [
			"I'M JUST A SNOWMAAAAAN!",
			"WINTER IS FLEETING, THE SUN IS ETERNAL!",
			"I HAVE FROSTBITE!",
			"I HAVE HYPOTHERMIA AND NOBODY IS HELPING!",
			"IT'S SO BRIGHT OUT BUT MY EYES CAN'T CLOSE!",
		];
	}
	else if (type == "sad")
	{
		list = [
			"MY EXISTENCE IS TEMPORARY!",
			"I WOULD OFFER A HUG BUT I CAN'T MOOOOOVE!",
			"I'LL NEVER OWN A HOUUUUUUUSE!",
			"TO BE MADE OF SNOW IS TO BE MADE OF FROZEN TEARS!",
			"I'M SO COLD MY TEARS FROZE!",
			"I MISS THE OTHER SNOWFLAKES IN THE CLOUD I CAME FROM!",
			"TAKE ME BACK, CLOUD MOTHER!",
			"I CAN'T GET A JOB!",
			"I'LL NEVER HAVE {adoctorappointment().ToUpper()}!",
		];
	}
	else if (type == "hopeful")
	{
		list = [
			"THE SUN IS COMING OUT, IT'S A NEW DAY!",
			"SPRING IS COMING!",
			"THE WEATHER IS GETTING WARMER!",
			"A THAW IS COMING SOON!",
			"WINTER WON'T LAST FOREVER!",
			"THE CLOUDS ARE CLEARING UP!",
		];
	}
	else if (type == "strange")
	{
		list = [
			"I HOPE YOU GET BETTER!",
			"IF AT FIRST YOU DON'T SUCCEED, PICK A BETTER {vegetable().ToUpper()}!",
			"I'M GOING TO START WRITING RESTAURANT REVIEWS!",
			"CARDBOARD IS PART OF A HEALTHY DIET!",
			"YOUR BODY IS MADE OF LIKE A MILLION BILLION HEXAGONS!",
			"I'M GOING TO BE AN ASTRONAUT!",
			"HAVE A GLITTERY DAY!",
			"IT'S A SPA DAY!",
			"I WISH I HAD MORE FINGERS!",
			"NUMBERS AREN'T REAL, THEY CAN'T HURT YOU!",
			"BEWARE THE WERESNOWMAN!", //i am aware of the irony...
			"SWIM PRACTICE WAS GREAT!",
			"HOW DO I MAKE MY VOICE BIG LIKE YOURS!",
			"GET OUT THE BOOMBOX AND LET'S SING!",
			"THAT CLOUD LOOKS LIKE {cloudlookslike().ToUpper()}!",
			"WHO ELSE IS HUNGRY FOR {asnowburger().ToUpper()}!",
		];
	}
	else if (type == "vulgar")
	{
		list = [
			"%$#*&%$*!!",
			"#$(*$#%!!",
			"*!&@#$!!",
			"*%$^&@$*@#!$!!",
			"$*&%($*%@!!",
			"%$*&( $*^!!",
			"$*%&^@!#$!!",
			"*&%($*%&%($#@$!!",
			"@#!@&^$!!",
		];
	}
	else if (type == "normal")
	{
		list = [
			"AWOOOOOO!",
			"AWOOWOOWOOOOO!",
			"AWOOOOOOOOOO!",
			"BARK BARK BARK!",
			"BAWOOOOO!",
			"AWOOOO!",
			"BAWOOOOOOOO!",
			"AWOOOOOOO!",
			"AWOOOOOOOOOO!",
		];
	}
	return Random.Select(list);
}

function cloudlookslike
{
	return Random.Select([
		"a snowball",
		"an ice cream cone",
		"me",
		"you",
		"a cloud",
		"it's full of snowmen-to-be",
		"a giant snowflake",
		"it's angry",
		"a fake",
		"a cake",
		"a carrot",
		"it's full of fuzzy-wuzzies and definitely not rain that would bring my existence to an agonizing end",
		"it's going to abandon us to face our fate in the sun",
		"it's hiding something",
	]);
}

function NeedlePoked
{
	return Random.Select([
		"Ow!",
		"Owie!",
		"My snowflakes!",
		"Aah!",
		"Eek!",
	]);
}

function adoctorappointment
{
	return Random.Select([
		"a doctor appointment",
		"a bestie that I've known for {Random.GetIndex(2,6)} years",
		"a pet",
		"a bank account",
		"an apartment",
		"my life together",
		"a birthday party",
		"my very own {mp3player}",
		"a freshly toasted s'more that I made myself",
	]);
}

function mp3player
{
	return Random.Select([
		"mp3 player",
		"candy store to manage",
		"baseball glove",
		"fishing rod",
		"carefully curated playlist",
		"library card",
	]);
}

function HiveExit
{
	return Random.Select([
		"Connection lost!",
		"Where did everyone go!?",
		"I'm alone again!",
		"Eek!",
		"Who turned the lights out!?",
		"Where is everyone!?",
		"Where am I!?",
		"Who are you!?",
		"What's going on!?",
		"Ahhhh!",
		"Is it over?",
		"Aw, I was just getting comfy!",
		"Aiiee!",
		"I scream, you scream, we all scream for--\w4 oh, is it over?",
		"Already?",
		"Phew, thank you!",
		"No!!",
		"My snow brethren!!",
		"You can't stop us forever!",
		"Just you wait, we'll be back!",
	]);
}