//———————————————————— Snowflakes ————————————————————
function OnSpawnSnowflake
{
	local cmd = "";
	for (local i = 100; i < 200; i++)
	{
		cmd += ",currentghost.scope({i}).animation.num";
	}
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	
	output += "\![get,property,OnSpawnSnowflake@ActiveCheck" + cmd + "]";
	return output;
}

function OnSpawnSnowflake@ActiveCheck
{
	local output = "";
	local scopes = [];
	for (local i = 0; i < Shiori.Reference.length; i++)
	{
		//Chooses how many flakes to spawn based on the user's snow amount choice
		//This will need to be adjusted later if I add lighter options
		if (Shiori.Reference[i] == "")
		{
			if (scopes.length > Save.Data.SnowAmount)
			{
				if (Surfaces["{i + 100}"] != -1) output += "\p[{i + 100}]\s[-1]";
			}
			else scopes.Add(i + 100);
		}
	}
	
	if (scopes.length > 0)
	{
		if (InMainMenu) output = "\C\![__MAIN_MENU__]" + output;
		else if (BalloonIsOpen()) output = "\C" + output;
		
		for (local i = 0; i < scopes.length; i++)
		{
			local scope = scopes[i];
			
			output += "\p[{scope}]\![set,alpha,0]\s[1]";
			output += "\![get,property,OnSpawnSnowflake@WidthCheck,currentghost.scope({scope}).rect]";
			output += "\![embed,OnSpawnSnowflake@ChoosePosition,{scope},1]";
		}
	}
	return output;
}

//Sets a variable for use in a later function
function OnSpawnSnowflake@WidthCheck
{
	local rect = Shiori.Reference[0].Split(",");
	//Right - left
	FlakeWidth = abs(rect[2].ToNumber() - rect[0].ToNumber());
}

//This is separate because I think the different types of spawning are overlapping and causing a bug...
//Update: actually it was probably unnecessary to split this but i don't have time to undo that and test aaaaaa
//This might be the cause of drifts spawning partway off screen, try to track that down...
function OnSpawning@WidthCheck
{
	local rect = Shiori.Reference[0].Split(",");
	//Right - left
	NonFlakeWidth = abs(rect[2].ToNumber() - rect[0].ToNumber());
	Debug.WriteLine("Width determined: {NonFlakeWidth}");
}

function OnSpawnSnowflake@ChoosePosition
{
	local scope = Shiori.Reference[0];
	local surface = Shiori.Reference[1];
	
	//Select a monitor and a location on that monitor to spawn at
	local monitor = Monitor[Random.GetIndex(0,Monitor.length)];
	local leftbound = monitor.left;
	local position = Random.GetIndex(0,monitor.width - FlakeWidth);
	local X = leftbound + position;
	
	Save.Data.SnowflakesFallen++;
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	output += "\p[{scope}]\![move,--X={X},--base=primaryscreen]\s[{surface}]\![set,alpha,100]";
	return output;
}


//———————————————————— Snow drifts ————————————————————
//TODO snowdrifts are still spawning partially offscreen
function OnSpawnSnowdrift
{
	local scope = -1;
	for (local i = 200; i < 300; i++)
	{
		//Pick the first available scope
		if (Surfaces["{i}"] == -1 || !Surfaces.Contains("{i}"))
		{
			scope = i;
			break;
		}
	}
	
	if (scope != -1)
	{
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		output += "\p[{scope}]\![set,alpha,0]\s[2]\![bind,Snow drift stage,0,1]";
		//output += "\_w[50]"; //This is apparently the solution I used in Left Unattended to deal with the widths being wrong when initializing a new item........ this feels messy. I now know that this happens because when you use an alpha command (or move command, etc) with no surface set, it initializes the surface as 10, which makes sense. The problem is that it then apparently does not update fast enough when I choose a surface after that. I'm unsure if there's anything to be done for this problem...? Although if I could check the width of specific surfaces instead of the current surface, that'd be sick... hm! TODO
		output += "\![get,property,OnSpawning@WidthCheck,currentghost.scope({scope}).rect]";
		output += "\![embed,OnSpawnSnowdrift@ChoosePosition,{scope},2]";
		return output;
	}
}

//split this so i can embed stats thing
function OnSpawnSnowdrift@ChoosePosition
{
	local scope = Shiori.Reference[0];
	local surface = Shiori.Reference[1];
	
	//Select a monitor and a location on that monitor to spawn at
	local monitor = Monitor[Random.GetIndex(0,Monitor.length)];
	local leftbound = monitor.left;
	local position = Random.GetIndex(0,monitor.width - NonFlakeWidth);
	local X = leftbound + position;
	Debug.WriteLine("-------");
	Debug.WriteLine("NonFlakeWidth: {NonFlakeWidth}");
	Debug.WriteLine("monitor.width: {monitor.width}");
	Debug.WriteLine("position: {position}");
	Debug.WriteLine("leftbound: {leftbound}");
	Debug.WriteLine("X: {X}");
	Debug.WriteLine("");
	
	Save.Data.SnowdriftsFormed++;
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	output += "\p[{scope}]\s[{surface}]\![move,--X={X},--base=primaryscreen]\![set,alpha,100,500]\![embed,OnSendStats]";
	return output;
}

