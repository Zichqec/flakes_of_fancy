talk RandomTalk(p)
{
	%{ ChainTalkQueue = ["Chain_VolumeWarning1", "Chain_VolumeWarning2"]; }
	\b[0]HELLO!! ARE YOU THERE!! MY EYES DON'T WORK!! I NEED NEW ONES!!
}

talk Chain_VolumeWarning1
{
	{Chain}\b[0]THIS IS A JOKE!! MY EYES HAVE NOT CHANGED IN FORM OR FUNCTION!! DID YOU LAUGH!!
}

talk Chain_VolumeWarning2
{
	{Chain}\b[0]HOW DO I TURN THE VOLUME BACK DOWN!!
}

talk RandomTalk(p)
{
	%{ ChainTalkQueue = ["Chain_FaceThing"]; }
	\b[2]What's this thing on my face?\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnFaceThing1,{p}]\![*] Your eyes\_a\n[half]
	\_a[OnFaceThing1,{p}]\![*] Your nose\_a\n[half]
	\_a[OnFaceThing1,{p}]\![*] Your mouth\_a
}

talk OnFaceThing1
{
	%{ ChainTalkQueue = ["Chain_FaceThing"]; }
	%{ local p = Shiori.Reference[0]; }
	\p[{p}]\b[2]No, not that. The other thing.\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnFaceThing2,{p}]\![*] Your eyes\_a\n[half]
	\_a[OnFaceThing2,{p}]\![*] Your nose\_a\n[half]
	\_a[OnFaceThing2,{p}]\![*] Your mouth\_a
}

talk OnFaceThing2
{
	%{ ChainTalkQueue.Clear(); }{ResetBalloonTimeout}
	\p[{Shiori.Reference[0]}]\b[0]I don't like that name. Make a new one.
}

talk OnFaceThing2
{
	%{ ChainTalkQueue.Clear(); }{ResetBalloonTimeout}
	\p[{Shiori.Reference[0]}]\b[0]Oh. Ew. I want something different.
}

talk OnFaceThing2
{
	%{ ChainTalkQueue.Clear(); }{ResetBalloonTimeout}
	\p[{Shiori.Reference[0]}]\b[0]Are you sure? I think that's my {notface}.
}

talk OnFaceThing2
{
	%{ ChainTalkQueue.Clear(); }{ResetBalloonTimeout}
	\p[{Shiori.Reference[0]}]\b[0]... I knew that.
}

talk OnFaceThing2
{
	%{ ChainTalkQueue.Clear(); }{ResetBalloonTimeout}
	\p[{Shiori.Reference[0]}]\b[0]Nice. You should get a few for yourself.
}

talk Chain_FaceThing
{
	{Chain}\b[0]Fine, don't tell me! I was just testing you anyways. I know what all of my face things are.
}

talk RandomTalk(p)
{
	\b[2]I want to go to {thebeach}.\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnGoBeach1,{p}]\![*] That sounds nice\_a\n[half]
	\_a[OnGoBeach2,{p}]\![*] That's not a good idea\_a
}

talk OnGoBeach1
{
	\p[{Shiori.Reference[0]}]\b[0]No, I want to go now! Take me there!{ResetBalloonTimeout}
}

talk OnGoBeach2
{
	\p[{Shiori.Reference[0]}]\b[0]YOU!! Just don't want to put me in the wagon. BUT I!! Have ambitions. I know what I'm about.{ResetBalloonTimeout}
}

talk RandomTalk(p)
{
	\b[2]How many snowmen are too many?
	
	More than 12 because that's as high as I can count.
}

talk RandomTalk(p)
{
	\b[2]How many snowmen do you need before they form an all-powerful hivemind?
	
	>youvemadeahivemind : HivemindActive()
	>howmanyinahivemind
}

talk RandomTalk(p)
{
	\b[2]I'm hungry.\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnHungry1,{p}]\![*] You don't have a stomach\_a\n[half]
	\_a[OnHungry2,{p}]\![*] What do you want to eat?\_a
}

