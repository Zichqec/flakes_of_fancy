//———————————————————— Pure functions ————————————————————

//Equivalent to YAYA ASEARCH (except it's just a yes or no, not a position finder)
//there must be a better way... but i'm head empty......
//TODO I'm not using this anymore, I think
function InArray(key, array)
{
	for (local i = 0; i < array.length; i++)
	{
		if (key == array[i]) return true;
	}
	return false;
}

function abs(num)
{
	if (num < 0) num *= -1;
	return num;
}

function FormatLinks(links)
{
	local output = "";
	for (local i = 0; i < links.length; i++)
	{
		output += links[i].label;
		output += (1).ToAscii();
		output += links[i].url;
		output += (2).ToAscii();
	}
	return output;
}


//———————————————————— Formatting shortcuts (fixed output, mostly) ————————————————————
function ColorAnchorAsChoice
{
	return "\f[anchor.font.color,default.cursor]\f[anchor.visited.font.color,default.cursor]";
}

function UnColorAnchorAsChoice
{
	return "\f[anchor.font.color,default]\f[anchor.visited.font.color,default]";
}

function SnowAmounts
{
	return [
		{label: "None", amount: 0},
		{label: "Light", amount: 1},
		{label: "Medium", amount: 3},
		{label: "Heavy", amount: 5},
		{label: "Blizzard", amount: 7},
	];
}

function Choices
{
	return "\![__CHOICES__]";
}

function Chain
{
	TalkLatch = true;
	ResetBalloonTimeout(); //TODO test this -- not working... hm
	return "\p[{LastScope}]";
}

function ResetBalloonTimeout
{
	TalkLatch = true;
}


//———————————————————— Helper shortcuts (variable output, for checks) ————————————————————
//Don't forget the ()!!!!!!
function BalloonIsOpen
{
	local status = Shiori.Headers.Status.ToString();
	if (status.Contains("balloon")) return 1;
	return 0;
}

function SnowmanScopes
{
	local scopes = [];
	for (local i = 400; i < 500; i++)
	{
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] != -1)
		{
			scopes.Add("{i}");
		}
	}
	return scopes;
}

function SnowballScopes
{
	local scopes = [];
	for (local i = 300; i < 400; i++)
	{
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] != -1)
		{
			scopes.Add("{i}");
		}
	}
	return scopes;
}

function SnowdriftScopes
{
	local scopes = [];
	for (local i = 200; i < 300; i++)
	{
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] != -1)
		{
			scopes.Add("{i}");
		}
	}
	return scopes;
}


//———————————————————— Notify (information saved for later use) ————————————————————
function OnNotifyShellInfo
{
	CurrentShell = Shiori.Reference[0];
}


/*

This... is tougher than expected to optimize.
Dressups seem to only be notified if the character they are for is actually visible (makes sense I guess...)
So...
we know the following are true:
- Items will always appear from the smallest number first (flakes start at 100, drifts start at 200, etc) and go upward from there
- All items SHOULD have the same dressups. I will list that as a requirement in the shell documentation.
Therefore, the first item should have all the necessary dressups and no others need to be checked.

That means we can just check if we have got the list of variants, and if not, see if the variants appear in this go around
Honestly, the modulo 100 operation is a great way to do this quickly, still... no need to check all the in-between numbers

We DO NOT NEED to get the current variant, therefore all of the snowflake spawns can be switched to bind-noevent... except that we do need that first one.
I could just add a check if it spawns scope 100...? I don't love it but it shouldn't be that cumbersome I think...
Either that or I add a check for the length of snowflake variants. Which... I also don't love.

The only thing that absolutely needs to run checks every time is the snowdrifts. Those need to track their height each time they change, so we need to know what height they are all at, so it makes sense to grab every time.
I'm probably not fussed about the snowballs and snowmen because you make those yourself, so they're no big deal.

I sort of wonder if OnDressupChanged would be better for tracking drift height. Breaking this into two events would alleviate the script step concerns....... but, it would be easy to lose track of the current state. That's why I prefer this one.

Hmmm...
if any of the variants lists are empty
	If character % 100 is 0...
		check if it's a variant dressup
			check if this dressup has been captured, if not then add it (do we need to do that initial check? one wonders... I feel safer with it, but)

No need to run that loop at all if the variant lists are all full, right? That saves a lot of steps.
Hey wait... OnDressupChange occurs before this event. Could I just make that one check if a character % 100 was changed and set a latch...??????? And also check if a drift was changed and set a latch. Oh dang. That would help a ton to move the logic into that event.
I mean, if Aosora had a *loop limit* rather than a *script step limit* I wouldn't bother, but I'm working with what I've got...

But yeah like, if what I need to know is whether one of those characters is present in this list, then why parse the whole list to check when I could just check one thing directly, right...? Makes sense...
The drifts are pretty optimized as is, but it couldn't hurt to check them that way as well? Mmmm... eh.

Would that get around me wanting to run bind-noevent? Mmm....... not especially. Although, I mean... well. Like. Eh. With the case of the snowflakes I just don't want it sending all those SHIORI events. That's a lot of effort even if I do not process them.

Is it less cumbersome if I set a latch... I do not know. I wish I knew. I mean a bool has to be somewhat lighter to check than getting the array length, right...??? Maybe I should do it anyway...

I could actually skip the character % 100 check if I'm doing this 2 step method...?

That would ease up things on the snow spawn side... just check the bool, if it says it needs the event then send the event
It should always be on 100 regardless, but

Ok ok ok lets do this then

*/
//Occurs BEFORE OnNotifyDressupInfo (thank god lol)
/*
Reference0
    The character ID of the dressup target.
Reference1
    The part name.
Reference2
    1 when valid, 0 when invalid.
Reference3
    The part's category name.
Reference4
    "script" if executed by a script, "user" if executed from the menu. [2.5.90~]
*/
function OnDressupChanged
{
	//Setting these when Aosora loads instead, but leaving this here for reference
	//SnowFlakeVariantCheck = -1;
	//SnowDriftVariantCheck = -1;
	//SnowBallVariantCheck = -1;
	//SnowManVariantCheck = -1;
	
	//Snowflakes are special since we want to use bind-noevent for them when possible
	if (SnowFlakeVariants.length == 0)
	{
		SnowFlakeVariantLatch = true;
		if (Shiori.Reference[0] >= 100 && Shiori.Reference[0] < 200) SnowFlakeVariantCheck = Shiori.Reference[0];
	}
	else SnowFlakeVariantLatch = false;
	
	if (SnowDriftVariants.length == 0)
	{
		if (Shiori.Reference[0] >= 200 && Shiori.Reference[0] < 300) SnowDriftVariantCheck = Shiori.Reference[0];
	}
	if (SnowBallVariants.length == 0)
	{
		if (Shiori.Reference[0] >= 300 && Shiori.Reference[0] < 400) SnowBallVariantCheck = Shiori.Reference[0];
	}
	if (SnowManVariants.length == 0)
	{
		if (Shiori.Reference[0] >= 400 && Shiori.Reference[0] < 500) SnowManVariantCheck = Shiori.Reference[0];
	}
}

