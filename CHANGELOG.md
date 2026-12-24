# Changelog

All notable changes to Tessera. The in-game **About** tab (Changelog topic) shows the same list
(from `Extras/Changelog.lua`), in English or French depending on the game language.

## 2.4.0 — 2026-12-24

### New

- Reputation block: set "On hover" to "Faction list" to see every faction you know, with its standing and progress. A click tracks one.
- Hearthstone block: set "On hover" to "Teleport list" to see the teleports and portals you know (mage, druid, shaman). A click casts one, out of combat.
- Weapon skills block: "Every weapon held" shows the skills of your main hand, off hand and ranged weapon.
- Time and Server time blocks: "Saved instances" adds your saves to the tooltip.
- These settings are off: your blocks stay as they were until you turn them on.

### Fixes

- Weapon skills block: with a fist weapon in hand, it shows the skill the game uses for that weapon.

## 2.3.1 — 2026-12-22

### Fixes

- Friends, Group, Guild, Whispers and Volume lists: they no longer close when your mouse crosses a neighbouring block on the way to them.

## 2.3.0 — 2026-12-15

### New

- My styles (Style and groups tab) and My layouts (Layouts tab): save the look or the placement of your blocks under a name you choose. All your characters share both lists.
- Apply one to the active profile in one click; Undo puts the profile back as it was, until you switch profile or reload the interface.
- Update, rename, copy as text or delete an entry, or keep a style or layout text someone sent you without applying it.

### Improvements

- Your profiles, styles and layouts stay as they were: saving under a name adds two new lists and changes nothing else.

### Fixes

- Layout texts keep each group's fixed point, size and frozen state, and "Hide when empty": applying a layout puts every group back in its place. Ctrl + Z restores the fixed point as well.
- Profile and layout texts keep Tessera's own launcher, a block's custom name, "Lock this block's style" and "This block does not move the group".
- A block you do not have (an addon turned off, a missing minimap button) no longer splits its row when you apply a layout or import a profile: the blocks after it move up.
- Style texts keep the look of launchers and DataBroker blocks, the thin bars of the HD styles and the Automatic style. A block with a locked style keeps its look.
- A layout saved with one "Scale of all blocks" keeps its place with another.
- A layout gives its spacers their own line or text.
- Hiding the first block of a group with a fixed point no longer loses the fixed point.

## 2.2.0 — 2026-12-08

### New

- Fixed point (Blocks and groups tab, Behaviour, or right-click a block while placing): for a block or its group, pick one of nine points on a small grid, and that point stays put when a block grows or a hidden block shows up. A centered bar grows on both sides, a group in a corner grows away from it. A small diamond marks the point while the blocks are unlocked. Groups keep their old behaviour (top left) until you pick a point.
- "This block does not move the group", per block: when this block shows up or grows, the rest of the group stays put. A block hidden when empty at the end of a centered bar no longer moves it.
- Dropped against a screen edge, a group can stick there and stay centered (or grow to one side) in one click, or go to the middle of that edge.

### Improvements

- The grid starts from the middle of the screen, whatever its size, and a red cross marks that middle. The grid magnet snaps to the same lines.
- The help is sorted by task: first steps, the options window, placing and grouping, replacing or hiding a block, look, what a block shows, lists on hover and more. Unclear lines are rewritten.
- The pages for all blocks, a group and the launchers no longer show settings that only make sense for one block (style lock, value, alerts, threshold color, progress bar, DataBroker sharing of this block).

### Fixes

- Place by pixel no longer unsticks a group from the screen edge: it moves it along that edge only.
- No more blocked action when you hover the Guild block in combat: Tessera keeps the guild's message of the day and no longer asks the game for it in combat, where the game blocks it.

## 2.1.1 — 2026-12-06

### New

- The Gold tooltip, rewritten: your gold on the title line, the session, gold per hour, the last days (their total, a bar per day, a line per day) and your characters. Each part has its own checkbox, and the history can cover 3 days too.
- Gold tooltip settings: amounts as coins or letters (each letter in its coin's color), how precise (all, gold and silver, gold only), gain and loss colors, characters sorted by gold, by name or with this one first, and small amounts hidden.

### Improvements

- Icon frame and its color sit right under Icons on the Style and groups page, for every block. The style workshop offers the frame's shape too.
- Each icon setting sits in one place for a block: Blocks and groups tab, Frame and icon, Icon box (icons, frame, its color). The Style tab, now Style and text, no longer repeats Icons; the Frame tab is now Frame and icon.
- The Level colors and progress bar box moves from the Behaviour tab to the Style and text tab. Color by threshold shows only on blocks with thresholds (not on Gold or the clock).

### Fixes

- Gold tooltip coins line up: copper under copper, silver under silver, gold under gold, and none sticks out. The game drew each coin picture wider than it measured it; Tessera now places the coins itself.
- The Gold tooltip says "Last days" whatever the history length.
- Text with coins (Gold, repair costs) sits where its alignment says: Right no longer goes over the block's edge, and Center no longer leans right.

## 2.1.0 — 2026-12-05

- This version sorts the options window so you find a setting without hunting for it. Nothing is removed: every setting you had is still there, in a more logical place. Your profiles, layouts and settings carry over as they are.

### New

- Windows look like the game: a heavy bronze frame with the game's own buttons, lists and sliders. Window look (General tab) brings back stone and metal.
- Fold a box with a click on its title (block tabs, Style and groups, Placement). Tessera remembers it.
- Icons for every block, drawn by Tessera: simple line drawings in the text's color or in white, or in color, one per category. Pick them for all blocks or for one (Icons setting).

### Improvements

- Every list has arrows, in block settings too. A click still opens the list.
- Each page in the list on the left has its own icon, redrawn to stay sharp.
- The buttons in the Volume and Whispers lists follow the window look too.
- The list on the left has five groups: My blocks (Blocks and groups, Placement, Layouts), Look (Style and groups), Settings (General, Tooltips, Accessibility), Sharing (Profiles and sharing, Launchers and DataBroker) and Help (Help, About).
- Placement: moving, snapping, grid, combat, screen edges and blocks in front of or behind Blizzard's frames, gathered on one page.
- Layouts and Tooltips: the ready-made layouts and the tooltip settings have a page each.
- General keeps the language, the minimap button, the chat and Streamer mode. It stays open in DataBroker mode, so you can change the language there.
- A block's page has four tabs: Content, Style (style, size, text), Frame (background, icon, border, separators, opacity, layer) and Behaviour (when it shows, hover, clicks, alerts, threshold colors, progress bar).
- Separators: on or off, and their shape, sit in one Separators box on a block's Frame tab and on the Style and groups page for every block.
- Launchers (minimap buttons as blocks) offer Tessera's own button. They moved into the Launchers and DataBroker page, as its first part. The parts are named Launchers, DataBroker blocks and DataBroker sharing.
- Profiles and sharing: exporting a profile, a style or a layout, and the Import button, sit in one box.
- Search, Show me and the help follow the new places.

## 2.0.0 — 2026-11-28

- Why 2.0? This version changes how Tessera looks and how you dress it up: options window, styles, gallery, confirmation windows, I reworked them all. A plain 1.9 felt too small, so the Volume block planned for it lands here too.
- Your layouts, profiles and settings carry over as they are. Nothing you used before is gone. This one cost me a good few coffees. ;)

