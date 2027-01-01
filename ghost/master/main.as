/*
Known bugs that I haven't been able to fix because they're fiddly (or possibly SSP-side issues):

- When Spectre talks through this ghost, it breaks the menu, and then sometimes (but not always) the menu will come back up (if it is snowing).
- Sometimes snowmen are invisible when they spawn. This may be because I'm spawning them via input box, which I should not do. It also seemed like they may have become invisible after hitting Ctrl-Shift-F12, but I doubt it. (Surface restore can't be used to fix invisible snowmen because it would get cut off by snowflakes. Maybe some solution can be found?)
- Sometimes it gets stuck in a loop of trying to clean up snowflakes that are not detected as having finished their aniamtions. This is almost certainly an SSP-side issue, but I can't figure out how to replicate it on command, it just happens randomly. Tentatively, this might have been fixed incidentally by a recent SSP update...? 2026-12-04
- Sometimes, but not always, the clear snow menu doesn't update its numbers after clearing snow. Even when I clicked the buttons multiple times. Once I reloaded the ghost, it seemed to work fine? But it came back after a while. Maybe to do with long sessions? Maybe I just need to restart my computer?
- Changing the time via the time machine (specifically I was setting it in the past) makes snowfall stop until I change the values, or possibly just until I trigger the OnSendStats event? I noticed this after adding a latch for the top of the hour. I'm not sure why it happens and kind of don't care unless it becomes a bigger issue.
*/


//———————————————————— Boot ————————————————————
function OnAosoraDefaultSaveData
{
	Save.Data.SnowAmount = 1;
	Save.Data.SnowdriftLimit = 10;
	Save.Data.SnowdriftRateModifier = 1;
	Save.Data.TalkInterval = 300;
	Save.Data.SnowdriftHeight = {};
	Save.Data.SnowdriftStageCount = 0; //This is like length, it's a count-of not a 0-indexed list (but it starts at 0 here because we add to it elsewhere)
	Save.Data.AllowedDisplays = "All";
	Save.Data.CustomDisplays = [1];
	Save.Data.SakuraDisplay = 0;
	Save.Data.SnowflakesFallen = 0;
	Save.Data.SnowflakesCaught = 0;
	Save.Data.SnowdriftsFormed = 0;
	Save.Data.SnowdriftsIncreased = 0;
	Save.Data.SnowballsMade = 0;
	Save.Data.SnowmenMade = 0;
	Save.Data.MostConcurrentSnowmen = 0;
	Save.Data.NeedlePokes = 0;
	Save.Data.SnowdriftsRemoved = 0;
	Save.Data.SnowballsRemoved = 0;
	Save.Data.SnowmenRemoved = 0;
}

function OnAosoraLoad
{
	LastFlakeTime = Time.GetNowUnixEpoch();
	LastDriftTime = Time.GetNowUnixEpoch();
	LastStatsMenuTime = Time.GetNowUnixEpoch();
	Monitor = [];
	Surfaces = {};
	stroke = 0;
	TalkTimer.RandomTalkIntervalSeconds = Save.Data.TalkInterval;
	TalkTimer.RandomTalk = OnTimedTalk;
	LastScope = -1;
	TalkEndTime = Time.GetNowUnixEpoch();
	TalkLatch = false;
	OpenMenu = "";
	ShellChangeStatsLatch = false;
	CheckShellLockLatch = true;
	FlakeCleanupLatch = true; //It is safer to set this to true than to false, because if it's true when it doesn't need to be it will run once ONLY if the snow is off, but if it's false when it doesn't need to be it will never run
	DisplayIndicatorCleanupLatch = true; //As above, so below...
	SpecificScopeTalkLatch = false;
	SnowdriftStageCountLatch = true;
	SendHourStatsLatch = false;
	CustomDisplayValidCheck();
	ChainTalkQueue = [];
}

function OnInitialize
{
	if (Shiori.Reference[0] != "reload")
	{
		Surfaces.Clear();
		Save.Data.SnowdriftHeight.Clear(); //This wouldn't be Save.Data, except that if you reload SHIORI and not the shell, it gets emptied and causes nans... it's literally only being saved for my convenience here
	}
}