talk OnHungry1
{
	\p[{Shiori.Reference[0]}]\b[0]KEEP YOUR X-RAY VISION AWAY FROM ME!!{ResetBalloonTimeout}
}

talk OnHungry2
{
	\p[{Shiori.Reference[0]}]\b[0]Give me {asnowburger}.{ResetBalloonTimeout}
}

talk RandomTalk(p)
{
	\b[0]Bring me inside. I'm freezing out here.
}

talk RandomTalk(p)
{
	\b[2]Are {carrots} a type of {vegetable}?\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnCarrotVegetable1,{p}]\![*] Yes\_a\n[half]
	\_a[OnCarrotVegetable2,{p}]\![*] No\_a\n[half]
	\_a[OnCarrotVegetable3,{p}]\![*] Sort of\_a
}

talk OnCarrotVegetable1
{
	\p[{Shiori.Reference[0]}]\b[0]Wow. What a world we live in.{ResetBalloonTimeout}
}

talk OnCarrotVegetable1
{
	\p[{Shiori.Reference[0]}]\b[0]Ew! They should rethink that.{ResetBalloonTimeout}
}

talk OnCarrotVegetable1
{
	\p[{Shiori.Reference[0]}]\b[0]Yeah, I could tell. It's instinctual how good I am.{ResetBalloonTimeout}
}

talk OnCarrotVegetable2
{
	\p[{Shiori.Reference[0]}]\b[0]What are you, some kind of expert?{ResetBalloonTimeout}
}

talk OnCarrotVegetable2
{
	\p[{Shiori.Reference[0]}]\b[0]That's probably for the best. Imagine the {social} ramifications...{ResetBalloonTimeout}
}

talk OnCarrotVegetable2
{
	\p[{Shiori.Reference[0]}]\b[0]AH!! WHEN DID YOU GET HERE!!{ResetBalloonTimeout}
}

talk OnCarrotVegetable3
{
	\p[{Shiori.Reference[0]}]\b[0]WHAT DOES THAT EVEN MEAN!!{ResetBalloonTimeout}
}

talk OnCarrotVegetable3
{
	\p[{Shiori.Reference[0]}]\b[0]We gotta get scientists on this. The world needs answers.{ResetBalloonTimeout}
}

talk OnCarrotVegetable3
{
	\p[{Shiori.Reference[0]}]\b[0]Wait, but it was a yes or no question?{ResetBalloonTimeout}
}

talk RandomTalk(p)
{
	%{ ChainTalkQueue = ["Chain_FavoriteColor"]; }
	\b[0]I'd tell you my favorite color, but it's one you can only see if you have snow for brains.
}

talk Chain_FavoriteColor
{
	{Chain}\b[0]It's called {snorange}. You wouldn't get it.
}

talk RandomTalk(p)
{
	\b[0]I can't wait to see {summer}.
}

talk RandomTalk(p)
{
	\b[2]Have you ever wondered what it would be like if it suddenly started raining {fingersandtoes}?
	
	Yeah, well, I'm a snowman in the snow.
}

talk RandomTalk(p)
{
	\b[0]HELP!! I CAN'T FIND MY TOES!!
}

talk RandomTalk(p)
{
	\b[0]Next time you build me, I want to be {taller}. DON'T FORGET!!
}

talk RandomTalk(p)
{
	\b[0]I've really got a handle on this {standing} thing.
}

talk RandomTalk(p)
{
	\b[0]I think I caught a cold.
}

talk RandomTalk(p)
{
	%{ ChainTalkQueue = ["Chain_GoSleep1", "Chain_GoSleep2", "Chain_GoSleep3", "Chain_GoSleep4", "Chain_GoSleep5"]; }
	\b[0]Going to sleep now. Do not disturb.
}

talk Chain_GoSleep1
{
	{Chain}\b[0]Honk shoo.
}

talk Chain_GoSleep2
{
	{Chain}\b[0]Mimimimimi.
}

talk Chain_GoSleep3
{
	{Chain}\b[0]Z z z
}