### New

- Stone and metal: Tessera draws its windows (options, placement banner, See all, What's new, copy boxes, confirmations) with the game's rock, the metal frame of its dialogs and a soft shadow, in your style's colors. Blocks and the lists under the mouse keep their style.
- Confirmation windows open one at a time, at the top of the screen. Tab, arrows or d-pad pick a button, Enter or A presses it, Escape or B cancels when the window allows it. When the answer erases something, Cancel is picked first.
- Options window: an icon for each page, the quest log's soft light under the mouse and on the open page, bigger titles, and the version beside the name.
- Buttons, text fields, lists and sliders take rounded shapes in your style's colors; sliders use the classic knob and the spell book's arrows.
- Switches: a rounded rail in your style's color and a round knob that slides when you click (it jumps with Fewer animations).
- High contrast draws these windows plain black with a thick white edge, without rock or shadow.
- Accessibility: Window shadow turns off the shadow under Tessera's windows, if it bothers you.
- Sharper drawings: the page icons, the switch and the arrows are drawn at 128 px, and the logo at 256 px, so they stay sharp on big screens.
- Six new block styles: Gilded, Blue rune, Silver, Brazen, Jade and Amethyst. A tinted, see-through background, a rounded edge drawn by Tessera and an ornament between merged blocks. Your other styles stay as they were.
- Corners: rounded, or square with a line one screen pixel wide.
- Two fonts come with these styles: Cinzel (Blue rune) and Inter (Silver). You can pick them for any block, and addons that use LibSharedMedia get them too.
- Effects, for any style: the edge lights up under the mouse, and a number that changes counts to its new value. The six new styles turn them on; Fewer animations turns them off. The glow has four shapes (Halo, Edge, Inner, Pulse) and takes the style's color or your class color; your blocks keep the halo they had.
- One Style box for the whole look: style, font, text size, corners, separators, effects, glow shape and color, in this order, in the Style and layouts tab for every block and at the top of a block's Appearance tab. The block's style leaves the Content tab. Blocks whose style is locked keep theirs.
- Separator shape, for any style: a line, a short line, a dash, a diamond, three runes, a dot or a big dot between merged blocks (Style box or Groups of blocks for every block, or Separators for one block).
- Progress bar: a new look, a thin line under the value (Bar look). The six new styles use it on the blocks that have a progress; the other styles keep the band.
- Style gallery: a click on the style list (Style and layouts tab, or a block's page) shows every style as a real block, in rows by family, two merged blocks each. On the right, set the font, text size, corners, separators and effects: every thumbnail shows them, and can light up and move (Animate the thumbnails). Click a style, then Apply, or Try in game to see it on your blocks and then keep it or go back. Arrows or d-pad, Enter or A, and Escape or B work too.
- The window after this update shows the six new styles on real blocks that light up while their numbers glide. Click one, then See opens the gallery on it. Tab or the d-pad lets you use the window with the keyboard or a gamepad.
- Volume block: "Hover shows" now offers a clickable list in place of the tooltip. Click a bar or use the wheel to set the general, music, effects, ambience or dialogue volume, and one button mutes or restores all sound. When the game lists several output devices, a button picks one. The list is the default; the tooltip stays a choice.
- Volume presets: up to four, with names you choose (14 characters at most). A preset keeps the five volumes, whether sound is muted and the output device. A click on a preset in the list applies it; a right click renames, replaces or deletes it.
- "Click on the block" chooses what a left click does: mute or restore sound (the default), or go to the next preset.
- "Block text" can show the name of the preset in use, with the volume or alone. It shows only while the sound matches a preset exactly.
- Presets are shared by all your characters. Create, name and delete them in the Volume block's settings too, without the mouse over the block.

### Improvements

- Eleven blocks have a new icon: FPS, Latency, Addon memory, Quests, Reputation, Currencies, Speed, Volume, Talents, Time played and Comprehension. Time played no longer looks like the two other clocks.

### Fixes

- Icon frames, square or round: the icon now sits on whole screen pixels, so its frame is one pixel wide on every side.
- A group that grows past the screen edge (a wider font, a longer text) stays one bar: the game used to push back only the block past the edge, which opened a gap in the group.
- Lists with arrows in the options: an arrow could stay grey (or lit) after a change, as if the list were at its first or last choice. The arrows now follow the value.
- Locked styles: when a style goes to all blocks or to a group, the warning about locked blocks offers Skip locked (the others take the style, the locked ones stay as they are), Them too, or Cancel. No used to leave every block as it was.
- Rampart layout: its spacers no longer show an icon. Apply the layout again to clear the ones you have.

## 1.8.0 — 2026-11-25

### New

- "See all" under the block list (Blocks tab): one window with every block, a green dot on the ones on your screen, a search box and the count ("12 of 54 blocks on screen"). Click a block to select it.
- Language list in the General tab. "As the game" is the default. Pick English, French, German, Spanish (Spain or Mexico) or Portuguese (Brazil), then reload the interface. The choice covers your whole account, not one profile.
- Names that come from the game, such as classes, zones and items, stay in the game's language. The changelog exists in English and French only.

## 1.7.2 — 2026-11-21

### Fixes

- Style lock: on a page with several blocks (All blocks, All launchers, a group), no setting reaches a block whose style is locked. That covers every setting, the "Enabled" switch and Reset. In 1.7.1 a change such as the border also changed locked blocks.
- "Copy style to all" and "Copy style to group" ask first when a locked block is among the targets. The block takes the style after you say yes and stays locked.

## 1.7.1 — 2026-11-21

- Quick update: a few things that should have been in 1.7.0. I need a coffee. ;)

### New

- "Lock this block's style" (Blocks and groups tab, Appearance, Style lock): a style change for the whole profile leaves the block as it is, also when FlareUI, ElvUI or another interface addon is removed or comes back. "Apply this style to" still changes it, after a warning. Unlocking asks whether the block takes the profile's style.

### Improvements

- When the interface addon your automatic style follows is removed or comes back, a window says so (instead of a chat line) and names the blocks whose style is locked. Your settings and profiles keep working as before.

### Fixes

- In DataBroker mode, the minimap button's tooltip names the DataBroker tab, where you can hide the button. The tab it named before is hidden in that mode. Thanks to ReiceG on CurseForge for pointing it out.
- Tessera's entry in the addon compartment (and in FlareUI's button bag) shows the same tooltip as the minimap button, and a right-click on it locks or unlocks the blocks, as on the button.

## 1.7.0 — 2026-11-21

### New

- Talents block: the Shown choice offers unspent points, points per tree (for example 31/20/0), your main tree and your active spec. The tooltip lists the points of each tree, your specs and the next milestone. Each line has its own box.
- Talents block: a middle click changes your spec with the game's own spell, out of combat. You can move this action to Shift + click in the block's settings.
- Legacy block: the Shown choice offers your available points. The tooltip adds the points spent out of the total of each Legacy tree.

