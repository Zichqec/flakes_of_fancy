//Communication event:
/*
OnFlakesOfFancyStateNotify

Sent at the follow times to all open ghosts:

- When Flakes of Fancy boots or closes
- When another ghost is booted
- When another ghost changes
- At the top of every hour
- When the shell is changed
- When the snow rate is changed
- Whenever a snowdrift spawns, becomes deeper, or is destroyed
- When a snowball is made or destroyed
- When a snowman is made or destroyed


Reference information:

Reference0 - How much it's snowing. A number from 0-4, with 0 being no snowfall and 4 being maximum snowfall.
Reference1 - The name of the current shell.
Reference2 - How many snowdrifts are present.
Reference3 - How many snowballs are present.
Reference4 - How many snowmen are present.
Reference5 - The maximum snowdrift depth on this shell. This is a 1-indexed count, it is a count of the number of possible stages. Shells with 1 stage have snowdrifts that do not pile up. //TODO does this make sense to do...?? maybe 0-indexed is better...
Reference6 - How deep each snowdrift is. This is an array of integers, where 0 is the smallest size snowdrift. Only snowdrifts which are present will be listed here, and they are not listed in any particular order (i.e. you cannot tell based on their position in the array which scope is being used). Note that how deep snowdrifts can get depends on the shell. The master shell ranges from 0-2, but other shells may have higher amounts. All snowdrift variants within the same shell *should* have the same maximum depth.
*/

//!!! THIS IS UNFINISHED AND MAY CHANGE AFTER JAM !!! THIS IS NOT SET IN STONE, IMPLEMENT AT YOUR OWN RISK !!!
function OnSendStats
{
	ShellChangeStatsLatch = false;
	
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
	output += `,"{Sanitize(shellname)}"`;
	output += `,{SnowdriftScopes().length}`;
	output += `,{SnowballScopes().length}`;
	output += `,{Save.Data.SnowdriftStageCount}`;
	output += `,{SnowmanScopes().length}`;
	output += `,"{driftheights}"`;
	output += "]";
	return output;
}

/*
User stats event

OnFlakesOfFancyUserStats?
OnFlakesOfFancySavedStats

I'm wary of this event because we can potentially add a bunch more stats and then this becomes a mess...
and it feels like it would be obnoxiously sent out a lot... like a lot a lot

*/

//The above event is sent by more than the events listed below, but the ones listed here are exclusively used for the purposes of sending this event

//I don't know which i need to hit so i'm just gonna hit em all!!!!!!
function OnOtherGhostBooted, OnOtherGhostChanged, OnGhostCallComplete //OnGhostCalled ← I think this one is for if THIS ghost was called... which we don't want! oops...
{
	return "\![embed,OnSendStats]";
}

function OnHourTimeSignal
{
	return "\![embed,OnSendStats]";
}

function OnClose
{
	return "\![embed,OnSendStats]";
}


//This is received from KEEP FROZEN and is just for funsies
//TODO when the stats event is done I want KEEP FROZEN to respond to it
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
			
			if (meltphase == 0) temp = temp.ToUpper();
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