function OnBoot
{
	local output = "";
	if (!ProgrammerArtUnlocked()) output += "\![set,property,currentghost.shelllist(Programmer art).menu,hidden]";
	output += "\1\s[-1]\0\s[0]\p[200]\![set,alpha,0]\s[2]\s[-1]\![set,alpha,100]\![reload,shell]"; //Doing it by reloading the shell is janky... but it IS working........
	return output;
}


//———————————————————— Talk control ————————————————————
//The below calls this one, and this one does the actual call to randomtalk...
function OnTimedTalk
{
	local scopes = SnowmanScopes();
	
	if (scopes.length > 0)
	{
		TalkEndTime = Time.GetNowUnixEpoch(); //Set this here too to prevent possible leakage if dialogues happen at just the wrong time...
		TalkLatch = true;
		
		local dialogue = "";
		if (ChainTalkQueue.length > 0)
		{
			//The scope in this case is set talk-side by LastScope
			dialogue = Reflection.Get("{ChainTalkQueue[0]}")();
			ChainTalkQueue.Remove(0);
		}
		else
		{
			if (Hivemind())
			{
				dialogue = Reflection.Get("HivemindTalk")();
				dialogue = dialogue.Replace("\0","\_s[{PickAllSnowmen}]{SnowFont}");
			}
			else
			{
				//If a scope has NOT been sent by the mouse click event, select a new one at random
				if (!SpecificScopeTalkLatch) LastScope = Random.Select(scopes);
	
				dialogue = Reflection.Get("RandomTalk")(LastScope);
				dialogue = dialogue.Replace("\0","\p[{LastScope}]");
			}
		}
		
		SpecificScopeTalkLatch = false;
		LastTalk = dialogue;
		return LastTalk;
	}
	else
	{
		ChainTalkQueue.Clear();
		TalkLatch = false;
	}
}

