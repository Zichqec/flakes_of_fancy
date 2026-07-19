//Communication event:
/*
OnFlakesOfFancyStateNotify

Sent at various points (TODO complete this and document them all)

Reference0 - How hard it's snowing. A number from 0-4, with 0 being no snowfall and 4 being maximum snowfall.
Reference1 - How many snow drifts are present.
Reference2 - How many snowballs are present.
Reference3 - How many snowmen are present.
Reference4 - How deep each snow drift is. This is an array of integers, where 0 is the smallest size snow drift. Only snow drifts which are present will be listed here, and they are not listed in any particular order (i.e. you cannot tell based on their position in the array which scope is being used). Note that how deep snow drifts can get depends on the shell. The master shell ranges from 0-2, but other shells may have higher amounts. All snow drift variants within the same shell *should* have the same maximum depth.
*/

//!!! THIS IS UNFINISHED AND MAY CHANGE AFTER JAM !!! THIS IS NOT SET IN STONE, IMPLEMENT AT YOUR OWN RISK !!!
//TODO this is now hitting the script step limit and i don't know why because i didn't change anything... literally the only thing I changed in here other than comments today was to add the InMainMenu check. And I changed the shells from dressups to alternativestart I guess, maybe that's done something???
function OnSendStats
{
	local snowlevel = 0;
	local snowamounts = SnowAmounts();
	for (local i = 0; i < snowamounts.length; i++)
	{
		if (snowamounts[i].amount == Save.Data.SnowAmount) snowlevel = i;
	}
	
	//TODO Sometimes......... it outputs a 0 even when there is NOTHING in the list. screams.
	//It seems this happens when you add some drifts and then remove them again. I don't know what's wrong with it.
	local driftheights = "";
	local drifts = Save.Data.SnowDriftHeight.Keys();
	LOG("====================================================================");
	LOG("drifts type: {GetType(drifts)}");
	LOG("drifts: {ArrayDisplay(drifts)}"); //By the time it gets here, it doesn't have the new drift
	LOG("Surfaces: {ArrayDisplay(Surfaces)}");
	LOG("SurfacesDebug: {ArrayDisplay(SurfacesDebug)}");
	for (local i = 0; i < drifts.length; i++)
	{
		local p = drifts[i];
		//I still do not know why the surface can randomly get set to 10... making this check for 2 instead of -1 prevents that from being a problem, but I *should* try to track that down. What a pain...
		//It....... is an SSP bug. huh. TODO report that, there's absolutely no reason that the first time one of these characters is initialized it should be initialized as surface10, and even if there is reason for that, it should promptly update to what I actually set it to.
		LOG("i: {i}");
		LOG("p: {p}");
		//This is now a duplicate check of what's over in the notifydressup event, but...
		if (Surfaces.Contains("{drifts[i]}") && Surfaces["{drifts[i]}"] == 2)
		{
			LOG("Found {drifts[i]}, height is... " + Save.Data.SnowDriftHeight["{drifts[i]}"]);
			if (driftheights != "") driftheights += ",";
			driftheights += Save.Data.SnowDriftHeight["{drifts[i]}"];
		}
		LOG("driftheights: {driftheights}");
		LOG("Save.Data.SnowDriftHeight: {ArrayDisplay(Save.Data.SnowDriftHeight)}");
		LOG();
		LOG();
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
	LOG("driftheights: {driftheights}");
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