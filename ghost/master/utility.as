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

//For cleaning sakurascript parameters. They have to be surrounded by quotes, and also have any quotes in the argument doubled.
function Sanitize(arg)
{
	return '"' + arg.Replace('"','""') + '"';
}

function nexthour
{
	local hour = Time.GetNowHour() % 12;
	hour += 1; //No need to change it from 0 because it will never *be* 0 due to this operation
	if (hour > 12) hour = 1;
	return hour;
}

function Capitalize(word)
{
	word = "{word}";
	local firstlet = word.Substring(0,1);
	local rest = word.Substring(1);
	
	return firstlet.ToUpper() + rest;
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

function line(amount)
{
	if (amount.IsNull() || amount.ToNumber() <= 0) amount = 3;
	
	local output = "";
	
	output += "\f[strike,1]";
	for (local i = 0; i < amount; i++) output += " ";
	output += "\f[strike,default]";
	
	return output;
}

function SnowAmounts
{
	return [
		{label: "None", amount: 0},
		//{label: "Sparse", amount: 0.34},
		{label: "Light", amount: 0.5},
		{label: "Medium", amount: 1},
		{label: "Heavy", amount: 3},
		{label: "Blizzard", amount: 5},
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
	//I shouldn't have to put this here... but... maybe some of the dialogues are too short to trip the TalkLatch??????????? because my debug info shows the latch is DEFINITELY set, and then the dialogue where it's definitely set will get plowed over with no \C, and that's the only reason i can figure why that'd happen
	TalkEndTime = Time.GetNowUnixEpoch();
	TalkLatch = true;
}

//So... for some strange reason I couldn't possibly understand, SSP gets a bit cranky when there are around 215+ scopes on screen! Who could have foreseen this lol
//I don't want to limit snowflakes, so we have to assume those will consume 100 of the available scopes
//Snowdrifts can take up to 50, but are likely to be set to a lower level by the user.
//The rest can be filled with snowballs and snowmen.
//As long as the total is at or below this number... I think it shooould be okay and not crash. Hopefully.
//Probably most people will not encounter this, but just in case.
//Of course, if folks have a lower spec PC than mine it might still be an issue. But that's what readme warnings are for lol. Play with responsibly...
function ScopeLimit
{
	return 100;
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

function AllScopeCount
{
	return SnowdriftScopes().length + SnowballScopes().length + SnowmanScopes().length;
}

function TooManyScopes
{
	if (AllScopeCount() >= ScopeLimit()) return true;
	else return false;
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
			if (Save.Data.SnowdriftHeight.Contains("{i}") && Save.Data.SnowdriftHeight["{i}"] != -1) depths.Add(Save.Data.SnowdriftHeight["{i}"]);
			else depths.Add(0);
		}
		else depths.Add(-1);
	}
	return depths;
}

//Prevent there ever being a situation where no displays are marked as in use (although it should still fall back to 0 in that case)
function CustomDisplayValidCheck
{
	local found = 0;
	for (local i = 0; i < Save.Data.CustomDisplays.length; i++)
	{
		if (Save.Data.CustomDisplays[i] == 1)
		{
			found = 1;
			break;
		}
	}
	
	if (found == 0) Save.Data.CustomDisplays[0] = 1;
}

//I feel like this is a questionable solution, but...
function KeepBalloonOpen
{
	if (OpenMenu != "") return "\C\![{OpenMenu}]";
	else if (BalloonIsOpen()) return "\C";
}

function UpdateDynamicMenus
{
	if (OpenMenu == "__STATS_MENU__") return "\![timerraise,100,1,OnStats]";
	else if (OpenMenu == "__CLEAR_MENU__") return "\![timerraise,100,1,OnClearMenu]";
}

function ChooseDisplay
{
	local custommonitors = [];
	for (local i = 0; i < Save.Data.CustomDisplays.length; i++)
	{
		if (Save.Data.CustomDisplays[i] == 1) custommonitors.Add(Monitor[i]);
	}
	
	if (Save.Data.AllowedDisplays == "Dynamic") return Monitor[Save.Data.SakuraDisplay];
	else if (Save.Data.AllowedDisplays == "Custom") return Random.Select(custommonitors);
	else return Random.Select(Monitor);
}

function ProgrammerArtUnlocked
{
	if (Save.Data.MostConcurrentSnowmen >= 12) return true;
	else return false;
}

function b4
{
	if (CurrentBalloon == "Thaw" || CurrentBalloon == "Ye Olde Soul Spell") return "\b[4]";
	else return "\b[2]";
}

//The hope is that at 12 snowmen it's a 1/12 chance, at 23 snowmen it's a 12/12 chance, and then at 24 snowmen is when you get the font change
function Hivemind
{
	local snowmen = SnowmanScopes().length; //1-24
	local rand = Random.GetIndex(0,12); //0-11
	if (HivemindActive() && rand <= snowmen - 11) return true;
	else return false;
}

function HivemindActive
{
	local snowmen = SnowmanScopes().length;
	if (snowmen >= 12) return true;
	else return false;
}

//Randomize the order of the scopes, select no more than 12
//Used for commu stuff
function Pick12Snowmen(limit)
{
	local max = 12;
	if (limit.IsNumber() && limit > 0) max = limit; //If it's a number then it's de facto not null, right? this feels sketchy lol
	
	local allscopes = SnowmanScopes();
	local scopes = [];
	for (local i = 0; i < max; i++)
	{
		if (allscopes.length <= 0) break;
		local rand = Random.GetIndex(0,allscopes.length);
		scopes.Add(allscopes[rand]);
		allscopes.Remove(rand);
	}
	return scopes;
}

//For \_s[] tags...
function PickAllSnowmen
{
	local allscopes = SnowmanScopes();
	local scopes = "";
	for (local i = 0; i < allscopes.length; i++)
	{
		if (scopes != "") scopes += ",";
		scopes += allscopes[i];
	}
	return scopes;
}

function PerfectHive
{
	if (SnowmanScopes().length >= 24) return true;
	else return false;
}

function SnowFont(override)
{
	if (PerfectHive() || override == "override") return "\f[name,MarshmallowWorld-MZMn.ttf]\f[height,+6]";
}

//To account for OnSurfaceChange not quite keeping up... send the event but after a 100ms delay. Not my favorite solution, but!
//This is embedded in the scripts where it's used, so no need for \C on this script
function DelayedStateUpdate
{
	return "\![timerraise,100,1,OnSendStats]";
}


//———————————————————— Notify (information saved for later use) ————————————————————
function OnNotifyShellInfo
{
	CurrentShell = Shiori.Reference[0];
}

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
	//Get snowdrift height and max depth
	//NOTE: It seems like this sends information for any surfaces that have been initialized, even if they are later cleared? I haven't 100% confirmed but that's what the outputs lead me to believe...
	Save.Data.SnowdriftHeight.Clear();
	local stagecountscope = -1;
	for (local i = 0; i < Shiori.Reference.length; i++)
	{
		local dressup = Shiori.Reference[i].Split((1).ToAscii());
		
		if (dressup[1] == "Snowdrift stage")
		{
			//If this dressup is on, save the character ID and stage number - we do not care if this character is in use because this event can't reliably tell
			if (dressup[4] == "1") //I would do .ToNumber but I think this is probably fewer steps...
			{
				//Debug.WriteLine("Added {dressup[2]} to p{dressup[0]}");
				Save.Data.SnowdriftHeight["{dressup[0]}"] = dressup[2].ToNumber();
			}
			
			//Get the list of possible snowdrift heights as soon as applicable
			//In an ideal world this should be the ONLY dressups...
			if (SnowdriftStageCountLatch)
			{
				if (stagecountscope == -1)
				{
					stagecountscope = dressup[0];
					Save.Data.SnowdriftStageCount = 0;
				}
				
				//This means that you can only write the dressup names one way, but that's intentional and I will be codifying that naming scheme... it's a part of the stat share event, after all
				//Will this cause an issue if the names get doubled for some reason...? I can't imagine why they would... it's a lot of extra steps to try and check for that, and this loop is feeling strain as it is
				if (dressup[0] == stagecountscope) Save.Data.SnowdriftStageCount++;
			}
		}
	}
	if (stagecountscope != -1) SnowdriftStageCountLatch = false;
	
	//Send stats any time the depth changes -- only applicable when this is sent as GET
	local output = "";
	output += KeepBalloonOpen();
	output += "\![embed,OnSendStats]";
	output += UpdateDynamicMenus();
	return output;
}

