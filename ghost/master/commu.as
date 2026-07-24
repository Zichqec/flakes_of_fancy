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
*/

//!!! THIS IS UNFINISHED AND MAY CHANGE AFTER JAM !!! THIS IS NOT SET IN STONE, IMPLEMENT AT YOUR OWN RISK !!!
function OnSendStats
{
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
	if (InMainMenu) output += "\![__MAIN_MENU__]";
	output += "\![notifyother,__SYSTEM_ALL_GHOST__,OnFlakesOfFancyStateNotify";
	output += `,{snowlevel}`;
	output += `,"{shellname}"`;
	output += `,{SnowdriftScopes().length}`;
	output += `,{SnowballScopes().length}`;
	output += `,{SnowmanScopes().length}`;
	output += `,"{driftheights}"`;
	output += "]";
	return output;
}

//The above event is sent by more than the events listed below, but the ones listed here are exclusively used for the purposes of sending this event

//I don't know which i need to hit so i'm just gonna hit em all!!!!!!
function OnOtherGhostBooted, OnOtherGhostChanged, OnGhostCalled, OnGhostCallComplete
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
	
	if (Hivemind())
	{
		local scopes = "";
		for (local i = 0; i < allscopes.length; i++)
		{
			if (scopes != "") scopes += ",";
			scopes += allscopes[i];
		}
		
		local temp = "";
		if (needlepokes >= 1)
		{
			temp = "Poking someone";
		}
		else if (refusals >= 1)
		{
			temp = "You";
		}
		else temp = "{thingsthatarecold}";
		if (meltphase == 0) temp = temp.ToUpper();
		if (meltphase < 2) temp += "!";
		
		return "\_s[{scopes}]{bullet} {temp}\_s";
	}
	else
	{
		//Randomize the order of the scopes, select no more than 12
		local scopes = [];
		for (local i = 0; i < 12; i++)
		{
			if (allscopes.length <= 0) break;
			
			local rand = Random.GetIndex(0,allscopes.length);
			scopes.Add(allscopes[rand]);
			allscopes.Remove(rand);
		}
		
		if (scopes.length > 0)
		{
			ResetBalloonTimeout();
			local bullet = "\f[name,calibri]•\f[name,default]";
			
			local output = "";
			foreach (scope in scopes)
			{
				local temp = "";
				output += "\p[{scope}]{bullet} ";
				if (needlepokes >= 1)
				{
					temp = "Poking someone";
					needlepokes--;
				}
				else if (refusals >= 1)
				{
					temp = "You";
					refusals--;
				}
				else temp = "{thingsthatarecold}";
				if (meltphase == 0) temp = temp.ToUpper();
				if (meltphase < 2) temp += "!";
				output += "{temp}\w8";
			}
			return output;
		}
	}
}

function OnLoboHowl
{
	local allscopes = SnowmanScopes();
	
	if (Hivemind())
	{
		local scopes = "";
		for (local i = 0; i < allscopes.length; i++)
		{
			if (scopes != "") scopes += ",";
			scopes += allscopes[i];
		}
		
		return "\_s[{scopes}]{howlresponse(Shiori.Reference[0])}\_s";
	}
	else
	{
		//Randomize the order of the scopes, select no more than 12
		local scopes = [];
		for (local i = 0; i < 12; i++)
		{
			if (allscopes.length <= 0) break;
			
			local rand = Random.GetIndex(0,allscopes.length);
			scopes.Add(allscopes[rand]);
			allscopes.Remove(rand);
		}
		
		if (scopes.length > 0)
		{
			ResetBalloonTimeout();
			local output = "";
			
			foreach (scope in scopes)
			{
				output += "\p[{scope}]{howlresponse(Shiori.Reference[0])}";
			}
			output += "\w8";
			
			return output;
		}
	}
}

function OnNeedlePoke
{
	local scope = Shiori.Reference[0];
	if (scope >= 400 && scope < 500)
	{
		local output = "";
		if (BeingPoked) output += "\C";
		output += "\![__NEEDLE_POKE__]\p[{scope}]My snowflakes!\![embed,OnIncrementPokeCounter]";
		return output;
	}
}

function OnIncrementPokeCounter
{
	Save.Data.NeedlePokes++;
}