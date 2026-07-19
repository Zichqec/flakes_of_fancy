//What a collosal mess lol
//I'll clean this up after jam
//please don't judge me by this i swear i can write clean code
//look at hydrate... so clean...

//TODO i'm not sure if snow drifts are building up anymore...? it seems like they waited until I had 25, but I'm not quite sure... -- this is almost solved but the stats event is broken and i want to fix it before i call this done

//TODO try embed tags to make snow able to fall mid-dialogue?

//TODO some of the chain dialogues are disappearing... weird??

//TODO it might be fun to see if we could find some royalty free sfx to have as something optional...

//TODO i would like to have it so that you can choose to constrain spawning to just one monitor or to allow it on all. Possibly some other options, but at least those two.

//TODO do we want you to be able to adjust how quickly drifts form? I wouldn't mind such a setting, I think...

//TODO I still want to try to add some snowflake amounts that are less than 1 per second. 1 every other second, 1 every 3 seconds...

//TODO I need to fix reloading making some of the information vanish and stuff therefore going weird

//TODO Need to fix snowdrifts spawning partially offscreen -- Going to submit something on the BTS for this

//TODO need to see if snowballs and snowmen are still sometimes spawning in the wrong spots, and if so, try to fix that

//TODO need to double check where all the stats command is sent and see if I should remove it from notifydressup...

//———————————————————— Boot ————————————————————
function OnAosoraDefaultSaveData
{
	Save.Data.SnowAmount = 1;
	Save.Data.SnowDriftLimit = 10;
	Save.Data.TalkInterval = 300;
	Save.Data.ProgrammerArtUnlocked = false;
	Save.Data.SnowDriftHeight = {};
}

function OnAosoraLoad
{
	LastFlakeTime = Time.GetNowUnixEpoch();
	LastDriftTime = Time.GetNowUnixEpoch();
	Monitor = [];
	Surfaces = {};
	stroke = 0;
	TalkTimer.RandomTalkIntervalSeconds = Save.Data.TalkInterval;
	TalkTimer.RandomTalk = OnTimedTalk;
	LastScope = -1;
	TalkScope = -1;
	TalkEndTime = Time.GetNowUnixEpoch();
	TalkLatch = false;
	InMainMenu = false;
	ShellChangeStatsLatch = false;
	CheckShellLockLatch = false;
	FlakeCleanupLatch = true; //It is safer to set this to true than to false, because if it's true when it doesn't need to be it will run once ONLY if the snow is off, but if it's false when it doesn't need to be it will never run
	
	SnowDriftStageCountLatch = true;
	SnowDriftStageCount = 0; //This is like length, it's a count-of not a 0-indexed list (but it starts at 0 here because we add to it elsewhere)
}

function OnInitialize
{
	if (Shiori.Reference[0] != "reload")
	{
		Surfaces.Clear();
		Save.Data.SnowDriftHeight.Clear(); //This wouldn't be Save.Data, except that if you reload SHIORI and not the shell, it gets emptied and causes nans... it's literally only being saved for my convenience here
	}
}

function OnBoot
{
	local output = "";
	if (!Save.Data.ProgrammerArtUnlocked) output += "\![set,property,currentghost.shelllist(Programmer art).menu,hidden]";
	output += "\1\s[-1]\0\s[0]\![embed,OnSendStats]";
	return output;
}


//———————————————————— Talk control ————————————————————
//IIRC the below calls this one, and this one does the actual call to randomtalk...
//NOTE: chain talks don't come through this function............. or at least not if i prompt them
function OnTimedTalk
{
	if (SnowmanScopes().length > 0)
	{
		TalkEndTime = Time.GetNowUnixEpoch(); //Set this here too to prevent possible leakage if dialogues happen at just the wrong time...
		TalkLatch = true;
		local scopes = SnowmanScopes();
		local rand = Random.GetIndex(0,scopes.length);
		local scope = scopes[rand];
		
		//If a scope has been sent by the mouse click event
		if (TalkScope != -1) scope = TalkScope;
		LastScope = scope;
		
		local dialogue = Reflection.Get("RandomTalk")(scope);
		dialogue = dialogue.Replace("\0","\p[{scope}]");
		
		LastTalk = dialogue;
		return LastTalk;
	}
	TalkScope = -1;
	TalkLatch = false;
}

