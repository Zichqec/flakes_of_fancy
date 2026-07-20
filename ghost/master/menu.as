function OnMainMenu(state)
{
	local m = "";
	if (BalloonIsOpen() && state != "init") m += "\C\![lock,balloonrepaint]\c";
	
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
	m += "\![__MAIN_MENU__]"; //Don't have SHIORI3FW.LastTalk in Aosora, so trying this...
	
	for (local i = 0; i < Monitor.length; i++)
	{
		local monitor = Monitor[i];
		local X = monitor.left + (monitor.width / 2).Floor();
		local Y = monitor.top + (monitor.height / 2).Floor();
		
		m += "\p[{i + 500}]\c\![set,alpha,0]\![set,alignmenttodesktop,free]\s[10]\![move,--base=primaryscreen,--x={X},--y={Y}]";
		m += "\f[align,center]";
		m += "\f[height,+4]Display {i}\f[height,-4]\n";
		if (Save.Data.AllowedDisplays == "All") m += "(In use)";
		else if (Save.Data.AllowedDisplays == "Dynamic" && Save.Data.SakuraDisplay == i) m += "(In use)";
		//else if (Save.Data.AllowedDisplays == "Custom") //add more to this check later
		else m += "(Not in use)";
	}
	
	local alloweddisplays = [
		"All",
		"Dynamic",
		"Custom",
	];
	
	m += "\0\f[align,center]";
	m += "{line} Display config {line}\n\n";
	m += "\f[align,left]";
	
	foreach (local display, i in alloweddisplays)
	{
		if (display == Save.Data.AllowedDisplays)
		{
			m += "\![*]{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeAllowedDisplays,{display}]{display}\_a\f[underline,0]{ColorAnchorAsChoice}";
		}
		else
		{
			m += "\![*]\_a[OnChangeAllowedDisplays,{display}]{display}\_a";
		}
		if (display == "Dynamic") m += "\n\f[color,disable](Active display changes to whichever one this menu object is on.)\f[color,default]";
		m += "\n\n";
	}
	
	m += "\n\n";
	
	m += "\![*]\_a[OnMainMenu]Back\_a";
	
	m += "\![unlock,balloonrepaint]";
	return m;
}

function OnSetCustomDisplays
{
	
}

function OnChangeAllowedDisplays
{
	Save.Data.AllowedDisplays = Shiori.Reference[0];
	return OnDisplaySettings;
}