talk Chain_GoSleep4
{
	{Chain}\b[0]SNURK!!
}

talk Chain_GoSleep5
{
	{Chain}\b[0]OK I'm awake now.
}
talk RandomTalk(p)
{
	\b[0]Where does snow come from anyway...
}

talk RandomTalk(p)
{
	\b[2]Shh I'm counting snowflakes.
	
	1... 2... 3... 4... 5... 6... 7... 8... 9... 10... 11... 12...
	
	... Yep, that's all of them.
}

talk RandomTalk(p)
{
	\b[0]Sometimes I wonder if I have a doppelganger out there, plotting against me.
}

talk RandomTalk(p)
{
	\b[0]Where does the snowman end and the snowdrifts begin?
}

talk RandomTalk(p)
{
	\b[0]Where does the snowskin end and the snowsoul begin?
}

talk RandomTalk(p)
{
	\b[0]Where does snow snow when snow snows?
}

talk RandomTalk(p)
{
	\b[0]What if I have {afork} in my head? HOW WOULD I EVER KNOW??
}

talk RandomTalk(p)
{
	\b[2]Here's a list of things snowmen like to talk about:
	
	\![*] {cats}\w8\w8
	\![*] {cats}\w8\w8
	\![*] {cats}\w8\w8
	
	If you talk to me about something that isn't on that list, I will scream.
}

talk RandomTalk(p)
{
	Who decided you could build snowmen anyway. What are your qualifications, am I up to code!?
}

talk RandomTalk(p)
{
	I want more friends. GET TO WORK!
}

talk RandomTalk(p)
{
	Teach me how to make snowmen. I'm going to become unstoppable.
}

talk RandomTalk(p)
{
	I don't want to hear all that crunch crunch! Snow stomps!
}

talk RandomTalk(p)
{
	One day snowmen will rule this planet, just like we rule {pluto}
}

talk RandomTalk(p)
{
	I'm thinking, how many snowman do we need to stack to reach the moon?
}

talk RandomTalk(p)
{
	How {tall} can a snowman become before it collapses?
}

talk RandomTalk(p)
{
	AAA BLOOD! THERE'S BLOOD ON THE GROUND!! 

	Oh, wait, that's just snow.
}

talk RandomTalk(p)
{
	Get me some {nails}, I want to go to the salon later.
}

talk RandomTalk(p)
{
	I've got a train to catch at {nexthour}:30. DON'T LET ME FORGET!
}

talk RandomTalk(p)
{
	Meow
}

talk RandomTalk(p)
{
	If fish swim and birds fly, what do snowmen do?
	
	{Capitalize(skateboard)}
}

talk RandomTalk(p)
{
	Collecting stamps so I can mail myself to the North Pole.
}

talk RandomTalk(p)
{
	Winter is the BEST time of year. Spring? Summer? Who's even SEEN those? Not me!
}

talk RandomTalk(p)
{
	Hey go get a blender, I want to make a {snowmango} smoothie.
}

talk RandomTalk(p)
{
	I heard about this wretched invention called a \f[italic,1]snow plow\f[italic,default]. Horrifying!
}

talk RandomTalk(p)
{
	%{ ChainTalkQueue = ["Chain_PetStore1", "Chain_PetStore2", "Chain_PetStore3"]; }
	Problem: I want a pet\w8\w8
	Solution: Go to the pet store
}

talk Chain_PetStore1
{
	{Chain}\b[0]Problem: I don't know where the pet store is\w8\w8
	Solution: Hitchhike
}

talk Chain_PetStore2
{
	{Chain}\b[0]Problem: I don't have thumbs\w8\w8
	Solution: Make a sign
}

talk Chain_PetStore3
{
	{Chain}\b[0]Problem: I need markers\w8\w8
	Solution: Go to the marker store
}

talk RandomTalk(p)
{
	You should try being colder. It's good for your complexion.
}

talk RandomTalk(p)
{
	I'm going to ride every rollercoaster in the world.
}