function OnIncreaseSnowdrift
{
	local eligible = [];
	local depths = SnowdriftDepths();
	for (local i = 200; i < 300; i++)
	{
		//It's cleaner to check for 2 instead, because if it's not 2 then something is wrong and increasing the drift will not help...
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] == 2 && depths[i - 200] < Save.Data.SnowDriftStageCount - 1)
		{
			eligible.Add(i);
		}
	}
	
	if (eligible.length > 0)
	{
		local scope = Random.Select(eligible);
		local height = depths[scope - 200];
		
		//The stat change for increasing snowdrifts is over in OnDressupChanged
		
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		output += "\p[{scope}]\![bind,Snow drift stage,{height + 1},1]";
		return output;
	}
}

//This one is for making snowballs
function OnSnowDriftPos
{
	local rect = Shiori.Reference[0].Split(",");
	local left = rect[0].ToNumber();
	local right = rect[2].ToNumber();
	local width = abs(right - left);
	local center = right - (width /  2).Floor();
	
	SnowDriftPos = {left: left, right: right, center: center, width: width};
}

//———————————————————— Snowballs ————————————————————
//TODO there was an odd bug here for a bit where i rolled up snowballs but they appeared in the wrong places... no idea why, investigate later?
function OnMakeSnowBall
{
	local scope = -1;
	for (local i = 300; i < 400; i++)
	{
		if (Surfaces["{i}"] == -1 || !Surfaces.Contains("{i}"))
		{
			scope = i;
			break;
		}
	}
	
	if (scope != -1)
	{
		Save.Data.SnowballsMade++;
		
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		output += "\p[{scope}]\![set,alpha,0]\s[3]";
		output += "\![get,property,OnSpawning@WidthCheck,currentghost.scope({scope}).rect]";
		output += "\![embed,OnSpawnSnowBall@ChoosePosition,{scope},{Shiori.Reference[0]}]";
		return output;
	}
}

function OnSpawnSnowBall@ChoosePosition
{
	local snowballscope = Shiori.Reference[0];
	local snowdriftscope = Shiori.Reference[1];
	
	local X = SnowDriftPos.center - (NonFlakeWidth / 2).Floor();
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	output += "\p[{snowdriftscope}]\s[-1]\p[{snowballscope}]\![set,alignmenttodesktop,bottom]\![move,--X={X},--base=primaryscreen]\s[3]\![set,alpha,100]\![set,alignmenttodesktop,free]\![embed,OnSendStats]";
	return output;
}


//———————————————————— Snowmen ————————————————————
function OnSpawnSnowman(p)
{
	local scope = -1;
	for (local i = 400; i < 500; i++)
	{
		if (Surfaces["{i}"] == -1 || !Surfaces.Contains("{i}"))
		{
			scope = i;
			break;
		}
	}
	
	if (scope != -1)
	{
		Save.Data.SnowmenMade++;
		//The new scope isn't set until after this event, so adding 1 here gets the accurate count
		local snowmancount = SnowmanScopes().length + 1;
		if (snowmancount > Save.Data.MostConcurrentSnowmen) Save.Data.MostConcurrentSnowmen = snowmancount;
		
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		output += "\p[{scope}]\![set,alpha,0]\s[4]";
		output += "\![get,property,OnSpawning@WidthCheck,currentghost.scope({scope}).rect]";
		output += "\![get,property,OnSpawnSnowman@WidthCheck,currentghost.scope({p[0]}).rect,currentghost.scope({p[1]}).rect,currentghost.scope({p[2]}).rect]";
		output += "\![embed,OnSpawnSnowman@Move,{p[0]},{p[1]},{p[2]},{scope}]";
		if (snowmancount >= 12 && !Save.Data.ProgrammerArtUnlocked) //TODO I haven't tested this since I added the local variable
		{
			Save.Data.ProgrammerArtUnlocked = true;
			output += "\![set,property,currentghost.shelllist(Programmer art).menu,menu]";
			output += "\_s[";
			foreach (local snowman in SnowmanScopes())
			{
				output += "{snowman},";
			}
			output += "{scope}]";
			output += SnowDozenTalk();
			output += "\_s";
		}
		return output;
	}
}

function OnSpawnSnowman@WidthCheck
{
	local ref0 = Shiori.Reference[0].Split(",");
	local ref1 = Shiori.Reference[1].Split(",");
	local ref2 = Shiori.Reference[2].Split(",");
	
	local left = ref0[0].ToNumber();
	if (ref1[0].ToNumber() < left) left = ref1[0].ToNumber();
	if (ref2[0].ToNumber() < left) left = ref2[0].ToNumber();
	
	local right = ref0[2].ToNumber();
	if (ref1[2].ToNumber() > right) right = ref1[2].ToNumber();
	if (ref2[2].ToNumber() > right) right = ref2[2].ToNumber();
	
	local width = abs(right - left);
	AllTogetherCenter = right - (width /  2).Floor();
}

function OnSpawnSnowman@Move
{
	//TODO for some reason the snowman doesn't appear in the center of the snowballs properly like it should even though i have triple checked... I'll come back to this
	local X = AllTogetherCenter - (NonFlakeWidth / 2).Floor();
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	output += "\p[{Shiori.Reference[3]}]\![move,--X={X},--base=primaryscreen]\s[4]\![set,alpha,100]\p[{Shiori.Reference[0]}]\s[-1]\p[{Shiori.Reference[1]}]\s[-1]\p[{Shiori.Reference[2]}]\s[-1]\![embed,OnSendStats]"; // + "{AllTogetherCenter}, {NonFlakeWidth} / 2 = {(NonFlakeWidth / 2).Floor()}, together {X}";
	return output;
}
//TODO after making a snowman, the count of snowballs in the commu event is incorrect... hm! It updated later, but...