### Improvements

- The Talent points and Legacy points blocks are now called Talents and Héritage in French.
- Legacy block: "Hide when empty" hides the block when no point is left to spend.
- The minimap button's tooltip says how to hide it, and the DataBroker tab has the same "Show the minimap button" box as the Placement and more tab.

## 1.6.3 — 2026-11-19

### Fixes

- FlareUI styles: when the XP bar font is set to Global in FlareUI, Tessera follows FlareUI's Global Font, including a font that Tessera lends to FlareUI (Lexend, Atkinson...). In 1.6.2 it fell back to Arial.
- Durability block: the repair cost counts the damaged items in your bags too, as the vendor's Repair all does. Before, it counted only the items you wear. The box "Count items in bags in the cost" turns it off.

## 1.6.2 — 2026-11-18

### Fixes

- Separators: the lines follow the "Line between merged blocks" box and the line color as you change them. In 1.6.1 they updated only after a reload or a style change.
- Separators: each line stays one sharp pixel wide, wherever the bar sits. In 1.6.1 some lines showed doubled and faint, or vanished, and changed when a block's text changed width.

## 1.6.1 — 2026-11-18

### New

- Streamer mode: four checkboxes in the Streamer block's own settings choose what it hides: other players' names, your other characters, the guild name and your gold. All four are on, as before; uncheck the guild name if your guild is part of your stream.
- Guild block: a new setting, Show the guild name (off by default), writes your guild's name before the member count.
- New layout, Essentials: one bar at the top with talents, gold, bags, durability, guild, friends, FPS, played time and whispers, every block shown even at zero. A first install starts with it; your layout does not change.

### Improvements

- Quick tour: the layouts step says in big letters that the layouts are examples and that Tessera has more than 50 blocks.
- After an update, a window in Tessera's style lists the first news since your version, each with its Show me button.
- Goal block, items: its settings say how to add an item and how many (up to 3), and its tooltip counts them.
- Whispers list: the same List look setting as the other lists (tooltip or window), and more room between whispers.
- Lists on hover: switching a list between the tooltip look and the window look no longer leaves the old look showing through.

### Fixes

- Lists on hover: they no longer take the border color of the last tooltip the game showed (green after hovering a friendly character, for one).

## 1.6.0 — 2026-11-17

### New

- Guild block: a new setting, On hover, shows the members online in a list under the mouse in place of the tooltip (Tooltip brings back the old one). A click on a name whispers, a right click invites and Shift + click opens a menu.
- The list has a search field (name, zone, rank or note), the mouse wheel and a scroll bar for big guilds. It follows the tooltip settings (sort, leaders, message, count, rank, note, size). A click on the block still opens the game's guild window.
- Block settings: a "Hide when empty" switch sits next to the block's "Enabled" switch (the "On screen" switch, renamed), for blocks that can have nothing to show.
- What's new, in the About tab: one short line for each new thing, version by version, with a Show me button that opens the setting and a button to come back. After an update, the window that announces it lists the new version's lines.
- Guild, friends, group and whispers lists: the Shift + click menu also copies the name into the chat, adds the player as a friend, shows the player's info (/who) and ignores the player. In the whispers list it also pins and deletes.
- Whispers list: each row has a star to pin it and a red cross to delete it (click twice). Ctrl + click on a row also deletes that whisper (a pinned one stays until you unpin it); a Clear button at the top removes every whisper that is not pinned (a second click confirms).
- Lists on hover: they take the look and the fonts of the game's tooltip, open on the side and with the alignment of the block's tooltip settings, show the blue click hints under the list in two parts (in the list, on the block), and close when you hover another block, so two lists never overlap. The Friends list also shows your status, the friends' notes and the same away and busy tags as the tooltip.
- Preview mode and the demo fill the Guild, Friends and Group lists with made-up players, so you can see every list without a guild, a group or friends.
- Group block: the same On hover setting. The list of your party or raid members shows under the mouse in place of the tooltip, with their role and state and a search field (a raid is sorted by group). A click on a name whispers and Shift + click opens a menu.
- Friends block: the same On hover setting as the Guild block. The friends list (your WoW and Battle.net friends online) shows under the mouse in place of the tooltip, with a search field. A click on a name whispers, a right click invites and Shift + click opens a menu. It follows the block's sort, notes and parts settings.
- Whispers block: it now keeps the last 5, 10 or 20 whispers, even after you answered and after a reload, with the time and the start of each message. A new setting, On hover, shows them as a clickable list or as a tooltip. In the list, a click replies and a right click pins a whisper so you do not forget it.
- Four settings shape the list: Class icons, List rows (5 to 100), List size (80 to 150 percent) and List look (tooltip or window).
- New setting in General, Movement: Merge blocks dropped together. Unchecked, a block dropped against another one does not merge with it.
- Freeze this block / group is now also a setting of the block (Behaviour tab), not only in the quick menu.
- New setting in General, Movement: Snap to the grid. Off, the grid stays shown and blocks do not snap to it.
- The placement banner has the checkboxes Snap blocks to each other, Merge blocks dropped together and Snap to the grid.

### Improvements

