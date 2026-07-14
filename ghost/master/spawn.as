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
			//Select a random dressup
			local rand = Random.GetIndex(0,SnowFlakeVariants.length);
			local variant = SnowFlakeVariants[rand];
		
			local scope = scopes[i];
			
			local bind = "bind-noevent";
			if (SnowFlakeVariantLatch) bind = "bind";
		
			output += "\p[{scope}]\![set,alpha,0]\s[1]\![{bind},Snowflake variant,{variant},1]";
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
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	//TODO there's an issue where sometimes it spawns a flake and repeatedly fades it in... but that might be because I was messing with timerraise
	output += "\p[{scope}]\![move,--X={X},--base=primaryscreen]\s[{surface}]\![set,alpha,100]";
	return output;
}


//———————————————————— Snow drifts ————————————————————
function OnSnowDriftPos
{
	local rect = Shiori.Reference[0].Split(",");
	local left = rect[0].ToNumber();
	local right = rect[2].ToNumber();
	local width = abs(right - left);
	local center = right - (width /  2).Floor();
	
	SnowDriftPos = {left: left, right: right, center: center, width: width};
}

//split this so i can embed stats thing
function OnSpawnSnowdrift@ChoosePosition
{
	local scope = Shiori.Reference[0];
	local surface = Shiori.Reference[1];
	
	//Select a monitor and a location on that monitor to spawn at
	local monitor = Monitor[Random.GetIndex(0,Monitor.length)];
	local leftbound = monitor.left;
	local position = Random.GetIndex(0,monitor.width - FlakeWidth);
	local X = leftbound + position;
	
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	//TODO there's an issue where sometimes it spawns a flake and repeatedly fades it in... but that might be because I was messing with timerraise
	output += "\p[{scope}]\![move,--X={X},--base=primaryscreen]\s[{surface}]\![set,alpha,100,500]\![embed,OnSendStats]";
	return output;
}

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
		//Choose a random dressup
		local rand = Random.GetIndex(0,SnowDriftVariants.length);
		local variant = SnowDriftVariants[rand];
	
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		output += "\p[{scope}]\![set,alpha,0]\s[2]\![bind,Snow drift variant,{variant},1]\![bind,Snow drift stage,0,1]";
		output += "\![get,property,OnSpawning@WidthCheck,currentghost.scope({scope}).rect]";
		output += "\![embed,OnSpawnSnowdrift@ChoosePosition,{scope},2]";
		return output;
	}
}

function OnIncreaseSnowdrift
{
	local eligible = [];
	for (local i = 200; i < 300; i++)
	{
		//TODO I don't know why it checks SnowDriftHeight.length here, I think I was intending to check if it's reached the maximum height? But that's not what this check would do. Will need to adjust the dressup info gathering code to get this set properly...
		//(Surfaces.Contains("{i}") && Surfaces["{i}"] != -1)
		//Ok, so this check was DEFINITELY wrong from the start, but I never noticed because it was bumping into undefined behavior where if you set it to a dressup that doesn't exist it just won't change it. That's helpful, but it's not good to rely on undefined behavior, so I will change it.
		//This could explain some of the oddness around drifts...
		//Debug.WriteLine("Surfaces[`{i}`]: {Surfaces[`{i}`]}");
		//Debug.WriteLine("SnowDriftHeight[`{i}`]: {SnowDriftHeight[`{i}`]}");
		//Debug.WriteLine("SnowDriftStageCount - 1: {SnowDriftStageCount - 1}");
		//For some reason, at one point, p270 was set to 10 and I have no idea why.
		//It's cleaner to check for 2 instead, because if it's not 2 then something is wrong and increasing the drift will not help...
		if (Surfaces.Contains("{i}") && Surfaces["{i}"] == 2 && SnowDriftHeight["{i}"] < SnowDriftStageCount - 1)
		{
			//Debug.WriteLine("Added {i}!!!");
			eligible.Add(i);
		}
	}
	Debug.WriteLine("eligible.length: {eligible.length}");
	if (eligible.length > 0)
	{
		local scope = Random.Select(eligible);
		local height = SnowDriftHeight["{scope}"];
		
		//TODO for some reason, this puts out nan sometimes. but not always. why.
		Debug.WriteLine("scope: {scope}");
		Debug.WriteLine("height: {height}");
		Debug.WriteLine("height + 1: {height + 1}");
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		//TODO for some reason the final send stats when increasing the last drift to the last stage lags behind. Maybe the whole thing lags behind by one?
		output += "\p[{scope}]\![bind,Snow drift stage,{height + 1},1]\![embed,OnSendStats]";
		return output;
	}
}


//———————————————————— Snowballs ————————————————————
//TODO I haven't... tested what happens if you make more than 100 snowballs lol. I should probably add some sort of protection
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
		//Choose a random dressup
		local rand = Random.GetIndex(0,SnowBallVariants.length);
		local variant = SnowBallVariants[rand];
	
		local output = "";
		if (InMainMenu) output += "\C\![__MAIN_MENU__]";
		else if (BalloonIsOpen()) output += "\C";
		
		output += "\p[{scope}]\![set,alpha,0]\s[3]\![bind,Snow ball variant,{variant},1]";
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
	
	//Select a random dressup
	local rand = Random.GetIndex(0,SnowManVariants.length);
	local variant = SnowManVariants[rand];
	
	local output = "";
	if (InMainMenu) output += "\C\![__MAIN_MENU__]";
	else if (BalloonIsOpen()) output += "\C";
	
	output += "\p[{scope}]\![set,alpha,0]\s[4]\![bind,Snowman variant,{variant},1]";
	output += "\![get,property,OnSpawning@WidthCheck,currentghost.scope({scope}).rect]";
	output += "\![get,property,OnSpawnSnowman@WidthCheck,currentghost.scope({p[0]}).rect,currentghost.scope({p[1]}).rect,currentghost.scope({p[2]}).rect]";
	output += "\![embed,OnSpawnSnowman@Move,{p[0]},{p[1]},{p[2]},{scope}]";
	if (SnowmanScopes().length >= 11 && !Save.Data.ProgrammerArtUnlocked)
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