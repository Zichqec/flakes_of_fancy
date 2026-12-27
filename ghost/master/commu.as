//——————————————— Communication event broadcast to other ghosts ———————————————
/*
OnFlakesOfFancyStateNotify

Sent at the following times to all open ghosts:

- When Flakes of Fancy boots or closes
- When another ghost is booted
- When another ghost changes
- At the top of every hour (approximate, the exact time of notification may vary)
- When the shell is changed
- When the snow rate is changed
- When a snowdrift spawns, becomes deeper, or is destroyed
- When a snowball is made or destroyed
- When a snowman is made or destroyed


References:

Reference0 - How much it's snowing. A number from 0-4, with 0 being no snowfall and 4 being maximum snowfall.
Reference1 - The name of the current shell.
Reference2 - How many snowdrifts are present.
Reference3 - How many snowballs are present.
Reference4 - How many snowmen are present.
Reference5 - The maximum depth of snowdrifts on the current shell. This is a count of the total number of snowdrift stages, and starts from 1. Shells with 1 stage have snowdrifts that are static. This number minus 1 is the number of the deepest snowdrifts. If this number is 0, there is an error with the shell, or the data has not been gathered yet.
Reference6 - How deep each snowdrift is. This is an array of integers, where 0 is the smallest amount of snow, and larger numbers indicate more and more snow. Only snowdrifts which currently exist will be listed here, and they are not listed in any particular order (i.e. you cannot tell based on the array position which scope the value corresponds to). Note that how deep snowdrifts can become depends on the shell. The master shell ranges from 0-2, but other shells may have higher amounts, up to 99.
*/

function OnSendStats
{
	ShellChangeStatsLatch = false;
	SendHourStatsLatch = false;
	
	local snowlevel = 0;
	local snowamounts = SnowAmounts();
	for (local i = 0; i < snowamounts.length; i++)
	{
		if (snowamounts[i].amount == Save.Data.SnowAmount) snowlevel = i;
	}
	
	local driftheights = "";
	local drifts = SnowdriftDepths();
	for (local i = 0; i < drifts.length; i++)
	{
		local p = drifts[i];
		
		if (drifts[i] != -1)
		{
			if (driftheights != "") driftheights += ",";
			driftheights += drifts[i];
		}
	}
	
	local shellname = CurrentShell.Replace('"','""');
	local output = "";
	output += KeepBalloonOpen();
	output += "\![notifyother,__SYSTEM_ALL_GHOST__,OnFlakesOfFancyStateNotify";
	output += `,{snowlevel}`;
	output += `,{Sanitize(shellname)}`;
	output += `,{SnowdriftScopes().length}`;
	output += `,{SnowballScopes().length}`;
	output += `,{SnowmanScopes().length}`;
	output += `,{Save.Data.SnowdriftStageCount}`;
	output += `,"{driftheights}"`;
	output += "]";
	return output;
}

//The above event is sent by more than the events listed below, but the ones listed here are exclusively used for the purposes of sending this event

//I don't know which i need to hit so i'm just gonna hit em all!!!!!!
function OnOtherGhostBooted, OnOtherGhostChanged, OnGhostCallComplete //OnGhostCalled ← I think this one is for if THIS ghost was called... which we don't want! oops...
{
	return "\![embed,OnSendStats]";
}

//function OnHourTimeSignal //← This is no good because it gets suppressed and we really don't want this to be delayed that long anyway
function OnMinuteChange
{
	if (Time.GetNowMinute() == 0) SendHourStatsLatch = true;
}

function OnClose
{
	return "\![embed,OnSendStats]";
}


//——————————————— Communication received from other ghosts ———————————————
//From KEEP FROZEN (sent specifically to this ghost)
function OnThingsThatAreCold
{
	local meltphase = Shiori.Reference[0].ToNumber();
	local needlepokes = Shiori.Reference[1].ToNumber();
	local refusals = Shiori.Reference[2].ToNumber();
	local allscopes = SnowmanScopes();
	
	local scopes = Pick12Snowmen();
	
	if (scopes.length > 0)
	{
		ResetBalloonTimeout();
		local bullet = "\f[name,calibri]•\f[name,default]";
		
		local responses = [];
		foreach (local scope in scopes)
		{
			local temp = "";
			if (needlepokes >= 1)
			{
				needlepokes--;
				temp = "Poking someone";
			}
			else if (refusals >= 1)
			{
				refusals--;
				temp = "You";
			}
			else temp = "{thingsthatarecold}";
			
			if (meltphase == 0 || PerfectHive()) temp = temp.ToUpper();
			if (meltphase < 2) temp += "!";
			
			responses.Add(temp);
		}
		
		if (Hivemind())
		{
			return "\_s[{PickAllSnowmen}]{bullet}{SnowFont} {responses[0]}\_s";
		}
		else
		{
			local output = "";
			foreach (local scope, i in scopes)
			{
				output += "\p[{scope}]{bullet} {responses[i]}\w8";
			}
			return output;
		}
	}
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
		"A hiveless mind",
		"Hail",
		"The fridge",
		"Air conditioning",
		"Blizzards",
		"My eyes",
		"My arms",
		"Snowstorms",
		"The day that snowkind finally rules over the world",
		"Canned corn",
		"Not having any snowfriends",
		"Beans",
		"Running out of snow before you finish your snowman",
		"Snowshoes",
		"Ice skating",
		"Sledding",
		"Skiing",
		"Snowboarding",
		"Frozen marshmallows",
		"Hotless cocoa",
		"Getting snowed out of a cloud",
		"Falling down hundreds of feet through the atmosphere",
		"Frozen pie",
		"Slush",
		"Making snow cones",
		"Sitting out all night without a jacket",
		"Losing your scarf",
		"Stick fingers without mittens",
		"Eating a whole can of soup alone and not saving any for your snowfriends",
		"Leaf stuck in your snowbody",
		"The bugs in your snowbrain",
	]);
}