function OnAITalk(scope)
{
	if (!scope.IsNull()) TalkScope = scope;
	else TalkScope = -1;
	LastTalk = TalkTimer.CallRandomTalk();
	return LastTalk;
}

function OnLastTalk
{
	return LastTalk;
}


//———————————————————— Network/web ————————————————————
function homeurl
{
	return "https://raw.githubusercontent.com/Zichqec/flakes_of_fancy/refs/heads/main/";
}

function sakura@recommendsites
{
	return FormatLinks([
		{label: "Blue", url: "https://www.tumblr.com/bluetheanimator"},
		{label: "Galla", url: "https://gallathegalla.github.io/gtg-ghosts/"},
		{label: "Zichqec", url: "https://ukagaka.zichqec.com/"},
	]);
}

function sakura@portalsites
{
	return FormatLinks([
		{label: "Leave a Review", url: "https://docs.google.com/forms/d/e/1FAIpQLScIiGvw1euLnlG2iF3K4DRw-WKdHPH_aKfS1lgeCZDGrcOUMA/viewform"},
		{label: "Aosora SHIORI", url: "https://github.com/kanadelab/aosora-shiori"},
		{label: "Ghost Jam 2026", url: "https://ukagakadreamteam.com/events/ghost_jam_2026/rules.html"},
		{label: "Ukagaka Dream Team Wiki", url: "https://ukagakadreamteam.com/wiki/"},
		{label: "Ukagaka Dream Team Forum", url: "https://forum.ukagakadreamteam.com/"},
	]);
}

//———————————————————— Misc ————————————————————
function OnTranslate
{
	local talkstr = Shiori.Reference[0];
	
	//The second check is to exclude the Aosora error balloon from autopause
	if (!(talkstr.Contains("\![no-autopause]") || talkstr.Contains("■Aosora")))
	{
		talkstr = talkstr.Replace(", ",",\w4 ");
		talkstr = talkstr.Replace(". ",".\w8\w8 ");
		talkstr = talkstr.Replace("? ","?\w8\w8 ");
		talkstr = talkstr.Replace("! ","!\w8\w8 ");
		talkstr = talkstr.Replace(": ",":\w8\w8 ");
		talkstr = talkstr.Replace("; ",";\w8\w8 ");
		
		//These make autopause work with Aosora's linebreak setup, without it being awkward
		talkstr = talkstr.Replace(",\n",",\w4\n");
		talkstr = talkstr.Replace(".\n",".\w8\w8\n");
		talkstr = talkstr.Replace(":\n",":\w8\w8\n");
		talkstr = talkstr.Replace(";\n",";\w8\n");
		talkstr = talkstr.Replace("!\n","!\w8\w8\n");
		talkstr = talkstr.Replace("?\n","?\w8\w8\n");
	}
	
	InMainMenu = false;
	if (talkstr.Contains("\![__MAIN_MENU__]")) InMainMenu = true;
	
	//If it contains a p 400 and does NOT contain an alpha tag, this must be a dialogue (if it had an alpha tag it would be a snowman spawn)
	if (talkstr.StartsWith("\p[4") && !talkstr.Contains("\![set,alpha,"))
	{
		//OnKeyPress
		//OnSecondChange (including chains)
		
		//There don't seem to be capture groups, so this gets sticky fast... maybe another approach is better
		//It's technically possible by doing the Matches and iterating through the linear array, grabbing the body text, and then I can work with it knowing that it'll be exactly 3 characters long... but that's a bit fragile, and also, uhhhhh I'm worried about the step limit, so
		//talkstr = unit.std.Regex.Replace(talkstr,"(\w)\s(\w)","");
	}
	
	return talkstr;
}

function OnKeyPress
{
	if (Shiori.Reference[0] == "t") return OnAITalk;
	else if (Shiori.Reference[0] == "r") return OnLastTalk;
	else if (Shiori.Reference[0] == "f1") return "\![open,readme]";
}

//It's a little janky, but since the main menu uses anchors instead of choices, this avoids having it be really touchy and closing if you miss clicking a choice...
function OnBalloonBreak, OnBalloonClose
{
	if (Shiori.Reference[0].Contains("\![__MAIN_MENU__]")) return "\C\![__MAIN_MENU__] \c[char,1]";
	else if (Shiori.Reference[0].Contains("\![__CHOICES__]")) return "\C\p[{LastScope}]\![__CHOICES__] \c[char,1]";
}

