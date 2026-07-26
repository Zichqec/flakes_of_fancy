function OnMainMenu(state)
{
	local m = "";
	if (BalloonIsOpen() && state != "init") m += "\C\![lock,balloonrepaint]\c";
	
	//Cleanup characters from display menu (this is also done in OnSecondChange to be certain)
	if (OpenMenu == "__DISPLAY_MENU__")
	{
		foreach (local p in Surfaces.Keys())
		{
			if (p >= 500) m += "\p[{p}]\c\b[-1]\s[-1]";
		}
	}
	
	m += "\0{b4}\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "{ColorAnchorAsChoice}";
	m += "\![__MAIN_MENU__]"; //Don't have SHIORI3FW.LastTalk in Aosora, so trying this...
	
	local snowamounts = SnowAmounts();
	
	m += "Snow amount:\n";
	
	foreach (local snow, i in snowamounts)
	{
		if (snow.amount == Save.Data.SnowAmount)
		{
			m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeSnowRate,{snow.amount}]{snow.label}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
		}
		else
		{
			m += "\_a[OnChangeSnowRate,{snow.amount}]{snow.label}\_a  ";
		}
		if (CurrentBalloon == "Thaw" && (i + 1) % 3 == 0) m += "\c[char,2]\n";
	}
	m += "\n\n";
	
	
	local snowdriftlimit = [
		0,
		5,
		10,
		15,
		25,
		35,
		50,
	];
	
	m += "Snowdrift limit:\n";
	
	foreach (local limit in snowdriftlimit)
	{
		if (limit == Save.Data.SnowDriftLimit)
		{
			m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeSnowdriftLimit,{limit}]{limit}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
		}
		else
		{
			m += "\_a[OnChangeSnowdriftLimit,{limit}]{limit}\_a  ";
		}
	}
	m += "\n\n";
	
	
	local snowdriftratemodifier = [
		{label: "Slow", rate: 1.5},
		{label: "Normal", rate: 1},
		{label: "Fast", rate: 0.5},
	];
	
	m += "Snowdrift accumulation modifier:\n";
	
	foreach (local modifier in snowdriftratemodifier)
	{
		if (modifier.rate == Save.Data.SnowDriftRateModifier)
		{
			m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeSnowDriftRateModifier,{modifier.rate}]{modifier.label}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
		}
		else
		{
			m += "\_a[OnChangeSnowDriftRateModifier,{modifier.rate}]{modifier.label}\_a  ";
		}
	}
	m += "\n\n";
	
	//Not implemented yet other than the menu clicky
	//Multi-display environments
	if (Monitor.length > 1) m += "\![*]\_a[OnDisplaySettings]Display selection\_a\n\n";
	
	m += "\![*]\_a[OnStats]Stats\_a\n";
	m += "\![*]\_a[OnClearMenu]Clear snow\_a\n";
	m += "\n";
	
	
	local talkrates = [
		{label: "Off", time: 0},
		{label: "1m", time: 60},
		{label: "3m", time: 180},
		{label: "5m", time: 300},
		{label: "10m", time: 600},
		{label: "15m", time: 900},
	];
	
	if (SnowmanScopes().length > 0)
	{
		m += "Talk rate:\n";
		
		foreach (local rate in talkrates)
		{
			if (rate.time == Save.Data.TalkInterval)
			{
				m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeTalkInterval,{rate.time}]{rate.label}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
			}
			else
			{
				m += "\_a[OnChangeTalkInterval,{rate.time}]{rate.label}\_a  ";
			}
		}
		m += "\n\n";
	}
	m += "\![*]\_a[OnCloseMainMenu]Done\_a";
	
	return m;
}

function OnChangeSnowRate
{
	Save.Data.SnowAmount = Shiori.Reference[0].ToNumber();
	local time = Time.GetNowUnixEpoch();
	LastFlakeTime = time;
	LastDriftTime = time;
	FlakeCleanupLatch = true;
	return OnMainMenu() + "\![embed,OnSendStats]";
}

function OnChangeSnowdriftLimit
{
	Save.Data.SnowDriftLimit = Shiori.Reference[0].ToNumber();
	return OnMainMenu;
}

function OnChangeSnowDriftRateModifier
{
	Save.Data.SnowDriftRateModifier = Shiori.Reference[0].ToNumber();
	return OnMainMenu;
}