function OnDressupChanged
{
	//This runs twice when changing between two dressups, one to remove the first dressup (as notify) and one to add the new one (as get)
	//By checking if the part name is greater than 0 and the piece is valid, we can know for sure it's the increase we're looking for
	if (Shiori.Reference[3] == "Snowdrift stage")
	{
		if (Shiori.Reference[2] == "1" && Shiori.Reference[1].ToNumber() > 0) Save.Data.SnowdriftsIncreased++;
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
		local top = info[1].ToNumber();
		local right = info[2].ToNumber();
		local bottom = info[3].ToNumber(); //I'm not messing with the taskbar, I don't need it in this case so it's not worth it
		
		local width = abs(abs(right) - abs(left));
		local height = abs(abs(bottom) - abs(top));
		Monitor.Add({left: left, top: top, right: right, bottom: bottom, width: width, height: height});
		
		//Add displays to the array if they've not been initialized yet
		//Note the potential for an off-by-one here
		if (Save.Data.CustomDisplays.length <= i) Save.Data.CustomDisplays.Add(1);
	}
	CustomDisplayValidCheck();
}

function OnDisplayHandover
{
	if (Shiori.Reference[1] == 0)
	{
		for (local i = 0; i < Monitor.length; i++)
		{
			local coords = Shiori.Reference[3].Split(",");
			local monitor = Monitor[i];
			if ("{coords[0]},{coords[1]},{coords[2]},{coords[3]}" == "{monitor.left},{monitor.top},{monitor.right},{monitor.bottom}")
			{
				Save.Data.SakuraDisplay = i.ToNumber();
			}
		}
		
		if (OpenMenu == "__DISPLAY_MENU__") return OnDisplaySettings;
	}
}

function OnSurfaceChange
{
	//At the moment it is minimized, it sends a ton of OnSurfaceChange calls and -1s out all the characters, thus causing the ghost to lose track of them
	//So in that case we want to ignore the calls to this function
	//"minimizing" also means "minimized", but there's no reason to make changes while minimized either
	local status = Shiori.Headers.Status.ToString();
	if (status.Contains("minimizing")) return;
	
	local ref = Shiori.Reference[2].Split(",");
	Surfaces["{ref[0]}"] = ref[1].ToNumber();
}

function OnNotifyBalloonInfo
{
	CurrentBalloon = Shiori.Reference[0];
}

function enable_debug
{
	IsDebugMode = Shiori.Reference[0].ToNumber();
}