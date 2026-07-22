function OnMainMenu(state)
{
	local m = "";
	if (BalloonIsOpen() && state != "init") m += "\C\![lock,balloonrepaint]\c";
	
	//Cleanup characters from display menu (this is also done in OnSecondChange to be certain)
	if (InDisplayMenu)
	{
		foreach (p in Surfaces.Keys())
		{
			if (p >= 500) m += "\p[{p}]\b[-1]\s[-1]";
		}
	}
	
	m += "\0\b[4,--fallback=2]\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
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
	
	m += "\![*]\_a[OnStats]Stats\_a\n\n";
	
	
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
	
	m += "\![unlock,balloonrepaint]";
	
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
	m += "\0\b[4,--fallback=2]\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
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
	
	
	m += "\![unlock,balloonrepaint]";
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

function OnStats
{
	local h = "\f[color,default.anchor]";
	local d = "\f[color,default]";
	
	local m = "";
	m += "\C\![lock,balloonrepaint]\c";
	m += "\0\b[4,--fallback=2]\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "{ColorAnchorAsChoice}";
	m += "\![__MAIN_MENU__]"; //Don't have SHIORI3FW.LastTalk in Aosora, so trying this...
	
	m += "\0\f[align,center]";
	m += "{line} Stats {line}\n";
	m += "\f[align,left]";
	
	local snowflakemillions = (Save.Data.SnowflakesFallen / 1000000).Floor();
	local snowflakedecimal = ((Save.Data.SnowflakesFallen % 1000000) / 10000).Floor();
	if (snowflakedecimal < 10) snowflakedecimal = "0{snowflakedecimal}";
	m += "Snowflakes fallen: {h}{snowflakemillions}.{snowflakedecimal}{d} million\n";
	if (Save.Data.SnowflakesCaught > 0) m += "Snowflakes caught: {h}{Save.Data.SnowflakesCaught}{d}\n";
	m += "Accumulated drifts: {h}{Save.Data.SnowdriftsFormed + Save.Data.SnowdriftsIncreased}{d}\n"; //hmmm... TODO, unsure how I want to present this really
	m += "\_l[@1em]Individual: {h}{Save.Data.SnowdriftsFormed}{d}\n";
	m += "\_l[@1em]Increases: {h}{Save.Data.SnowdriftsIncreased}{d}\n";
	m += "Snowballs made: {h}{Save.Data.SnowballsMade}{d}\n";
	if (Save.Data.MostConcurrentSnowmen > 0)
	{
		m += "Snowmen made: {h}{Save.Data.SnowmenMade}{d}\n";
		m += "Most concurrent snowmen: {h}{Save.Data.MostConcurrentSnowmen}{d}\n";
	}
	
	m += "\n\n";
	m += "\![*]\_a[OnMainMenu]Back\_a  \![*]\_a[OnCloseMainMenu]Done\_a";
	
	m += "\![unlock,balloonrepaint]";
	return m;
}

function OnChangeAllowedDisplays
{
	Save.Data.AllowedDisplays = Shiori.Reference[0];
	return OnDisplaySettings;
}