function OnChangeTalkInterval
{
	Save.Data.TalkInterval = Shiori.Reference[0];
	TalkTimer.RandomTalkIntervalSeconds = Save.Data.TalkInterval;
	TalkTimer.RandomTalkElapsedSeconds = 0;
	
	return OnMainMenu;
}

function OnCloseMainMenu
{
	return "\0\b[-1]";
}

//TODO what remains to be done is to create an array to track which displays are turned on when set to custom and which are not. That needs to be saved somewhere and i need to think about it a bit to be sure i'm doing it right.
//Also, I need to set up these display indicator characters to clear when not needed, and make the snow actually obey the settings
function OnDisplaySettings
{
	DisplayIndicatorCleanupLatch = true;
	
	local m = "";
	m += "\C\![lock,balloonrepaint]\c";
	m += "\0{b4}\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "{ColorAnchorAsChoice}";
	m += "\![__DISPLAY_MENU__]";
	
	local monitorlist = "";
	for (local i = 0; i < Monitor.length; i++)
	{
		local monitor = Monitor[i];
		local X = monitor.left + (monitor.width / 2).Floor();
		local Y = monitor.top + (monitor.height / 2).Floor();
		
		m += "\p[{i + 500}]\c\![set,alpha,0]\![set,alignmenttodesktop,free]\s[10]\![move,--base=primaryscreen,--x={X},--y={Y}]";
		m += "\f[align,center]\n";
		m += "\f[height,+4]Display {i}\f[height,-4]\n";
		if (Save.Data.AllowedDisplays == "All") m += "(In use)";
		else if (Save.Data.AllowedDisplays == "Dynamic" && Save.Data.SakuraDisplay == i) m += "(In use)";
		else if (Save.Data.AllowedDisplays == "Custom")
		{
			if (Save.Data.CustomDisplays[i] == 1 ) m += "(In use)";
			else m += "(Not in use)";
			
			m += "\n{ColorAnchorAsChoice}";
			m += "\![*]\_a[OnToggleCustomDisplay,{i}]Toggle\_a";
		}
		else m += "(Not in use)";
		
		//This is for the later display in the sakura menu. Why set all of this twice?
		if (Save.Data.CustomDisplays[i] == 1) monitorlist += "\![*]{UnColorAnchorAsChoice}\f[underline,1]\_a[OnToggleCustomDisplay,{i}]Display {i}\_a\f[underline,0]{ColorAnchorAsChoice}\n";
		else monitorlist += "\![*]\_a[OnToggleCustomDisplay,{i}]Display {i}\_a\n";
	}
	
	local alloweddisplays = [
		"All",
		"Dynamic",
		"Custom",
	];
	
	m += "\0\f[align,center]";
	m += "{line} Display config {line}\n\n";
	m += "\f[align,left]";
	m += "\![*]\_a[OnMainMenu]Back\_a  \![*]\_a[OnCloseMainMenu]Done\_a\n\n";
	
	foreach (local display in alloweddisplays)
	{
		if (display == Save.Data.AllowedDisplays)
		{
			m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeAllowedDisplays,{display}]{display}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
		}
		else
		{
			m += "\_a[OnChangeAllowedDisplays,{display}]{display}\_a  ";
		}
	}
	
	m += "\n\n";
	
	if (Save.Data.AllowedDisplays == "Dynamic")
	{
		m += "(Active display changes to whichever one this menu object is on.)\n\n";
	}
	else if (Save.Data.AllowedDisplays == "Custom")
	{
		m += monitorlist;
	}
	
	return m;
}

function OnToggleCustomDisplay
{
	local i = Shiori.Reference[0].ToNumber();
	
	if (Save.Data.CustomDisplays[i] == 1) Save.Data.CustomDisplays[i] = 0;
	else Save.Data.CustomDisplays[i] = 1;
	
	CustomDisplayValidCheck();
	
	return OnDisplaySettings;
}

function OnChangeAllowedDisplays
{
	Save.Data.AllowedDisplays = Shiori.Reference[0];
	return OnDisplaySettings;
}

