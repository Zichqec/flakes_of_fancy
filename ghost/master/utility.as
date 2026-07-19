//———————————————————— Pure functions ————————————————————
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
	ResetBalloonTimeout();
	return "\p[{LastScope}]";
}

function ResetBalloonTimeout
{
	TalkEndTime = Time.GetNowUnixEpoch(); //I shouldn't have to put this here... but... maybe some of the dialogues are too short to trip the TalkLatch??????????? because my debug info shows the latch is DEFINITELY set, and then the dialogue where it's definitely set will get plowed over with no \C, and that's the only reason i can figure why that'd happen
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

//Current depths since OnNotifyDressupInfo and OnSurfaceChange can't do it alone
function SnowdriftDepths
{
	local depths = [];
	for (local i = 200; i < 300; i++)
	{
		//If the surface is visible, include it. If it has a noted depth, note it as that. Otherwise, note it as 0, it was probably missed because the bind command didn't cause an actual update.
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] != -1)
		{
			if (Save.Data.SnowDriftHeight.Contains("{i}") && Save.Data.SnowDriftHeight["{i}"] != -1) depths.Add(Save.Data.SnowDriftHeight["{i}"]);
			else depths.Add(0);
		}
		else depths.Add(-1);
	}
	return depths;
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

/*

OK SO i have changed it so that only snow *drifts* get dressups. HOWEVER. bearing in mind that snowmen might also........ um. you know, actually, i don't think i should support snowman dressups lol. that's a recipe for disaster.
i think snowman variants should be able to handle it fine tbqh. like.......... don't complicate it. you do not want to copy these dressups to 100 characters, that is all, and also this poor loop cannot really handle it.

SO THEN. requirements.
We shouldn't assume that the characters come in order, assume they could be scrambled even if they are not.
However, every character MUST have all the same number of drift buildup. I insist on it and will codify this.
Therefore, we can latch onto the first character number that has the snow drift stage name, and scan the rest of the array for that. ... um. wait like can we literally search though, would that save me steps. hm.
ANYWAY. search the rest of the array for that character number + snow drift stage, save all numbers it outputs (and probably sort them?)
tada, have the list :sparkles:

Then after that, just the usual checking for drift heights that I already have.
We can set a latch for getting the stage numbers too.
um...... this shoulllld occur on its own on bootup and any sort of reload + shell reload, so. should be fine. ... that does actually make OnDressupChanged not ideal for this though, come to think of it. So that was a bad step!

*/
/*

I think... there is something I still needed to get here. There was a case I'm not covering...

*/

/*

Ok so it turns out we cannot rely on OnNotifyDressupInfo for everything.

The problem is that it does not fire if the bind command is run but nothing actually changes. Also, sometimes, it seems to occur AFTER the OnSurfaceChange that we're using to track the current snowdrifts.

So... here's the new plan. again. lol

Save an array of known snowdrift heights in OnNotifyDressupInfo
Save an array of known surfaces in OnSurfaceChange

If OnSurfaceChange includes a surface but it is not present in OnNotifyDressupInfo's array, assume that the stage is 0 (because it should be)
um...................... somehow we're going to have to deal with reloading... but I think the fact I made this save data should make it okay?

um... also I still need to tease out and make sure that OnSurfaceChange happens at appropriate times and OnSendStats ALWAYS happens after. If it does not, then I need to ensure it gets delayed in some fashion. I can't do it through OnNotifyDressupInfo, but perhaps by timerraise or a latch or something... timerraise is probably not a bad idea honestly (I can make it repeatedly hit the timer until it is in the clear to send it, and then clear itself)

I'm also considering whether I should make the arrays be linear instead of associative. Hrm. It depends if I need the data in order, I guess, and if there are sorting functions... although I guess I don't need to sort if I've got a loop?

*/
//This DOES NOT FIRE if the bind command is run but nothing actually changes
//This is used to A) find out the maximum depth of the snowdrifts, and B) try to find out what current depth each drift is (but it does this imperfectly)
//[character ID, category name, part name, option, on-1/off-0, thumbnail path]
function OnNotifyDressupInfo
{
	Debug.WriteLine("------------ DRESSUPS ------------");
	//Get snow drift height and max depth
	//NOTE: It seems like this sends information for any surfaces that have been initialized, even if they are later cleared? I haven't 100% confirmed but that's what the outputs lead me to believe...
	//TODO at one point I did something or other and it stopped registering that there were any possible drift heights at all... maybe to do with changing shells or reloading in some fashion? Will have to tighten that up
	Save.Data.SnowDriftHeight.Clear();
	local stagecountscope = -1;
	for (local i = 0; i < Shiori.Reference.length; i++)
	{
		local dressup = Shiori.Reference[i].Split((1).ToAscii());
		
		if (dressup[1] == "Snow drift stage")
		{
			//If this dressup is on, save the character ID and stage number - we do not care if this character is in use because this event can't reliably tell
			if (dressup[4] == "1") //I would do .ToNumber but I think this is probably fewer steps...
			{
				//Debug.WriteLine("Added {dressup[2]} to p{dressup[0]}");
				Save.Data.SnowDriftHeight["{dressup[0]}"] = dressup[2].ToNumber();
			}
			
			//Get the list of possible snowdrift heights as soon as applicable
			//In an ideal world this should be the ONLY dressups...
			if (SnowDriftStageCountLatch)
			{
				if (stagecountscope == -1) stagecountscope = dressup[0];
				
				//This means that you can only write the dressup names one way, but that's intentional and I will be codifying that naming scheme... it's a part of the stat share event, after all
				//Will this cause an issue if the names get doubled for some reason...? I can't imagine why they would... it's a lot of extra steps to try and check for that, and this loop is feeling strain as it is
				if (dressup[0] == stagecountscope) SnowDriftStageCount++;
			}
		}
	}
	if (stagecountscope != -1) SnowDriftStageCountLatch = false;
	
	//TODO this might get snipped?
	local output = "";
	if (BalloonIsOpen()) output += "\C";
	output += "\![embed,OnSendStats]"; //Send stats any time the depth changes
	//TODO for some reason... sometimes this omits snow drifts from the list. ???????
	return output;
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
	// LOG("             SURFACE CHANGE           ");
	// LOG("p{ref[0]} now using {ref[1]} | {Shiori.Reference[0]},{Shiori.Reference[1]},{Shiori.Reference[2]}");
	Surfaces["{ref[0]}"] = ref[1].ToNumber();
	SurfacesDebug["{ref[0]}"] = "{ref[0]}: {ref[1].ToNumber()}";
}

//This all is just me making a mess as i try to figure out what the hell's going on
function LOG(log)
{
	Debug.WriteLine("{log}");
}

function ArrayDisplay(array)
{
	local output = "";
	foreach (item in array)
	{
		if (output != "") output += ",";
		output += "{item}";
	}
	return output;
}

function GetType(item)
{
	if (item.IsNull()) return "null";
	else if (item.IsNan()) return "nan";
	else if (item.IsString()) return "string";
	else if (item.IsBoolean()) return "boolean";
	else if (item.IsNumber()) return "number";
	else if (item.InstanceOf(Map)) return "associative array";
	else if (item.IsObject()) return "object";
	return -1;
}