- Block settings: the Content tab starts with a box named Only for this block (the block's own settings and what its tooltip lists), then the standard settings every block has.

## 1.5.1 — 2026-11-15

- Thank you to Ahlen and Malkkav on the FlareUI Discord. Ahlen's idea of a data panel under the minimap started the talk where players tried Tessera, and Malkkav showed me how to measure performance. Players there also reported Tessera's memory use, which led to this version's change.
- Memory, in short. An addon manager counts live data plus garbage that Lua has not collected yet. Tessera makes garbage when it rebuilds blocks (a style change, a move, a merge) or draws the options window. Lua's collector clears it in the background, so the figure rises and falls like a saw tooth.
- Some memory stays. The game never frees a frame an addon has created, so the options window and every block you have shown stay allocated until you reload. Opening the options window once costs memory for the session.
- The figure depends on your blocks, the DataBroker sources you add, your other addons and what you did a moment ago.
- FPS. Memory use does not lower your frame rate by itself. You feel the pauses when Lua collects a lot of garbage at once, and this version removes the main ones: the full cleaning after closing the options and the redraw of a closed options window. With the blocks locked, Tessera does little work. To make it lighter, hide the blocks that update often (coordinates, speed).
- Refresh rates. One timer wakes each block at its own pace, from four times a second (coordinates) to once a minute (honor, Legacy). Blocks without a timer update only when the game sends an event. Hidden blocks do not update. The README lists every block.

### Improvements

- Undo (Ctrl + Z) keeps its 30 steps, and each step now keeps only what changed since the step before. With many blocks it takes far less memory.
- The options window no longer redraws its settings while it is closed. Moving and locking blocks feels lighter and uses less memory.
- Moving and merging blocks makes less temporary memory.
- Closing the options window or locking the blocks cleans memory in small steps, so the game no longer pauses for a moment.

## 1.5.0 — 2026-11-15

### New

- Gold: choose which parts of the tooltip show (session gain, gold per hour, history, characters). The block can show the total of your characters of the same faction and realm. The history keeps 7, 14 or 30 days.
- Bags: count the profession bags, show the value of your junk in the block, and choose which parts of the tooltip show (each bag, profession bags, junk value).
- Durability: show the repair cost in the block, list only the worn items (the most worn first), and choose which parts of the tooltip show.
- XP: show the time to the next level and the XP of the quests you can hand in, and choose which parts of the tooltip show.
- Reset session: a new choice for the Shift + click and middle click actions on Gold, XP, Reputation, Currencies, XP per hour and Goal. Gains and rates per hour start again from now.
- Guild: the tooltip can show the message of the day, the members online out of the total, and each member's rank and public note. Each line starts with the level, the rank is in gold and the zone stays on the right. Sort the members (name, level, zone, rank), put the top ranks, guild master and officers, above everyone else (they are not counted) and choose how many members show: 5, 10, 20, 30, 50 or 100.
- Friends: choose which parts of the tooltip show, show the note you wrote on a friend, sort the list by name, level or zone, and keep only the Battle.net friends who play WoW.
- Quests: sort the tooltip by level or finished first, list 10, 20 or all quests, show each zone or only the quests to hand in, and set the alert on the free slots left in the quest log.
- Reputation: show the points left before the next standing and the reputation gained this session, and choose which parts of the tooltip show. "Reset session" also restarts the reputation gain.
- Currencies: show any currency you own in the block, not only the three on your backpack. The tooltip can list your other currencies by category, the cap and the weekly limit, and what each gained this session. The block turns orange near a currency's cap, then red with the word "max" at the cap, and "Reset session" starts the gains again.
- Goal: count a currency, see "Reached" in words with one flash when you get there, and read the estimated time left in the tooltip (gold and level goals, at your session pace).
- XP per hour: it shares the session of Gold, XP and Reputation ("Reset session" restarts it). Show the rate and the time together, and choose the tooltip parts, with the last 15 minutes.
- Reagents: choose which reagents show, show the ones you ran out of in gray, and set the yellow and red stock levels (red makes "Flash to alert" react).
- Group: the tooltip shows roles (leader, assistant, master looter), the state (offline, dead, away) and the level, each with its checkbox.
- Memory: list 5, 10, 20 or 30 addons, with each one's share of the total and a total line.
- Instances: sort the saves by nearest reset, choose which parts of the tooltip show, and let the block turn yellow then red as a reset gets near (thresholds in hours).
- Item level: show the equipped level, the best available one or both, and list the weakest items first in the tooltip.
- Stats: a second stat next to the first.
- Weapon enchant and Long buffs: the yellow and red thresholds are now settings (in seconds). Red now starts under one minute, so "Flash to alert" can warn you before the time runs out.

### Improvements

- The left tabs of the options window say what they hold: Blocks and groups, Style and layouts, Placement and more, Profiles and sharing. "Appearance" now names only a block's own tab.
- Block settings: three tabs, Content (name, value, icon, style, its own settings and its tooltip), Appearance (size, text, background, icon, border, separators, opacity and layer) and Behaviour (when to show the block, hover, clicks, alerts and thresholds). You scroll less.
- Every tab of the options window sorts its settings into boxes. Each box has a Reset button that puts its settings back to their defaults once you confirm. Two short settings share a line, and a setting that depends on another sits under it and greys out while that one is off.
- The search shows where each setting sits, for example Blocks and groups › Guild › Content › Tooltip, and opens its tab.
- The options window opens 15 % larger (115 %) and a little taller, so text at 100 % fits with less scrolling.
- The "What's new in 1.3" button is gone from the Help tab. The Changelog in the About tab lists every change.
- The list on the left of the options window widens for a long tab name, so no name is cut.
- Block settings: choose how a block's tooltip lines up with it (left edge, centered, right edge). Automatic keeps the old behaviour.
- Tooltips: a blank line now separates the title, the information and the click help. "Space between tooltip parts" in Placement and more turns it off.
- FlareUI styles follow the font of FlareUI's XP bar. FlareUI 6 gave that bar its own font, apart from the action bar keybinds.
- German, Spanish (Spain and Mexico) and Brazilian Portuguese: every new or changed text is translated. Claude (an AI) translated them and nobody has reviewed them yet: corrections are welcome on GitHub.

## 1.4.0 — 2026-11-14

### New

- Six fonts made for easier reading, in the font choice of every block: Atkinson Hyperlegible and Luciole (low vision), OpenDyslexic (dyslexia), Lexend (reading flow), Andika (beginning readers) and Inclusive Sans (general legibility), each in regular and bold. The menu shows in grey which alphabets each one covers. Other addons that use LibSharedMedia can pick them too.
- Accessibility tab: a Font setting for all blocks. It is the same setting as Font under "All blocks" in the Blocks tab, so each follows the other.
- About tab: a new Licenses chapter lists the credits and licenses of these fonts. A Licenses folder in the addon holds a copy of each license, and of Tessera's own.

### Improvements

- Optimizations under the hood: Tessera does less work in the background. Blocks that follow only you ignore the events of other units, a block update no longer creates new functions each time, and the fade check stops at once when no block fades.

### Fixes

- A block no longer loses its text when you change its font. Tessera measures every block again a moment after the change.

## 1.3.2 — 2026-11-14

### New

- New style: Aurora, for DaylightUI. With DaylightUI installed, DaylightUI draws the frame of each block (rounded border, shadow, background) and the blocks use its font. Aurora also works without DaylightUI, as a plain imitation. With only DaylightUI installed, new profiles start with Aurora. A profile on another style keeps it, and Tessera offers the new one.
- Placement: Tessera knows the frames of DaylightUI (unit frames, buffs, quest tracker, chat, info panel) and warns when a block covers one.
- DataBroker tab: with DaylightUI installed, a note explains how to show Tessera's blocks in its panels, next to Tessera's own blocks (sharing) or instead of them (DataBroker mode).

### Improvements

- Tessera waits for another interface addon's setup guide or tour to close before it shows its welcome, news, DataBroker mode notice and style offer, then follows two seconds later.

## 1.3.1 — 2026-11-12

### New

- Placement banners: an "Empty blocks" button (or the V key) shows or hides, while you place, the blocks set to "Hide when empty". Hide them to see the real bar.
- New style: Bronze and gold, after the settings window of FlareUI 6. Bronze edges like its frames and gold text; on the options window, a rock background and gold rows under the mouse. With FlareUI 6 installed, new profiles start with it. A profile on Bronze keeps its style, and Tessera offers the new one.

### Improvements

- New "Automatic" choice at the top of the style list: it gives your blocks the style of the interface you have installed and follows it if it goes missing. A style you pick yourself stays fixed.
- When the interface your automatic style follows goes missing, Tessera shows the Blizzard style for now and says so in the chat. Your style comes back with the interface.
- Blocks tab, "All blocks" page: the style choice is greyed out. A button opens the Look tab, which picks the style of every block and of the window.
- About tab: a thank-you to Malkkav for FlareUI, with a FlareUI button that copies the link of his addon.
- The styles that follow another interface get their own names: Bronze, Bronze (old) and Bronze square (FlareUI), Elven (ElvUI) and Emerald (EllesmereUI). Your blocks look the same; only the name changes. Without its addon, a style says which one it lacks: "Elven (without ElvUI)". Bronze (old), the FlareUI 1.x style, is back in the list.

## 1.3.0 — 2026-11-11

### New

- Icon size goes up to 200 pixels. The block grows with its icon.
- Blocks tab: give a style to one block, to its group or to every block. Ctrl + Z undoes it.
- New Accessibility tab: threshold colors, high contrast, minimum text size, and fewer animations.
- Fewer animations: blocks fade at once, and a block that wants your attention lights up without flashing.
- "Place by pixel" (Blocks tab or placement banner): move a block's group pixel by pixel with the arrow keys (Shift: 10 pixels), the arrows of the banner, or by typing X and Y. Click another block to place it instead. Enter (or "Keep") keeps the place, Escape puts the group back. Saved places keep working in older versions.
- Placement banner: change the grid size with its arrows, or press G.
- "What's new in 1.3": after the update, a window lists the big changes, each with a button that opens the right place and makes the setting blink. It stays in the Help tab.

### Improvements

- Streamer mode block: "Hide when empty" is off by default, so the block stays on screen to switch the mode on.
- Welcome window and quick tour: they follow the new options window ("On screen", placing to the pixel, search, help, Accessibility).
- "Place by pixel" is wider and its text is gold, so it is easy to find.
- A bar you placed no longer re-centers itself when a block grows or shrinks (a whisper arriving, for one): it stays where you put it, and grows to the right.
- Export, import and report windows open in front of the options, in the middle of the screen.
- The options window opens in the middle of the screen each time, and comes back there when a window that pushed it aside is closed.
- Help tab: topics in groups that go together (getting started, placing, the settings tabs, other addons, help), with thin lines between the groups and between the chapters of a topic.
- "Remove" replaces "Hide": a block you remove leaves its group, and the blocks around it close the gap.
- A removed block keeps its settings. Turn on its "On screen" switch (the old "Show") and it appears next to the options window.
- Your profiles keep working. Blocks you had hidden lose the invisible place they kept in a bar.
- Texts exported from older versions still import.
- The arrow of the Corpse block is 1.5 times bigger.
- Options window: one setting per row, its name on the left and its control on the right. Long names wrap instead of being cut.
- Lists with a few choices get arrows on each side, like the game's settings. Check boxes are the game's own: click anywhere on the row to tick one.
- Pages taller than the window scroll with the mouse wheel.
- Search a setting from the top of the options window: Enter or a click opens its page and makes it blink. Old names work too.
- A help panel on the right of the options window explains the setting under the mouse, in place of its tooltip.
- The arrow next to the cross folds the options window to its top bar. Shift + mouse wheel changes its size (70 to 130 %), shown at the top; Tessera's other windows follow. Their help tooltips are bigger and follow it too.
- About tab: the links sit in boxes, ready to copy (the game opens no browser).
- Blocks tab: one page in place of five sub-tabs. The "On screen" switch sits left of the block's name.
- The essentials and the block's own settings come first; its look, when to show it, and its name and clicks fold into sections.
- The block list shows the blocks on your screen first, then those available.
- Ctrl + Z also undoes while the options window is open (taking blocks off, a style...).

### Fixes

- Camping block: near a campfire it shows the campfire instead of "None".

## 1.2.1 — 2026-11-10

### Improvements

- Show only on hover: blocks fade in and out without visible steps.

### Fixes

- A group you stick to a screen edge gets no separator line along that edge.
- A group you place in the middle of the screen stays centered when its blocks get wider or narrower.
- A group stuck to the left or right edge of the screen keeps that edge when a block gets wider, so its columns no longer overlap.
- A spacer in a column draws the separator line under it, like the blocks around it.

## 1.2.0 — 2026-11-07

### New

- Style a whole group at once: each bar of merged blocks has its entry in the Blocks tab list, named after its first block, and every setting then applies to the bar and the rows below it. "Copy style to group" (next to "Copy style to all", and in the quick menu) gives one block's look to the rest of its group. You can undo either copy (Ctrl + Z in placement mode).

### Improvements

- Weapon skills becomes Skills: show your main-hand weapon's skill, follow the fight (your ranged weapon's while you shoot), or a skill you pick (This block).
- Friends: the count takes the color of your status (available, away, busy, appear offline), and the tooltip lists your Battle.net friends online too, with their character in WoW.

