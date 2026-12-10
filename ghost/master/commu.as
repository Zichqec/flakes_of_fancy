//Communication event:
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


//This is received from KEEP FROZEN and is just for funsies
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