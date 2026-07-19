function OnMainMenu(state)
{
	local m = "";
	if (BalloonIsOpen() && state != "init") m += "\C\![lock,balloonrepaint]\c";
	
	m += "\0\b[4,--fallback=2]\![quicksection,1]\![set,autoscroll,disable]\![no-autopause]";
	m += "\![__MAIN_MENU__]"; //Don't have SHIORI3FW.LastTalk in Aosora, so trying this...
	
	local snowamounts = SnowAmounts();
	
	m += "Snow amount:\n{ColorAnchorAsChoice}";
	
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
	
	m += "Snowdrift limit:\n{ColorAnchorAsChoice}";
	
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
	
	m += "Snowdrift accumulation modifier:\n{ColorAnchorAsChoice}";
	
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
	if (Monitor.length > 1) //Multi-display environments
	{
		local alloweddisplays = [
			"All displays",
			"Custom",
			"Follow menu heap",
		];
		
		m += "Snow generation on:\n{ColorAnchorAsChoice}";
		
		foreach (local display, i in alloweddisplays)
		{
			if (display == Save.Data.AllowedDisplays)
			{
				m += "{UnColorAnchorAsChoice}\f[underline,1]\_a[OnChangeAllowedDisplays,{display}]{display}\_a\f[underline,0]{ColorAnchorAsChoice}  ";
			}
			else
			{
				m += "\_a[OnChangeAllowedDisplays,{display}]{display}\_a  ";
			}
			if (CurrentBalloon == "Thaw" && (i + 1) % 2 == 0) m += "\c[char,2]\n";
		}
		m += "\n\n";
	}
	
	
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
		m += "Talk rate:\n{ColorAnchorAsChoice}";
		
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


function OnChangeAllowedDisplays
{
	Save.Data.AllowedDisplays = Shiori.Reference[0];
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