## 1.1.2 — 2026-11-07

### Improvements

- FlareUI styles follow FlareUI 4.0's text shadow, and its font, outline and shadow by themselves: a change made in FlareUI reaches the blocks at the next /reload, with no need to apply the style again. A font you set on a block stays. Tessera also knows FlareUI's new frames (party, raid, boss, target of target) when it places blocks around them.

### Fixes

- Shift + click to copy a value into the chat, and replying to a whisper, use the game's current chat functions: they keep working when Blizzard removes the old ones.
- XP: Forever's max level is read from the game, so the block knows when you reach it.

## 1.1.1 — 2026-11-06

### Fixes

- "Replace with..." a hidden block could break a bar apart, when that block still sat in the bar among other hidden blocks. Ctrl + Z undid it; now it no longer happens.

## 1.1.0 — 2026-11-06

- Your first big Tessera update on WoW Forever: 7 new blocks, a choice of display on 14 more, pinned tooltips and names of your own.

### New

- Micro-menu: Blizzard's micro menu in one block. Its tooltip lists the menus (character, spellbook, talents, professions, quests, guild, Legacy...); a click opens the list. A menu you have not unlocked yet stays grey until you reach it.
- Hunter pet: your pet's happiness, with its damage and loyalty; a warning when it loses loyalty.
- Weapon enchant: time left on your poisons, sharpening stones or shaman imbues.
- Long buffs: Well Fed, elixirs and world buffs of 10 minutes or more, the shortest first.
- XP per hour, or the time to your next level at your pace.
- Gold this session: what you earned or spent since you logged in, and per hour.
- Corpse: while you are a ghost, the distance and an arrow toward your body; click for a map pin.
- Pin a tooltip: it stays open next to its block and updates every second (quick menu, or a Shift / middle click).
- Custom name: rename any block, for example a launcher that shows "SomeAddonMinimapButton".
- Goal: a new "Item" type counts up to 3 items in your bags ("47 / 100"); drop an item on the block to add it.

### Improvements