//[character ID, category name, part name, option, on-1/off-0, thumbnail path]
function OnNotifyDressupInfo
{
	//Check if we need to gather any of the variants at all, skip all of this processing if not
	//The lowest of these checks is 100, so I can get away with doing it like this instead of a bunch of OR checks
	if (SnowFlakeVariantCheck + SnowDriftVariantCheck + SnowBallVariantCheck + SnowManVariantCheck > 0)
	{
		for (local i = 0; i < Shiori.Reference.length; i++)
		{
			local dressup = Shiori.Reference[i].Split((1).ToAscii());
			
			//Doing the checks up top means we only do 4 checks per loop instead of 8...
			if (dressup[0] == SnowFlakeVariantCheck || dressup[0] == SnowDriftVariantCheck || dressup[0] == SnowBallVariantCheck || dressup[0] == SnowManVariantCheck)
			{
				//TODO i should uhm. make these names consistent and not have spaces... need to do that on the shell side
				if (dressup[1] == "Snowflake variant") SnowFlakeVariants.Add(dressup[2]);
				else if (dressup[1] == "Snow drift variant") SnowDriftVariants.Add(dressup[2]);
				else if (dressup[1] == "Snow ball variant") SnowBallVariants.Add(dressup[2]);
				else if (dressup[1] == "Snowman variant") SnowManVariants.Add(dressup[2]);
			}
		}
		
		SnowFlakeVariantCheck = -1;
		SnowDriftVariantCheck = -1;
		SnowBallVariantCheck = -1;
		SnowManVariantCheck = -1;
	}
	
	//Get snow drift height
	//If this and the above both run when there's a lot, that's the closest this will get to the step count limit... but hopefully it'll be okay???
	for (local i = 0; i < Shiori.Reference.length; i++)
	{
		local dressup = Shiori.Reference[i].Split((1).ToAscii());
		
		SnowDriftHeight = {};
		
		//I'm less concerned about the number of snowballs and snowmen, since those are made manually
		//Therefore, the first check broadly cuts away snowflakes and nothing else, and if it passes that, then cut away non-drifts and any non-active dressups
		if (dressup[0] >= 200)
		{
			if (dressup[0] < 300 && dressup[4] == 1)
			{
				//If this is the stage dressup, save the character ID and stage number
				if (dressup[1] == "Snow drift stage") SnowDriftHeight["{dressup[0]}"] = dressup[2].ToNumber();
			}
		}
	}
}

function OnDisplayChangeEx
{
	Monitor.Clear();
	
	//First reference we can ignore since it's not display data
	for (local i = 1; i < Shiori.Reference.length; i++)
	{
		local info = Shiori.Reference[i].Split(",");
		local left = info[0].ToNumber();
		local right = info[2].ToNumber();
		
		local width = abs(abs(right) - abs(left));
		Monitor.Add({left: left, right: right, width: width});
	}
}

function OnSurfaceChange
{
	local ref = Shiori.Reference[2].Split(",");
	Surfaces["{ref[0]}"] = ref[1].ToNumber();
}