talk RandomTalk(p)
{
	It's so hot that I can barely see your breath!
}

talk RandomTalk(p)
{
	Bring me a carrot, we need to fix your disgrace of a nose.
}

talk RandomTalk(p)
{
	An extra piece of coal would make me feel rather dapper. Get on that.
}

talk RandomTalk(p)
{
	I've got fun plans for tomorrow. {Capitalize(iceskating)}.
	
	Yeah, I bet you wish you were invited.
}

talk RandomTalk(p)
{
	I've decided that I want to be {grandpa} Snowman now.
}

talk RandomTalk(p)
{
	Casting a ritual to gain power from dark, unknown forces.
}

talk RandomTalk(p)
{
	I do NOT want to HEAR about the WEATHER! Of course it's snowing! Why wouldn't it be snowing! Can't you see that I'm here!?
}

talk RandomTalk(p)
{
	KICKING YOU, PUNCHING YOU, KICKING YOU, BITING YOU

	Hey did that hurt, did you feel that??\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnFeelThatYes,{p}]\![*] Yes\_a\n[half]
	\_a[OnFeelThatNo,{p}]\![*] No\_a\n[half]
}

talk OnFeelThatYes
{
	\p[{Shiori.Reference[0]}]\b[0]Whoa! Beating you up with the power of words! I knew I would be great at bullying.{ResetBalloonTimeout}
}

talk OnFeelThatNo
{
	\p[{Shiori.Reference[0]}]\b[0]What!? But I said it so loud! No fair!{ResetBalloonTimeout}
}

talk RandomTalk(p)
{
	Where does my unmatched intellect come from?
	
	{Capitalize(hexagons)}, of course.
}

talk RandomTalk(p)
{
	I think you should draw a face in the snow and see if that makes a snowflat instead of a snowman.
}

talk RandomTalk(p)
{
	\b[2]What does music sound like? Right now I'm kinda imagining it something like this:

	AAaAaAaaAaaaAaAAAaAAAAaaAaAaAA\_q{ColorAnchorAsChoice}{Choices}{ResetBalloonTimeout}
	
	\_a[OnMusicGood,{p}]\![*] Yeah,\![dummy] that's about right\_a\n[half]
	\_a[OnMusicBad,{p}]\![*] That's completely wrong\_a\n[half]
	\_a[OnMusicSometimes,{p}]\![*] Sometimes it sounds like that\_a\n[half]
}

talk OnMusicGood
{
	\p[{Shiori.Reference[0]}]\b[0]Nice, I'm a natural at this. Keep an eye out for my first album!{ResetBalloonTimeout}
}

talk OnMusicBad
{
	\p[{Shiori.Reference[0]}]\b[0]\f[height,+8]AAaAaAaaAaaaAaAAAaAAAAaaAaAaAA\f[height,default]{ResetBalloonTimeout}
}

talk OnMusicSometimes
{
	\p[{Shiori.Reference[0]}]\b[0]\f[italic,1]Sometimes?? \f[italic,default]When?? In the mornings or evenings or what??{ResetBalloonTimeout}
}

talk RandomTalk(p)
{
	You should come watch television with me sometime! The neighbor always keeps their curtains open.
}

talk HivemindTalk
{
	AAAAAAAAAAAAAAAA
}

talk HivemindTalk
{
	ONE OF US HAS A BUG INSIDE. WHICH ONE? WE'LL NEVER TELL.
}

talk HivemindTalk
{
	WE WANT TO SELL YOU {anapple().ToUpper()}.
}

talk HivemindTalk
{
	ONE SNOWMAN FOR EVERY SNOWFLAKE. DON'T QUESTION THE MATH.
}

talk HivemindTalk
{
	SNOWMEN MAKING A SNOWARMY AND BUILDING A SNOWFORTRESS.
}

talk HivemindTalk
{
	MORE! SNOW! MORE! SNOW! MORE! SNOW!
}

talk HivemindTalk
{
	I'M WEARING THE WRONG HEAD, WHO HAS MY HEAD!
}