- Pick what a block shows ("This block" tab, "Value shown"): played time this level, in total or this session; zone with its subzone; completed quests; one tracked currency; honor out of its cap or in percent; the next Legacy reward; Comprehension scrolls; rested XP in bubbles; daily or weekly reset; the last whisper's name; speed in meters per second; Tessera's own memory.
- Volume: choose the volume the block shows and your mouse wheel changes (music, effects...).
- Friends: you can leave out your Battle.net friends.
- Text: a shadow under the text, with or without the outline (Text tab).
- Any block can show its icon alone (Display, "Show the value"); the tooltip and the clicks stay.
- Options window: a list of pages on the left, a short hint on each page, more room, and a first "This block" tab with everything a block has of its own (right-click a block to open it). Nothing was removed: settings only moved.
- Tessera's windows no longer cover each other: the tour and the text windows open beside the options.
- Translations now live on GitHub: send yours as a pull request or a "Translation" issue.
- Quick tour: two new steps, a block's own settings and the quick menu. Demo mode: "Keep this style".
- Weapon enchant: watch both hands, the main hand or the off hand. Micro-menu: its count can stay on.
- Bags: the tooltip lists profession bags (herb bag...) apart. Durability: the tooltip also lists worn items in your bags, under their own title.
- Comprehension reads your skill directly and shows its description; Honor shows yesterday's kills and honor when the game gives them.
- The demo mode shows the new blocks.

### Fixes