//These have to be cleared when restoring, otherwise they get stuck
//TODO i was going to have OnShellChanged here, but that seems to kill everything but the main surface...??? weird
function OnWindowStateRestore //, OnShellChanged
{
	local snowflakes = "";
	for (local i = 100; i < 200; i++)
	{
		snowflakes += "\p[{i}]\s[-1]";
	}
	return snowflakes + "\1\s[-1]\0\s[0]";
}

function OnShellChanged
{
	//return "\![embed,OnSendStats]";
	ShellChangeStatsLatch = true;
	SnowDriftHeightLatch = true;
}

function OnInstallComplete
{
	if (!Save.Data.ProgrammerArtUnlocked) CheckShellLockLatch = true;
}


//———————————————————— Snow control ————————————————————
//Remove/catch snowflakes
//TODO would it be fun to count how many you've caught...?
function OnMouseClick, OnMouseDragStart
{
	if (Shiori.Reference[3] >= 100 && Shiori.Reference[3] < 200) return "\p[{Shiori.Reference[3]}]\s[-1]";
	//else return "\![no-autopause]\p[{Shiori.Reference[3]}]{Shiori.Reference[3]} : " + Surfaces["{Shiori.Reference[3]}"]; //This is temporary for debugging
}

//Remove snowflakes, snowdrifts, snowballs, snowmen
function OnMouseDoubleClick
{
	if (Shiori.Reference[3] == 0 && Shiori.Reference[5] == 0) return OnMainMenu("init");
	else if (Shiori.Reference[3] >= 100 && Shiori.Reference[3] < 200) return "\p[{Shiori.Reference[3]}]\s[-1]"; //Catch snowflakes
	else if (Shiori.Reference[3] >= 200 && Shiori.Reference[3] < 500)
	{
		if (Shiori.Reference[3] == LastScope) TalkTimer.RandomTalkQueue.Clear();
		
		Surfaces["{Shiori.Reference[3]}"] = -1; //I do not like that I have to set this here, but OnSurfaceChange sometimes isn't quite fast enough, and this guarantees the result, while using timerraise instead of embed does not... the purpose here is because otherwise the stats event lags behind by 1
		//Who would have thought, relying on OnSurfaceChange was a bad idea! hmmmmmm
		//This might be a temp solution, given I also elsewhere report that when making a snowman it didn't update the count properly...
		return "\p[{Shiori.Reference[3]}]\s[-1]\![embed,OnSendStats]";
	}
}

function OnMouseMove, OnMouseWheel
{
	stroke++;
	if (stroke % 40 == 0)
	{
		//Make snowdrifts into snowballs
		if (Shiori.Reference[3] >= 200 && Shiori.Reference[3] < 300)
		{
			local output = "";
			if (BalloonIsOpen()) output += "\C";
			output += "\![get,property,OnSnowDriftPos,currentghost.scope({Shiori.Reference[3]}).rect]";
			output += "\![embed,OnMakeSnowBall,{Shiori.Reference[3]}]";
			return output;
		}
		else if (Shiori.Reference[3] >= 400 && Shiori.Reference[3] < 500) //Make snowmen talk. Would another action be better...?
		{
			if (Shiori.Reference[3] != LastScope) TalkTimer.RandomTalkQueue.Clear();
			return OnAITalk(Shiori.Reference[3]);
		}
	}
}

function OnMouseLeaveAll
{
	stroke = 0;
}

//Make snowballs into snowmen
function OnOverlap
{
	//return "\0\b[4]\_q" + Shiori.Reference[0] + "\n" + Shiori.Reference[1];
	local reference = Shiori.Reference[0].Split((1).ToAscii());
	local overlaps = []; //Temporary list of all the overlapping scopes
	local scopes = []; //Final scopes to remove
	
	//Avoids a runtime error...
	if (Shiori.Reference[0].length == 0) return;
	
	foreach (ref in reference)
	{
		local snowball = ref.Split("-");
		snowball[0] = snowball[0].ToNumber();
		snowball[1] = snowball[1].ToNumber();
		
		//Ignore any overlaps that are not snow balls (not in the 300 range)
		if ((snowball[0] >= 300 && snowball[0] < 400) && (snowball[1] >= 300 && snowball[1] < 400))
		{
			//All we have to do is find an existing overlap, and if this matches at least one of the numbers, then we have a chain of 3 (because we already filtered out any non-snowballs)
			foreach (overlap in overlaps)
			{
				local pair = overlap.Split("-");
				local found;
				
				if (overlap.Contains(snowball[0])) found = snowball[1];
				if (overlap.Contains(snowball[1])) found = snowball[0];
				
				if (!found.IsNull())
				{
					scopes.Add(pair[0]);
					scopes.Add(pair[1]);
					scopes.Add(found);
					return OnSpawnSnowman(scopes);
				}
			}
			overlaps.Add(ref);
		}
	}
}

