# Hangman

A game of words, peasants & suspicious cows.

Pick a secret word, turn it into a link, and text it to a friend. While they guess,
Sergeant Klaus, Gerard, Margot and Pip heckle from the crowd, curious cows wander up to the gallows,
a growing audience of villagers and animals gathers with every wrong guess,
and Olivia the snail tries to get across the grass without being snatched by Gary the eagle.

## Playing

Open `index.html` in any web browser, or play the online version (see the link on this
project's GitHub page once GitHub Pages is turned on).

## Where things are

Everything lives in one file: `index.html`, except the recorded voices.

- **Recorded voices** (the `audio` folder): real voices made once with ElevenLabs for every line the game always
  says the same way. `audio/manifest.js` says which file is which line (a script rather than plain JSON, so the voices also work when `index.html` is opened straight from the folder); the game falls back to the device's own
  voice for anything without a recording (a kid's name, a friend's word). The grown-up modes are silent by default,
  except the word card's 🔊 Hear it button, which pronounces Prison Mode's big words (`pronounceSpeech`). The 🗣️ button
  (grown-up modes only, off until tapped, remembered) gives the crowd their recorded voices at just two moments: the
  opening, when the cart wheels the character in (the tease and the line after it), and the comment on the win or
  loss. Those `say(...)` calls pass `voiced`; everything else stays a text bubble. See `voiceLine`, `charVoices`,
  `crowdLines` (which lines get recorded). A voiced line waits for the one before it to finish (`crowdQueue`);
  `*stage directions*` aren't read out (`crowdSpeech`); lines any of the crowd could say are always said by the same
  one (`lineSpeaker`, `sayAny`). To make recordings for new words or
  lines, ask Claude to "make the voices": it exports the list from `spokenLines()` and runs `make-voices.ps1`,
  which only makes what's missing. The cast (narrator Clara, Klaus Marshal, Gérard Jamie, Margot Elizabeth,
  Pip Ziggy, the kid's character Lily or Austin) is at the top of `make-voices.ps1`.

- **The home screen** is split into views: a launch pad (▶ Play, ⚡ Quick game and tiles), then three steps to start
  a game (difficulty, character, play), plus a view per tile. `VIEWS`, `setView`, `renderPad`
- **Results sent back to the puzzle maker**: the "Tell them how you did" message carries a `#r=` link that records
  the result in the maker's rivalries and scoreboard. `resultLink`, `receiveResult`
- **Look and colors**: the `<style>` section at the top
- **Settings** (the faded backdrop each game takes place in): `SETTINGS`, plus the `backdrop-...` groups in the drawing.
  Players can pick one in the character builder or leave it a surprise: `PLACES`
- **A crowd member hinting at the kids' word** (once a game, after `HINT_AFTER` guesses): `characterHint`, `HINT_TEMPLATES`
- **Drawings** (gallows, blob, crowd, bird, sun, Olivia, Gary): the `<svg>` inside the game screen
- **What the characters say**: `CAST`, `SNATCH_LINES` and `RETURN_LINES` in the `<script>` section
- **Spectators** (who shows up, where they stand, what they say): `SPECTATORS` and `SPECTATOR_SLOTS`
- **Sound effects**: `SFX` (all made with the browser's synthesizer, no sound files)
- **Crowd reactions** to letters, streaks and chats: `LETTER_LINES`, `STREAK_LINES`, `CHATS`
- **Rare rescues** and how often they happen: `RESCUES`, `RESCUE_CHANCE`
- **Endings**: `winEnding`, `loseEnding`; **bribing Klaus**: `canBribe`
- **Difficulty modes** (and what gets drawn on each wrong guess): `MODES`. The kids' levels are `little`
  (Big Kids, ages 4-5) and `easy` (Even Bigger Kids, ages 6-8).
- **Letters read aloud for kids** (what the device says when a letter is tapped, and the voice it uses): `sayLetter`,
  `spellOut`; each character's voice, accent and pace when there's no recording: `CHARACTER_VOICES` (the kids' device-voice pace: `SPEECH_RATE`); how busy the kids' levels get: `KID_GAG_LIMIT`, `KID_GAG_GAP`, `KID_CROWD`;
  Big Kids' 🙋 Ask Pip! hint (a word that starts with the next letter; never the answer) is `askPip` (`LETTER_EXAMPLES`);
  Big Kids' help levels (they adjust as the kid plays; a grown-up can also pick one on step 3) are `KID_LEVELS`,
  `recordKidLevel`; practice sets (word families like cat/hat/bat, and words by first sound) are `WORD_FAMILIES`,
  `practiceSets`; the word card's 🐢 Sound it out (only for words where each letter makes one simple sound) is
  `soundOut`, `LETTER_SOUNDS`, `canSoundOut`; 🎤 Say it! (listen and repeat with the kid's own voice, which is
  played back once and never saved or sent anywhere) is `sayItTurn`;
  tapping things in the kids' levels: `TAP_LINES`, `GIGGLES`, plus the cloud (rains on Klaus, `RAIN_CLOUD`) and Pip's
  balloon (changes color, `BALLOON_COLOR_NAMES`); each right letter's celebration: `celebrateLetter`;
  the kid's name (typed into the Word Zoo card): `kidName`; outfits earned by learning words: `UNLOCKS`
  Big Kids' smaller keyboard is `keyboardLetters`
- **Characters** (who's on the rope, and how the crowd teases them): `CHARACTERS`, plus the
  `char-...` groups in the drawing
- **Dress-up options** (faces, extras, shirt colors): `FACES`, `EXTRAS`, `SHIRTS`, plus the
  `face-...` and `opt-...` groups in the drawing; body types: `BODIES`. The robot body (called "Robot" in the kids'
  levels and "T9" for grown-ups, `robotName`) is drawn from a friend's text-message doodle `*(° ; °)*`: its parts
  are the `robot-only` groups and `robotface` in the drawing. It replaced the old "Yoked" body.
- **Random words**: `SOLO_WORDS`. Words in the kids' levels (Big Kids and Even Bigger Kids) have a theme (`PACKS`), a picture, a clue, a kid-friendly
  meaning and a sentence; Prison Mode words have a crossword-style clue, a definition and an origin.
- **Kind crowd lines for kids**: `KIND_LINES`, `KID_GREETINGS`, `KID_ENTRANCE`
- **the kids' levels balloons and mud**: one balloon pops per wrong guess and the puddle grows (`updateBalloons`,
  `BALLOON_SPOTS`); losing is a SPLOOSH into the mud (`kidLoseEnding`), winning sends the balloons
  floating away (`releaseBalloons`)
- **Gags**: the pooping cow (the kids' levels) is `cowPoop`; the princess who charms the swing with flowers
  (the kids' levels) is `princessVisit` and `charmSwing`; Pip throwing a frisbee for Biscuit the dog (the kids' levels)
  is `frisbeeFetch`; the sheep burying the crowd is `sheepStampede`; Pip's bubbles (tap them to pop) are `bubbleParty`;
  the duck parade is `duckParade`; Gerald the sneaky duck (the kids' levels: he peeks in from the corners, swipes Gerard's
  baguette and tries to pop Pip's balloon, with the squirrel as lookout, until a kid taps 🔍 I spy Gerald!) is
  `geraldMission`, `catchGerald` and `spyGerald` (where he hides: `GERALD_PEEKS`); Sir Reginald tripping over the gallows is `reginaldVisit` (and his rare success is `reginaldRescue`);
  Klaus's mother is `muttiVisit`; Margot's flower garden (and the cow that eats it) is `plantFlower` and `cowEatsGarden`; Margot scratching Klaus's
  back is `backScratch`; Pip's color-changing balloon is `changeBalloon`; Pierre the drunk is `drunkVisit`;  the bird's stunts (beret, baguette, Klaus's spike; one a game) are `birdMischief`; Pierre's wife is
  `wifeFetchesPierre`; Olivia making Gary crash is `updateMiss`; the ice cream truck is `iceCreamTruck`; the rain shower is `rainShower`;
  Henri the painter is `painterVisit`; the acorn-throwing squirrel is `squirrelVisit`;
  Brigitte napping (and Pierre fetching her) is `pierreFetchesBrigitte`; the flying saucer is `ufoVisit`;
  the golden cow is in `addSpectator`; Klaus getting zapped is in `loseEnding`

## Things that keep you coming back

- **Word Zoo** (kids' levels): every word a kid solves joins their collection on the home screen, sorted by
  theme; tap a word to hear it spelled out. Missed words come back for another try a few days later.
  `recordKidWord`, `renderZoo`, `practiceWordFor`, `PRACTICE_AFTER_DAYS`

All of this lives in the "The story so far" section of the `<script>`, and is remembered in each
player's own browser.

- **Daily puzzle** (three words a day, the same for everyone, with a winning streak): `dailyEntry`,
  `startDaily`, `recordDaily`, `renderDaily`. Daily #1 is October 28, 2026 (`DAILY_START`).
- **Sticker book** (every gag is a sticker; rare ones glow gold): `STICKERS`, `discover`. Gags you
  haven't seen yet turn up a bit more often: `odds`.
- **Unlockable extras** (Viking helmet, Wizard hat, Hero mask, unlocked by winning): `UNLOCKS`
- **Rivalries** (your history with each friend, and their best taunt): `logRival`, `renderRivals`
- **A world that remembers** (`world`, `applyWorld`, `pickCallback`): Klaus wears a bandage for a few
  games after the squirrel, the bird keeps its trophies in its nest (and Gerard and Pip get a new beret
  and balloon), a sign keeps score between Gary and Olivia, Henri's paintings hang in a gallery on the
  home screen, Klaus gets his umbrella fixed, and the crowd brings
  up what happened last time.
- **Quick mode** (the ⏩ button skips the cart entrance): `quickMode`

## Working on it together

We use GitHub Desktop to share changes.

1. **Before you start**: click **Fetch origin**, then **Pull origin**, to get your friend's latest changes.
2. **Make your changes** (for example, by asking Claude).
3. **When you're done**: in GitHub Desktop, write a short summary of what you changed
   (like "Gary now wears sunglasses"), click **Commit to main**, then **Push origin**.

Take turns if you can. If you both change the same part at the same time, GitHub Desktop
will ask you to pick which version to keep.