//From LOBO
function OnLoboHowl
{
	local scopes = Pick12Snowmen();
	
	if (scopes.length > 0)
	{
		ResetBalloonTimeout();
		
		if (Hivemind())
		{
			return "\_s[{PickAllSnowmen}]{SnowFont}{howlresponse(Shiori.Reference[0])}\_s";
		}
		else
		{
			local output = "";
			
			foreach (local scope in scopes)
			{
				output += "\p[{scope}]{howlresponse(Shiori.Reference[0])}";
			}
			
			return output;
		}
	}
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
			"I DON'T KNOW WHERE I END AND THE GROUND BEGINS!",
			"MY TOES ARE SO COLD THEY'VE GONE NUUUUMB!",
			"WHO MADE ME!",
			"I'VE NEVER ACTUALLY TASTED SOOOOUP!",
			"NOBODY EVER SHARES SNACKS WITH MEEEE!",
			"I HAVE A BUG IN MY EAAAAR!",
			"NOBODY WANTS TO DANCE WITH MEEEEE!",
			"ALL MY TEETH ARE ICICLES!",
			"MY WHOLE LIFE HAS BEEN SPENT IN THE COOOOLD!",
			"I'M SURROUNDED BY SNOW BUT STILL FEEL ALOOOONE!",
			"I DON'T KNOW MY OWN NAAAME!",
			"I HAVE BRAINFREEEEEEZE!",
			"I DON'T HAVE ANY BOOONES!",
			"I THINK I HAVE A COOOOOLD!",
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
			"I WANT TO FALL WITH THE OTHER SNOWFLAKES AGAIN!",
			"I'M NOT MEANT FOR THE SEAAA!",
			"I TRIED TO DRINK HOT CHOCOLATE AND IT TURNED INTO COLD CHOCOLAAATE!",
			"ALL MY SOUP TURNS INTO POPSICLES!",
			"I CAN'T WALK TO THE WIG STOOORE!",
			"I WANTED TO BE {asurfer} WHEN I GREW UP AND NOW LOOK AT MEEEE!",
			"I MISS BEING IN THE SKYYYYY!",
			"MY FRIENDS HAVE WORMS AND I DOOOOON'T!",
			"I'LL NEVER HAVE HAAAAIR!",
			"I CAN'T GROW MY OWN FINGERNAILS!",
			"I WISH I HAD MORE SNOOOOW!",
			"I WISH I WAS {taller}!",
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
			"I GOT A PLANE TICKET TO THE EQUATOR!",
			"THE POOLS WILL BE OPEN SOON, WE CAN GO FOR A SWIM!",
			"I JUST BOUGHT A NEW HAIR DRYER!",
			"WE'VE GOT ALL THESE STICKS, WE CAN BUILD A CAMPFIRE AND SING SONGS!",
			"THE LAKE IS THAWING, WE CAN GO FISHING SOON!",
			"I WANNA JUMP ON A TRAMPOLINE!",
			"I'M GONNA TRY A HEATED BLANKET LATER!",
			"GUESS WHO GOT A SPACE HEATER! IT'S MEEE!!",
			"MY HOROSCOPE SAID I'LL HAVE WARM MUSHY FEELINGS LATEEER!",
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
			"SLIDING THROUGH A DRIVE-THRU, KNOCK KNOCK GIMMIE A BURGER!",
			"IT'S A GREAT DAY FOR CLOUD WATCHING!",
			"LET'S GO FOR A DRIVE IN THE CONVERTIBLE!",
			"DING DONG THE DING IS DONGED!",
			"LOOK OUT WORLD, I'M GONNA BE ON THE GREENSCREEN!",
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


//From Needle
function OnNeedlePokeEx
{
	local scopes = Shiori.Reference[0].Split(",");
	
	local output = "";
	foreach (local scope in scopes)
	{
		if (scope >= 400 && scope < 500)
		{
			Save.Data.NeedlePokes++;
			output += "\p[{scope}]{NeedlePoked}";
		}
	}
	if (output != "")
	{
		ResetBalloonTimeout();
		return output;
	}
}

function NeedlePoked
{
	return Random.Select([
		"Ow!",
		"Owie!",
		"My snowflakes!",
		"Aah!",
		"Eek!",
		"Yeowch!",
		"Bird attack!!",
		"Why I oughta!!",
		"Yikes!",
		"Needle in a snowstack!",
		"Leave my {eyes} alone!",
		"Ough all my snowblood is leaking out",
		"Hey!",
		"I'm under attack!",
		"Clouds curse you!",
		"Lightning!?",
		"Agony!",
		"Pain!",
		"Suffering!",
	]);
}