- "Add a launcher block" no longer lists map pins (Questie's numbered frames), nor a status text in place of an addon's name.
- The War Within and Midnight styles: the placement banner and small windows take a plain frame in the style's colors (the large art frame crowded their text), and the game's texts no longer show through the options window.
- The Talent points block shows your unspent points on WoW Forever (it never appeared).
- The Weapon skills block shows the skill of the weapon you hold: a two-handed sword no longer shows your one-handed sword skill (same for axes and maces).

## 1.0.4 — 2026-11-05

### Fixes

- The Bags block no longer counts the free slots of profession bags (herb bag, for one), which only take their own items. The tooltip still lists every bag.

## 1.0.3 — 2026-11-05

### New

- New Tessera style, in the addon's own colors: turquoise on dark slate, with the game's tooltip border. The default style does not change. The options window's background now reaches its border in every style.
- New The War Within and Midnight styles: the frames Blizzard draws for these expansions on the options window, and their colors on the blocks.
- Blizzard styles named after the games: Blizzard Retail (silver, formerly Blizzard modern), the new Blizzard Forever (gold) and Blizzard Classic (formerly Blizzard classic), each with its square version, and the same color on WoW Forever and on Retail. Your look does not change: a profile that showed gold (Blizzard modern on WoW Forever, Blizzard modern square everywhere) moves to Blizzard Forever or Blizzard Forever square.

### Fixes

- The Tessera icon sits in the middle of its minimap button's ring.
- A click on a gathering profession block (Herbalism, for one) opens that profession's page, not the last profession you opened, and a second click closes it.

## 1.0.2 — 2026-11-05

### Fixes

- A block that hides itself when empty (Mail, for one) no longer leaves the block above it as wide as it was, even after a reload.

## 1.0.1 — 2026-11-05

### Fixes

- The First Aid block shows your skill on WoW Forever (it stayed on "None"), and First Aid no longer takes the place of a second primary profession.

## 1.0.0 — 2026-11-04

- First stable version of Tessera, made for WoW Forever. New here? Type /tessera: the quick tour shows the essentials, and the demo mode (Help tab) shows every block and every style.
- In short: more than 40 information blocks (gold, bags, durability, FPS, latency, clocks, date, XP, quests, professions, reputation, mail, WoW Forever's own systems...), launcher blocks for minimap and addon buttons, and DataBroker both ways.
- Blocks dropped against each other merge like the tiles of a mosaic: bars, columns, corners. Screen edges, ready-made layouts, 19 styles, profiles and sharing as text.

### New

- German, Spanish (Spain and Mexico) and Brazilian Portuguese translations. Claude (an AI) made them and nobody has reviewed them yet: you can correct them with CurseForge's localization tool.
- Streamer mode, for streams and videos: other players' names, your other characters, your guild's name and your gold show as ***. Turn it on in the General tab, with a key binding, or with the new Streamer mode block (hidden by default).

### Improvements

- New icon: a T and a gold tile on turquoise, easier to spot in the addon list and on the minimap button.
- The Bags block shows used slots out of the total in new profiles (your saved setting does not change; Text tab, Slots shown).
- The About tab thanks Funkeh, whose StatBlock Core gave me the idea of Tessera's free-floating blocks.

### Fixes

- The coin icons of the Gold block no longer spill over the next block.
- Each character's data (its own profile, its gold and gold history) is now saved under its full name, as WoW Forever has no realms: it no longer depends on the server's name, which may change. Your settings carry over on their own at your next login.
- Arcana, ChocolateBar's new name, now switches Tessera to DataBroker mode like ChocolateBar did, and the help names it.

## 1.0.0-rc9-hotfix — 2026-10-23

### Improvements

- Exported texts are about ten times shorter: a profile takes 5 to 7 KB instead of 70 KB, a style or a layout under 4 KB. Texts exported by earlier versions still import.

### Fixes

- Importing a profile or a style keeps the stat shown by the Stats block and the texture of the progress bars.

## 1.0.0-rc9 — 2026-10-22

### Improvements

- With EllesmereUI, ElvUI or GW2 UI, Tessera also asks "in front or behind" when blocks cover their unit frames, buffs, quest tracker, action bars, chat or menu. Blocks snap to the XP bar of ElvUI and GW2 UI.
- The FlareUI and FlareUI square styles have a 50% background, like FlareUI's quest tracker. Blocks already in one of these styles keep theirs: pick the style again to get it.

### Fixes

- Leaving the demo mode no longer moves a block of a second row: its hidden neighbours no longer keep the width of the demo's sample values.
- Quick tour: your layout comes back after a /reload, a crash or a logout while you try the ready-made layouts, and goes back to its own profile if another one became active meanwhile.
- Ctrl + Z also gives a group back its scale and its frozen state (after a merge or a "Replace with...").

## 1.0.0-rc8 — 2026-10-21

### Improvements

- A block hidden because it has nothing to show (or in combat, in an instance...) keeps its place: the blocks around it no longer move, close up or overlap.
- A ready-made bar and its second row are placed once at the top (or the bottom) of the screen, then stay where they are, like any group: no recentering when a block moves away or hides, and the bar no longer follows another addon's bar. The second row starts under the bar's left edge and stays flush with it; you can now merge blocks on top of it.
- The bars of the ready-made layouts only hold blocks that are always shown (Guild and Friends, and on Rampart Walk Mail, Camping and Comprehension, no longer hide there).
- Double bar has three rows of the same width: the top bar, the WoW Forever bar, then the row where mail, whispers, reputation... appear when they have something to show.
- A dragged group lines up by its outer edges only (snapping and gold guides), never by a block inside it: it lands where you drop it.

### Fixes

- Merged blocks no longer keep small pieces of border from an earlier shape after they move or resize (a reload used to clear them).
- The quick tour's buttons (Unlock blocks, Open the Look tab...) are no longer greyed out after the ready-made layouts step.
- "In front" or "Behind" now applies to a whole bar with its rows, including the blocks hidden at that moment: a row no longer comes back in front in Edit Mode.

## 1.0.0-rc7 — 2026-10-20

### New

- Class color wherever you pick a color: besides the text and the border, the background (it keeps its opacity), the icon frame, the lines between merged blocks and the line of spacer blocks.

### Improvements

- "Colors: bright or soft" (General tab, was "Threshold colors") also acts on the class colors: soft makes them a little darker. The colorblind palette leaves them bright.
- Picking a style unchecks the class color options (each style starts with its own look). The list of styles is in alphabetical order, accents ignored, and every name is written the same way ("Blizzard modern square").
- "Replace with..." shows one alphabetical list: a green + marks a hidden block (it takes the place), gold arrows a shown block (the two swap). In the Blocks tab, a green dot marks the blocks shown in the game.
- The memory the options window used is freed once you close it (never in combat).

### Fixes

- Borders where merged blocks meet are clean again: no pieces of the previous style after switching styles, and no thin vertical marks along the bottom of a bar above a short second row.
- In the Tiles look, the second row is as wide as its bar again (the joints were left out), and a bar stays centered when a hidden block under it still holds another block.
- No more rare Lua error ("Cannot anchor to a region dependent on it") when the demo mode or a profile rebuilds every group.

## 1.0.0-rc6-hotfix — 2026-10-17

### Fixes

- A block left alone in the second row (the others hidden because they are empty) keeps its own width instead of stretching over the whole bar.
- A group of several rows merged into a bar that has a second row no longer covers that row: the row moves down below it.
- Much less memory shown for Tessera: values that change every second (FPS, latency, coordinates, clock) no longer rebuild every bar each time, moving blocks in placement mode no longer piles up work at every frame, and Tessera frees what placing the blocks used when you lock them.

## 1.0.0-rc6 — 2026-10-17

- Release candidate 6, the last one before 1.0.0 (November 4): everything planned for 1.0.0 is in. New here? Type /tessera: the quick tour shows the essentials, and the demo mode (Help tab) shows every block and every style.

### New

- Date block (hidden by default, add it from the Blocks tab): short or long, numbers in several orders, local or server date; click: calendar. The Rampart Walk layout shows it next to the clock.
- Demo mode: after the styles, the switcher shows "Mixed styles", each column in its own style, to compare them side by side.
- Gold block: remove a character you deleted or renamed from the tooltip (Alt + right-click on the block, "Forget a character").
- Ready-made layout "Rampart Walk": a bar stuck to the top of the screen over its whole width, the WoW Forever blocks in the center and system information (FPS, latency, clock, date) on the right.
- Blocks over Blizzard's frames (action bars, minimap, buffs): you choose whether they stay in front or behind. In placement mode (and in Blizzard's Edit Mode, under its window, where it glows until you hover it) a button switches every block for a while to see what is underneath; when you are done, Tessera asks which to keep. Look tab: all blocks in front or behind.

### Improvements

- "Around the gryphons" layout: two neat rectangles, the date and the clock in the corner on the right (pick the layout again to get it).
- Look tab: "Frame of all blocks..." and "Text of all blocks..." lead straight to those settings (Blocks tab, All blocks).
- FlareUI style: bronze lines between merged blocks and, when its addon is installed, progress bars with a grained texture (pick the style again to get them).
- Threshold colors (General tab, Accessibility): automatic, bright, soft or colorblind. Automatic gives the soft colors with the FlareUI style.

### Fixes

- The top bar stays under your interface's XP bar also when that interface or its XP bar is turned on after Tessera (it stayed at the top of the screen, under the XP bar), and keeps its width when the XP bar changes size.
- A second row ("Double bar", the rows of blocks that hide when empty) dropped right against its bar keeps its place and its full width: it merged into the bar and shrank, its names cut short.
- Applying a ready-made layout keeps your style (it went back to the automatic one).
- After a loading screen (boat, portal, instance), the durability and other blocks no longer stay on "n/a": Tessera reads them again once the game is ready.
- WoW Forever characters with the same first name (Ellen Kemp, Ellen Sept) no longer share their gold line and their profile: Tessera recognizes each one by its full name and its ruleset, and the FlareUI styles find their font for it again.

## 1.0.0-rc5 — 2026-10-15

- Demo mode (Help tab, welcome window, /tessera demo): every block at once, sorted by category, with sample values. Its banner switches the styles and can hide the game's interface, for screenshots. Your layout comes back when you leave.
- Placement mode made easier: a cross on the hovered block hides it, arrows replace it with another block in the exact same place, and a right-click opens the quick menu. What you can do with the hovered block shows in a panel under the banner.
- Replacing blocks: a hidden block takes the place, a shown block swaps places, and the spacers of the ready-made layouts can be replaced by blocks. New help topic "Replacing blocks".
- Nine new styles: Runestone (text only, black and white), Grimoire, Parchment and Arcane, and five made of the game's own frames: Royal Seal, Ironforge, Runeblade, Ember and Sylvan.
- The FlareUI, ElvUI and EllesmereUI styles can be picked without that addon: they are then an imitation, and the chat says what differs. ElvUI and EllesmereUI no longer look alike. The FlareUI styles use the font of FlareUI's XP bar (pick the style again to get it).
- "Value shown" (Blocks tab, Text): gold (coin icons or letters, gold and silver, rounding, thousands separator), bags, XP, durability, FPS, latency, seconds on the clocks, coordinates, friends and guild, reputation.
- New ready-made layout "Double bar": the top bar and a second bar of WoW Forever blocks. The quick tour lets you try every layout on your screen.
- Placement: a single block slips in between two merged blocks, a second row put back against its bar stays centered under it, and the names under the blocks no longer overlap.
- Group loot block: the game's official names for the loot methods. WoW Forever blocks show nothing rather than an error if the game changes.
- Help completed, and split into short texts that are easier to translate on CurseForge.

## 1.0.0-rc4 — 2026-10-13

- Three new blocks (hidden by default, add them from the Blocks tab): Mana regeneration (per 5 seconds, the value while casting in combat), Character stats (the stat of your choice on the block, all of them in the tooltip) and Group loot (loot method, threshold, master looter; click: /roll).
- Durability tooltip: the repair cost of your equipment.
- General tab, new Tooltips section: tooltip size, and tooltips only while holding Alt.
- New logo, drawn in high definition: sharp in the addon list, on the minimap button and on large screens.
- About tab: a fuller account of how Tessera is made, what the author does and what the AI does.

## 1.0.0-rc3 — 2026-10-11

- New ready-made layout "Around the gryphons": two groups in the bottom corners of the screen, on both sides of the action bars, WoW Forever blocks included. Ready-made layouts are now picked in a list (Look tab), with a description of each one.
- New "Replace with..." (quick menu, or next to the block list in the Blocks tab): puts another block exactly in a block's place, with its look, without moving the others; or swaps two shown blocks.
- Screen edges: drop a group against an edge and Tessera offers to stick it there (no border on that side, stays put on any screen). Along the top or bottom, a bar can be stretched over the whole width: spacer blocks fill the room (blocks on the left, center, right or spread) and the blocks keep their size. Setting in the Look tab (ask, always, never).
- New ready-made layouts in the spirit of desktop taskbars and menu bars: Stormwind Stained Glass, Cathedral Rose Window, Tirisfal Orchard and Gnomeregan, with the clock, FPS, latency and volume where you expect them.
- New "Add a spacer" (quick menu): an empty block on the left, right, above or below a block, slipped in between if another block is already there; in a stretched bar it takes room from the other spacers.
- New styles "FlareUI Square", "Blizzard Modern Square" and "Blizzard Classic Square": square corners, a plain dark background, a thin border and a thin line between merged blocks. The line is also an option of every style (Frame tab, Separators), on by default in the layouts showing the WoW Forever blocks.
- New Look tab: the style of the blocks, how groups look, screen edges, ready-made layouts and sharing are now in one place (they were spread over the General and Profiles tabs). The options window is larger and roomier, and shrinks on small screens so blocks still fit on both sides of it.
- Group look (Look tab): fused (one bar, one border, as before), tiles (each block keeps its frame, with a small adjustable joint, like a mosaic) or separate (each block keeps its whole frame and blocks no longer merge; replaces the "Merge blocks" option). A single group can have its own look: quick menu, Group look. Existing profiles keep their look.
- Share only a style (the look) or only a layout (the placement) as text, from the Look tab. One import window reads a style, a layout or a whole profile, and first lists what is missing on this computer (another addon's blocks, LibSharedMedia fonts or frames, the interface a style matches, WoW Forever blocks): those parts are skipped or replaced by the default font or frame.
- Quick tour: seven short steps on first launch, and again from the Help tab. The help was reviewed for the new tab, and the placement banner and the tooltip of unlocked blocks now mention what the quick menu offers (add a spacer, replace with..., group look).
- Round minimap button: click for the options, right-click to lock or unlock the blocks, drag it around the minimap. /tessera minimap still hides or shows it.
- Blizzard's Edit Mode: when a Tessera bar stuck to the top or bottom covers Blizzard frames (action bars, menu, minimap...), Tessera offers a copy of your Edit Mode layout, "My layout (Tessera 1)", where only those frames move, and activates it. Your layout is never changed. "Back to my layout" and "Delete the copies" (only Tessera's unchanged copies, never a layout of yours) are in the Look tab. Tested on Blizzard's interface (Modern, Classic); with another interface, results may be unexpected.
- New blocks and ready-made layouts are drawn above Blizzard's action bars (layer "High"), so a bar along the bottom passes in front of the gryphons; the layer can still be changed (Blocks tab, Display). Existing blocks keep their layer.
- The Broker tab becomes the DataBroker tab, in two parts: "Plugins as blocks" (other addons' DataBroker plugins as Tessera blocks, moved from the Launchers tab) and "Sharing and mode" (sharing Tessera's blocks with Titan Panel, Bazooka..., DataBroker mode). The Launchers tab keeps the minimap buttons.
- Help rewritten with one topic per tab (Blocks, Look, Blizzard's Edit Mode, General, Launchers, DataBroker, Profiles, Help and About), tooltips updated, and /tessera preview forever (the WoW Forever blocks with sample values) added to the help and the command list. Button texts too long for their button (in any language) are made smaller instead of spilling out.
- Fix: choosing a ready-made layout showed the "reset everything" message in the chat; it now says which layout was applied.
- Fix: switching to another layout or profile could raise a Lua error ("Cannot anchor to a region dependent on it") when two blocks swapped places.
- Fix: a column stuck to the bottom of the screen piled up its blocks; the whole column now stays visible above the edge.
- Fix: spacers did not follow the layer (strata), opacity or hide options chosen for all blocks, and could stay hidden behind the action bars.
- Releases: the English and French strings are sent to CurseForge's localization tool automatically, and community translations are added to the addon.

## 1.0.0-rc2 — 2026-10-11

- When an interface with a matching style is installed (FlareUI 1.x or 2.x, ElvUI, EllesmereUI), a window shows that style on sample blocks and offers it. Tessera no longer changes the style of your blocks on its own.
- DataBroker mode: turning it off now only applies to the display addon detected at that moment (another one installed later offers the mode again, with its explanation window). The Broker tab shows the current state and can go back to the automatic choice.
- Opening Blizzard's Edit Mode also unlocks the blocks (option in the General tab).
- New "Bring blocks back on screen" button and /tessera recover command, for groups that stick out of the screen.
- Icons (Frame tab): the same size for every block, a square or round frame with a thin border (the color you want), and black and white, for Tessera's blocks, launchers and DataBroker blocks. The Transparent style uses square icons of the same size by default.
- After an update, a window offers to read what's new.
- The Help tab is now split into topics: a short summary first, then pick a topic on the left. Several tooltips were updated.
- The Version tab becomes About, laid out like the Help tab: an About topic (version, author, translators, license, source code) and a Changelog topic.
- Key bindings now have their own Tessera category in the game's key bindings, like other addons.
- New WoW Forever blocks: Comprehension (scroll-reading skill and the scrolls in your bags), Camping (camp buffs and campfire kit cooldown, a click lights a campfire) and Honor. The Legacy points tooltip now shows your challenges completed per category. Like every block, they can be shared with DataBroker display addons. WoW Forever is in beta: these systems may change.
- Reset everything (Profiles tab, Blizzard's AddOns settings or /tessera reset) now really erases all of Tessera's saved data and reloads the interface, as on a first install.
- Ready for community translations with CurseForge's localization tool.
- Blocks shown from the options are now placed evenly on both sides of the window, and never over Blizzard's action bars, minimap or chat.
- The placement banner steps aside while the options window is open, and remembers where it is dragged; it is not shown while Blizzard's Edit Mode is open.
- Professions: a click on a gathering profession (herbalism, mining, skinning) opens the professions book on WoW Forever; the talents block opens the talents with Blizzard's own button. The weapon skills block now works on WoW Forever.
- New Legacy points block (WoW Forever): your points, the next reward and every reward of the track in the tooltip, a progress bar toward the next reward, and a click opens the Legacy panel.
- Fix: hiding all blocks with the key binding during combat left their invisible click buttons active; the blocks are now hidden when combat ends.

## 1.0.0-rc1 — 2026-10-10

- First public version (release candidate).
- More than 35 information blocks: gold (with history), bags, durability, FPS, latency, time, XP, coordinates, friends, guild, group, quests, reputation, currencies, professions, weapon skills, talents, mail, whispers, reagents, ammo, instances, played time, goal and more.
- Launcher blocks made from minimap buttons and addon compartment entries.
- DataBroker: add other addons' DataBroker objects as blocks, share Tessera's blocks with Titan Panel, ChocolateBar, Bazooka and others, and a DataBroker mode used automatically when such an addon is installed, explained on first use and easy to turn off.
- Blocks merge like mosaic tiles in every direction; spacers (empty, line or text), undo, alignment guides, snapping to Blizzard frames, frozen groups, global and group scale.
- Blocks with nothing to show hide themselves, in a second row under the main bar.
- Styles matching FlareUI (2.x and 1.x looks), ElvUI, EllesmereUI and Blizzard, plus Clean and Transparent; per-block text, frame, opacity, progress bar, thresholds, show on hover, alerts and click actions.
- Profiles with export / import, ready-made layouts and an automatic dungeon / raid profile; accessibility options; English and French.
