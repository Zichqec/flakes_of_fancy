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
		//s... snac n sneese...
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
		"ME!",
		"0",
		"1",
		"2",
		"3",
	]);
}

function howlresponse(type)
{
	local list;
	if (type == "pain")
	{
		list = [
			"",
		];
	}
	else if (type == "sad")
	{
		list = [
			"",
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
			"",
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