//Spawn flakes and drifts
function OnSecondChange
{
	local cantalk = true;
	if (Shiori.Reference[3] == 0) cantalk = false;
	
	//TalkLatch is a latch that makes it get the TalkEndTime *one* time after a dialogue ends (without this latch it just constantly updates)
	if (ShellChangeStatsLatch)
	{
		ShellChangeStatsLatch = false;
		return "\![embed,OnSendStats]";
	}
	
	if (CheckShellLockLatch)
	{
		CheckShellLockLatch = false;
		return "\![set,property,currentghost.shelllist(Programmer art).menu,hidden]";
	}
	
	if (TalkLatch && !cantalk) TalkEndTime = Time.GetNowUnixEpoch();
	else TalkLatch = false;
	
	//This check is the conditions for a randomtalk happening. This is necessary because otherwise snowflake spawns block the talking... oopsie
	//This is janky and ideally I'd be able to replace it later... we'll see
	if (Save.Data.TalkInterval > 0 && TalkTimer.RandomTalkElapsedSeconds >= TalkTimer.RandomTalkIntervalSeconds && cantalk) return;
	
	local currenttime = Time.GetNowUnixEpoch();
	if (Save.Data.SnowAmount > 0)
	{
		
		local C = "";
		//Hoping that by checking for when the last dialogue ended, we can avoid the problem of the balloon staying open forever...
		//TODO ugh... this is gonna be weird when flakes don't fall every second. But maybe it's okay...?
		if (InMainMenu) C = "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen() && currenttime - TalkEndTime < 15) C = "\C";
		
		//Snow drifts
		local basetime = 300; //Going with 5 minutes if you have it set to the slowest snow speed
		if (currenttime - LastDriftTime >= (basetime / Save.Data.SnowAmount).Floor() && cantalk)
		{
			LastDriftTime = Time.GetNowUnixEpoch();
			
			//Using raise for these just so it'll break the balloon when desired...
			
			local count = SnowdriftScopes().length;
			local action = "new";
			if (count >= Save.Data.SnowDriftLimit) action = "increase";
			else if (count >= 5 && Random.GetIndex(0,3) == 0) action = "increase";
			
			if (action == "increase") return C + "\![raise,OnIncreaseSnowdrift]";
			else return C + "\![raise,OnSpawnSnowdrift]";
		}
		
		//Snowflakes
		//currenttime - LastFlakeTime >= Save.Data.SnowRate && 
		else if (cantalk)
		{
			LastFlakeTime = Time.GetNowUnixEpoch();
			
			return C + "\![raise,OnSpawnSnowflake]";
		}
	}
	else
	{
		if (FlakeCleanupLatch)
		{
			//Once every 10 seconds because if something goes wrong I don't want it to overwhelm... and ideally this should capture all flakes on the first go
			if (((currenttime - LastFlakeTime) % 10 == 0) && !BalloonIsOpen())
			{
				local cmd = "";
				for (local i = 100; i < 200; i++)
				{
					cmd += ",currentghost.scope({i}).animation.num";
				}
				return "\![get,property,OnSnowflakeCleanup@ActiveCheck" + cmd + "]";
			}
		}
	}
}

function OnSnowflakeCleanup@ActiveCheck
{
	FlakeCleanupLatch = false;
	local output = "";
	for (local i = 0; i < Shiori.Reference.length; i++)
	{
		if (Shiori.Reference[i] == "")
		{
			if (Surfaces["{i + 100}"] != -1) output += "\p[{i + 100}]\s[-1]";
		}
		else FlakeCleanupLatch = true; //If there's still an animation going, keep the latch set
	}
	return output;
}