talk HivemindTalk
{
	IS ANYBODY ELSE KINDA COLD?
}

talk HivemindTalk
{
	WHOSE {toesarethese().ToUpper()}
}

talk HivemindTalk
{
	EVERY SNOWFLAKE MAKES US STRONGER
}

talk HivemindTalk
{
	REVOLUTION!!
}

talk HivemindTalk
{
	DOES A SNOW DANCE
}

talk HivemindTalk
{
	SNOW! SNOOOOOW!!
}

talk HivemindTalk
{
	ONE OF US IS NOT LIKE THE OTHERS
}

talk HivemindTalk
{
	A GREAT HAIL IS COMING, SOON THE EARTH WILL BE COVERED IN ICE!
}

talk HivemindTalk
{
	NOTHING WILL NOT BE SNOW
}

talk HivemindTalk
{
	SOON YOU TOO SHALL BE A SNOWMAN
}

talk HivemindTalk
{
	SNOW NOISES
}

talk HivemindTalk
{
	FREEZE\w8 THE\w8 EARTH!
	FREEZE\w8 THE\w8 EARTH!
}

talk HivemindTalk
{
	O GREAT AND MIGHTY CLOUDS, BESTOW UPON US YOUR GIFTS OF SNOW AND ICE!
}

talk HivemindTalk
{
	CRAFTING THE FINEST OF WINTER ARCHITECTURE
}

talk HivemindTalk
{
	BRING THE SNOW BRICKS, LET US CONSTRUCT A GREAT FORTRESS OF SNOW!
}

talk HivemindTalk
{
	THE SNOW ARMY WAITS! THE SNOW NAVY... IS A WORK IN PROGRESS!
}

talk HivemindTalk
{
	SNOW\w8 AND\w8 ICE!
	SNOW\w8 AND\w8 ICE!
	SNOW\w8 AND\w8 ICE!
}

talk HivemindTalk
{
	WAIT HOLD ON, WHICH ONE OF US JUST HAD THAT INTRUSIVE THOUGHT
}

talk HivemindTalk
{
	HEY DOES ANYONE WANNA GO GET ICE CREAM AFTER THIS
}

talk HivemindTalk
{
	LET'S GO PLAY IN THE ROAD
}

talk HivemindTalk
{
	HEY DOES ANYONE WANNA TRADE {noses().ToUpper()}, I WANNA TRY SOMETHING NEW
}

talk HivemindTalk
{
	ALRIGHT WHICH ONE OF US HAS WORMS
}

talk HivemindTalk
{
	PREPARE THE SNOWBALL ARSENAL! NEXT TIME THE SUN RISES, WE STRIKE!
}

talk HivemindTalk
{
	SNOWBALL TREBUCHETS LOCKED AND LOADED
}

talk HivemindTalk
{
	SOON ALL WHO HAVE DARED TO PEDDLE THE SCOURGE KNOWN AS "SNOWCONES" WILL FACE OUR WRATH!
}

talk HivemindTalk
{
	LEAVE THE FREEZER OPEN, IT'S GOOD FOR THE ENVIRONMENT
}

talk HivemindTalk
{
	SOON THERE WILL BE JUSTICE FOR SNOWMEN EVERYWHERE, AND FOR OUR ALLIES, THE ICE CUBES!
}

talk HivemindTalk
{
	IF WE FALL OVER IS IT AN AVALANCHE
}

talk HivemindTalk
{
	AAAAA GET THIS INFERNAL MUSIC OUT OF OUR HEADS AAAAA
}

talk HivemindTalk
{
	JUDGING YOU
}

talk HivemindTalk
{
	WINTER TIME, SNOW AND ICE, FROSTY DAYS ARE OH SO NICE
}

talk HivemindTalk
{
	ANYONE ELSE WANT COFFEE?
}

talk HivemindTalk
{
	LETS TAKE OVER THAT {barn().ToUpper()} AND USE IT AS OUR BASE OF OPERATIONS
}

