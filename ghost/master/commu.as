//Communication event:
/*
OnFlakesOfFancyStateNotify

Sent at various points (TODO complete this and document them all)

Reference0 - How hard it's snowing. A number from 0-4, with 0 being no snowfall and 4 being maximum snowfall.
Reference1 - How many snow drifts are present.
Reference2 - How many snowballs are present.
Reference3 - How many snowmen are present.
Reference4 - How deep each snow drift is. This is an array of integers, where 0 is the smallest size snow drift. Only snow drifts which are present will be listed here, and they are not listed in any particular order (i.e. you cannot tell based on their position in the array which scope is being used). Note that how deep snow drifts can get depends on the shell. The master shell ranges from 0-2, but other shells may have higher amounts. All snow drift variants within the same shell *should* have the same maximum depth.

Save.Data.SnowflakesCaught -- Put this somewhere?
I would like for it to send the max snowdrift depth... but how can I guarantee it? Hmm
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
	output += `,{SnowmanScopes().length}`;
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
			return "\_s[{PickAllSnowmen}]{bullet} {responses[0]}\_s";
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
			return "\_s[{PickAllSnowmen}]{howlresponse(Shiori.Reference[0])}\_s";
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