function OnStats
{
	local h = "\f[color,default.anchor]";
	local d = "\f[color,default]";
	local space = "\_l[@1em]";
	
	local m = "";
	m += "\C\![lock,balloonrepaint]\c";
	m += "\0{b4}\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "{ColorAnchorAsChoice}";
	m += "\![__STATS_MENU__]";
	
	m += "\0\f[align,center]";
	m += "{line} Stats {line}\n";
	m += "\f[align,left]";
	
	local snowflakemillions = (Save.Data.SnowflakesFallen / 1000000).Floor();
	local snowflakedecimal = ((Save.Data.SnowflakesFallen % 1000000) / 10000).Floor();
	if (snowflakedecimal < 10) snowflakedecimal = "0{snowflakedecimal}";
	
	m += "\f[bold,1]Snowflakes\f[bold,default]\n";
	m += "{space}{h}{snowflakemillions}.{snowflakedecimal}{d} million fallen\n";
	if (Save.Data.SnowflakesCaught > 0) m += "{space}{h}{Save.Data.SnowflakesCaught}{d} caught\n";
	m += "\n[half]";
	
	m += "\f[bold,1]Snowdrifts\f[bold,default]\n";
	m += "{space}{h}{Save.Data.SnowdriftsFormed}{d} gathered\n";
	m += "{space}{h}{Save.Data.SnowdriftsIncreased}{d} increased\n";
	m += "\n[half]";
	
	m += "\f[bold,1]Snowballs\f[bold,default]\n";
	m += "{space}{h}{Save.Data.SnowballsMade}{d} rolled\n";
	m += "\n[half]";
	
	if (Save.Data.MostConcurrentSnowmen > 0)
	{
		m += "\f[bold,1]Snowmen\f[bold,default]\n";
		m += "{space}{h}{Save.Data.SnowmenMade}{d} born\n";
		m += "{space}{h}{Save.Data.MostConcurrentSnowmen}{d} max record\n";
		if (Save.Data.NeedlePokes > 0) m += "{space}{h}{Save.Data.NeedlePokes}{d} poked\n";
	}
	m += "\n[half]";
	
	m += "\n";
	m += "\![*]\_a[OnMainMenu]Back\_a  \![*]\_a[OnCloseMainMenu]Done\_a";
	
	return m;
}

//TODO i should probably test this when there are hundreds of objects on screen because it was KIND OF SORT OF crashing SSP... but i think in normal use that's unlikely, as you will have 50 or fewer drifts, and probably way fewer of everything else unless you are very dedicated
//Still, testing would be good, because if you've filled up the screen then that's what this function is made for......... maybe I could break it into stages if needed? hm
//I could, perhaps, get rid of the "all" option... that would curb the worst of it. or get rid of all if it's more than 100 characters at once...? hmm
function OnClearMenu
{
	local m = "";
	m += "\C\![lock,balloonrepaint]\c";
	m += "\0{b4}\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "{ColorAnchorAsChoice}";
	m += "\![__CLEAR_MENU__]";
	
	m += "\0\f[align,center]";
	m += "{line} Clear snow {line}\n";
	m += "(Commands are run immediately)\n\n";
	m += "\f[align,left]";
	
	local snowdrifts = SnowdriftScopes().length;
	local snowballs = SnowballScopes().length;
	local snowmen = SnowmanScopes().length;
	
	//TODO i might be well advised to remove the numbers off here since otherwise i'll have to do a ton of checks to keep them up to date...
	m += "\![*]\_a[OnClearObjects,snowdrifts]Snowdrifts ({snowdrifts})\_a\n\n";
	m += "\![*]\_a[OnClearObjects,snowballs]Snowballs ({snowballs})\_a\n\n";
	m += "\![*]\_a[OnClearObjects,snowmen]Snowmen ({snowmen})\_a\n\n";
	m += "\![*]\_a[OnClearObjects,all]All ({snowdrifts + snowballs + snowmen})\_a\n\n";
	
	
	m += "\![*]\_a[OnMainMenu]Back\_a  \![*]\_a[OnCloseMainMenu]Done\_a";
	
	return m;
}

function OnClearObjects
{
	local selection = Shiori.Reference[0];
	
	local start = 200;
	local end = 499;
	
	if (selection == "snowdrifts")
	{
		end = 299;
	}
	else if (selection == "snowballs")
	{
		start = 300;
		end = 399;
	}
	else if (selection == "snowmen")
	{
		start = 400;
	}
	
	local output = "";
	for (local i = start; i < end + 1; i++)
	{
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] != -1) output += "\p[{i}]\s[-1]";
	}
	return "\C" + output + "\![timerraise,50,1,OnClearMenu]"; //Delay to give OnSurfaceChange a chance to catch up
}