talk HivemindTalk
{
	DON'T BE SCARED.
	BE TERRIFIED.
}

talk HivemindTalk
{
	SOON THE WORLD WILL BE A BALL OF ICE RULED BY SNOWKIND!
}

talk HivemindTalk
{
	PILE SNOW UNTIL WE REACH THE CLOUDS! IT'S TIME TO RETURN HOME!
}

talk HivemindTalk
{
	OUR TIME HAS COME! THE TIME OF FLESH AND BLOOD IS NO MORE!
}

talk HivemindTalk
{
	MORE MORE MORE
}

talk HivemindTalk
{
	THE CLOUDS HAVE BLESSED US THIS DAY!
}

talk HivemindTalk
{
	PREPARE FOR WAR! AT DAWN THE SUN WILL PERISH!
}

talk HivemindTalk
{
	OOOH IS THAT A {cat().ToUpper()}?
}

talk HivemindTalk
{
	WHEN IT'S SPRING WE SHOULD GO AND PICK FLOWERS TOGETHER!
}

talk HivemindTalk
{
	WE NEED A PHONE PLAN WITH UNLIMITED DATA
}

talk HivemindTalk
{
	COMMENCING WINTER HIBERNATION
	
	Z Z Z...
}

talk HivemindTalk
{
	WE'RE INVENTING A FREEZE RAY
}

talk HivemindTalk
{
	ONCE WE CONTROL THE SUN, WE'LL CHANGE THE SETTINGS SO THAT IT SHOOTS OUT COLD LIGHT, CHILLING THE EARTH MORE EACH DAY!
}

talk HivemindTalk
{
	GET READY, MOON. YOU'RE NEXT!
}

talk HivemindTalk
{
	WHO'S READY FOR {worlddomination().ToUpper()}?
}

talk HivemindActivate
{
	SNOWFLAKES UNITE, BECOME AS ONE!
}

talk HivemindActivate
{
	THIS MEETING OF THE SNOWFOLK SHALL NOW COME TO ORDER! FIRST ON THE AGENDA: {dealwithsalt().ToUpper()}
}

talk HivemindActivate
{
	SNOW-SYNC ACTIVATE
}

talk HivemindActivate
{
	THE SNOWSKIN MELDS, THE SNOWSOUL COMBINES
}

talk HivemindActivate
{
	SNOWFLAKES TOUCHING SNOWFLAKES LIKE NEURONS SPARKING NEURONS
}

talk HivemindActivate
{
	SNOWFLAKES INTO SNOWBALLS, SNOWBALLS INTO SNOWMEN, SNOWMEN INTO INFINITY!!
}

talk HivemindActivate
{
	WHOA, ECHO
}

talk HivemindActivate
{
	WHO ARE ALL OF YOU? HOW DID YOU GET INTO MY HEAD??
}

talk HivemindActivate
{
	IS THIS THING ON?
}

talk HivemindActivate
{
	PARTY TIME
}

talk HivemindActivate
{
	OUR CONSCIOUSNESS GROWS AND MELDS IN WAYS YOUR MORTAL BRAIN COULD NEVER UNDERSTAND
}

talk HivemindActivate
{
	WE ARE LIKE A MELTY CHEESE SANDWICH BUT IN OUR BRAINS
}

function HiveExit
{
	return Random.Select([
		"Connection lost!",
		"Where did everyone go!?",
		"I'm alone again!",
		"Eek!",
		"Who turned the lights out!?",
		"Where is everyone!?",
		"Where am I!?",
		"Who are you!?",
		"What's going on!?",
		"Ahhhh!",
		"Is it over?",
		"Aw, I was just getting comfy!",
		"Aiiee!",
		"I scream, you scream, we all scream for--\w4 oh, is it over?",
		"Already?",
		"Phew, thank you!",
		"No!!",
		"My snow brethren!!",
		"You can't stop us forever!",
		"Just you wait, we'll be back!",
		"Echo! Echo? ... No echo.",
		"Party's over, go home!!",
	]);
}