function OnAITalk(scope)
{
	if (!scope.IsNull()) LastScope = scope;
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

function ghostver
{
	return "1.1.0";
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
		{label: "Winter soundscape", url: "https://mynoise.net/NoiseMachines/winterSoundscapeGenerator.php?l=27340000000000310024&a=1&am=s&title=Winter%20Walk"},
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
	
	//I'm not a fan of this system. Normally I would do this with SHIORI3FW.LastTalk, but I couldn't think of another way to do it here... but I feel like I've forgotten something obvious.
	OpenMenu = "";
	if (talkstr.Contains("\![__MAIN_MENU__]")) OpenMenu = "__MAIN_MENU__";
	if (talkstr.Contains("\![__DISPLAY_MENU__]")) OpenMenu = "__DISPLAY_MENU__";
	if (talkstr.Contains("\![__CLEAR_MENU__]")) OpenMenu = "__CLEAR_MENU__";
	if (talkstr.Contains("\![__STATS_MENU__]")) OpenMenu = "__STATS_MENU__";
	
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
	if (Shiori.Reference[0].Contains("\![__DISPLAY_MENU__]")) return "\C\![raise,OnDisplaySettings]"; //This exception is here because otherwise the additional balloons close out
	else if (Shiori.Reference[0].Contains("\![{OpenMenu}]")) return "\C\![set,autoscroll,disable]\![{OpenMenu}] \c[char,1]";
	else if (Shiori.Reference[0].Contains("\![__CHOICES__]")) return "\C\![set,autoscroll,disable]\p[{LastScope}]\![__CHOICES__] \c[char,1]";
}

//These have to be cleared when restoring, otherwise they get stuck
//i was going to have OnShellChanged here, but that seems to kill everything but the main surface...??? weird. but it seems to be working fine without, so...
function OnWindowStateRestore //, OnShellChanged
{
	local snowflakes = "";
	for (local i = 100; i < 200; i++)
	{
		snowflakes += "\p[{i}]\s[-1]";
	}
	return snowflakes + "\1\s[-1]\0\s[0]";
}

function OnShellChanging
{
	Save.Data.SnowdriftStageCount = 0; //This will be empty for a bit if you change shells and OnNotifyDressupInfo doesn't immediately kick in after... but that's better than it sending incorrect info I think. Note that this event happens before OnNotifyDressupInfo, and OnShellChanged happens after
	SnowdriftStageCountLatch = true;
}

function OnShellChanged
{
	//return "\![embed,OnSendStats]";
	ShellChangeStatsLatch = true;
}


//———————————————————— Snow control ————————————————————
//Remove/catch snowflakes
function OnMouseClick, OnMouseDragStart
{
	if (Shiori.Reference[3] >= 100 && Shiori.Reference[3] < 200)
	{
		Save.Data.SnowflakesCaught++;
		
		local output = "";
		output += KeepBalloonOpen();
		output += "\p[{Shiori.Reference[3]}]\s[-1]";
		output += UpdateDynamicMenus();
		return output;
	}
}

//Remove snowflakes, snowdrifts, snowballs, snowmen
function OnMouseDoubleClick
{
	if (Shiori.Reference[3] == 0 && Shiori.Reference[5] == 0) return OnMainMenu("init");
	else if (Shiori.Reference[3] >= 100 && Shiori.Reference[3] < 200)
	{
		Save.Data.SnowflakesCaught++;
		return "\p[{Shiori.Reference[3]}]\s[-1]";
	}
	else if (Shiori.Reference[3] >= 200 && Shiori.Reference[3] < 500)
	{
		if (Shiori.Reference[3] == LastScope) ChainTalkQueue.Clear();
		
		if (Shiori.Reference[3] >= 200 && Shiori.Reference[3] < 300) Save.Data.SnowdriftsRemoved++;
		else if (Shiori.Reference[3] >= 300 && Shiori.Reference[3] < 400) Save.Data.SnowballsRemoved++;
		else if (Shiori.Reference[3] >= 400 && Shiori.Reference[3] < 500) Save.Data.SnowmenRemoved++;
		
		local output = "";
		output += "\p[{Shiori.Reference[3]}]\s[-1]";
		//Length minus 1 will be the amount we want, but this will not have updated until the script runs, so checking for 12 is correct and ensures this doesn't run for lower amounts
		if (SnowmanScopes().length == 12) output +=  ExitHivemindState(Shiori.Reference[3]) + DelayedStateUpdate();
		else
		{
			output = KeepBalloonOpen() + output; //If we have this like normal it makes the hivemind break dialogues be weird
			output += "{DelayedStateUpdate}"; //One has to wonder why I write some function calls one way and others another way... some difference in how I'm thinking about them. Fascinating. | This was written before I adjusted the structure of this check and added a second one up there
			output += UpdateDynamicMenus();
		}
		return output;
	}
}

function ExitHivemindState(exclude)
{
	local scopes = Pick12Snowmen(Random.GetIndex(3,6));
	
	//Kind of a redundant check, but you know...
	if (scopes.length > 0)
	{
		ResetBalloonTimeout();
		local output = "";
		
		foreach (local scope in scopes)
		{
			if (scope == exclude) continue;
			output += "\p[{scope}]{HiveExit}";
		}
		
		return output;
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
			output += KeepBalloonOpen();
			output += "\![get,property,OnSnowdriftPos,currentghost.scope({Shiori.Reference[3]}).rect]";
			output += "\![embed,OnMakeSnowBall,{Shiori.Reference[3]}]";
			return output;
		}
		else if (Shiori.Reference[3] >= 400 && Shiori.Reference[3] < 500) //Make snowmen talk. Would another action be better...?
		{
			if (Shiori.Reference[3] != LastScope) ChainTalkQueue.Clear();
			SpecificScopeTalkLatch = true;
			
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
	local reference = Shiori.Reference[0].Split((1).ToAscii());
	local overlaps = []; //Temporary list of all the overlapping scopes
	local scopes = []; //Final scopes to remove
	
	//Avoids a runtime error...
	if (Shiori.Reference[0].length == 0) return;
	
	foreach (local ref in reference)
	{
		local snowball = ref.Split("-");
		snowball[0] = snowball[0].ToNumber();
		snowball[1] = snowball[1].ToNumber();
		
		//Ignore any overlaps that are not snow balls (not in the 300 range)
		if ((snowball[0] >= 300 && snowball[0] < 400) && (snowball[1] >= 300 && snowball[1] < 400))
		{
			//All we have to do is find an existing overlap, and if this matches at least one of the numbers, then we have a chain of 3 (because we already filtered out any non-snowballs)
			foreach (local overlap in overlaps)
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
	if (ShellChangeStatsLatch) return "{KeepBalloonOpen}\![embed,OnSendStats]";
	
	if (CheckShellLockLatch) return "{KeepBalloonOpen}\![embed,OnLockShell]";
	
	if (TalkLatch && !cantalk) TalkEndTime = Time.GetNowUnixEpoch();
	else TalkLatch = false;
	
	//This check is the conditions for a randomtalk happening. This is necessary because otherwise snowflake spawns block the talking... oopsie
	//This is janky and ideally I'd be able to replace it later... we'll see
	if (Save.Data.TalkInterval > 0 && TalkTimer.RandomTalkElapsedSeconds >= TalkTimer.RandomTalkIntervalSeconds && cantalk && OpenMenu == "") return;
	
	local currenttime = Time.GetNowUnixEpoch();
	if (Save.Data.SnowAmount > 0)
	{
		local output = "";
		//Hoping that by checking for when the last dialogue ended, we can avoid the problem of the balloon staying open forever...
		if (currenttime - TalkEndTime < 15 || OpenMenu != "") output = KeepBalloonOpen();
		
		//Snowdrifts
		//This works but maybe could use rebalancing?
		local basetime = 300; //Going with 5 minutes if you have it set to the slowest snow speed
		local drifttime = basetime * Save.Data.SnowdriftRateModifier;
		if (currenttime - LastDriftTime >= (drifttime / Save.Data.SnowAmount).Floor() && cantalk)
		{
			LastDriftTime = Time.GetNowUnixEpoch();
			
			//Using raise for these just so it'll break the balloon when desired...
			
			local count = SnowdriftScopes().length;
			local action = "new";
			if (count >= Save.Data.SnowdriftLimit) action = "increase";
			else if (count >= 5 && Random.GetIndex(0,3) == 0) action = "increase";
			
			if (action == "increase") return output + "\![raise,OnIncreaseSnowdrift]";
			else return output + "\![raise,OnSpawnSnowdrift]";
		}
		
		if (OpenMenu == "__STATS_MENU__" && currenttime - LastStatsMenuTime >= 30) return output + UpdateDynamicMenus();
		
		//Snowflakes
		//(currenttime - LastFlakeTime >= Save.Data.SnowAmount && cantalk) //This is backwards for what I want, this only works if we want multiple seconds between all flakes
		//Time difference x amount of snowflake. If amount of snowflake is less than 1, then it will take multiple seconds to add up to 1, in theory
		else if (((currenttime - LastFlakeTime) + 1) * Save.Data.SnowAmount > 1 && cantalk)
		{
			LastFlakeTime = Time.GetNowUnixEpoch();
			
			//This should not be sent if a drift is made, because that will cause stats to be sent anyway
			if (SendHourStatsLatch) output += "\![embed,OnSendStats]";
			
			return output + "\![raise,OnSpawnSnowflake]";
		}
	}
	else
	{
		//This is above flake cleanup because flake cleanup can get stuck. TODO move later if that gets fixed.
		if (SendHourStatsLatch) return "\![embed,OnSendStats]";
		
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
		
		//Clean up all p500+ characters. These characters are used in the display settings menu, and should be cleaned up after as soon as possible.
		if (DisplayIndicatorCleanupLatch)
		{
			if (!BalloonIsOpen())
			{
				DisplayIndicatorCleanupLatch = false;
				local output = "";
				foreach (local p in Surfaces.Keys())
				{
					if (p >= 500) output += "\p[{p}]\s[-1]";
				}
				return output;
			}
		}
	}
}

function OnLockShell
{
	CheckShellLockLatch = false;
	if (!ProgrammerArtUnlocked())
	{
		local output = "";
		output += KeepBalloonOpen();
		output += "\![set,property,currentghost.shelllist(Programmer art).menu,hidden]";
		return output;
	}
}

//??? for some reason i spotted this in the script log firing every 10 seconds??? maybe something got stuck on???
//It might be an issue on SSP's end, sometimes one or two characters get stuck claiming to be in an animation, even though the animation has ended. Just a normal flake falling animation. If I can figure out what causes this I could report it...
//Changing shells cleared it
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
		else
		{
			if (IsDebugMode) output += "\![ Flake cleanup stuck on {i} : {i + 100} | {Shiori.Reference[i]} ]";
			FlakeCleanupLatch = true; //If there's still an animation going, keep the latch set
		}
	}
	return output;
}