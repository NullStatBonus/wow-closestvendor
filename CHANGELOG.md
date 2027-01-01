# Changelog

## 1.18.1

- **Fixed: Self-Found characters could be sent to an auctioneer.** They now get vendors only.
- Fixed: Raw meat and fish in the WoW Forever reagent bag were not counted. Pet food warnings came too early.
- Fixed: Reagent warnings stayed on with the WoW Forever perk Reagent Economy. They now stop.
- Fixed: A map that refused the tracking arrow also lost its pin. The addon now keeps the pin and clears it later.

## 1.18.0

- **New: Shared notices.** Vendor routes and reminders can now share one stack with your other addons.
- New: **Theme.** Choose a theme for the Closest Vendor windows, or one theme for all compatible addons.
- New: **Notices.** Change the place, size and opacity of notices for this addon or for all compatible addons.
- New: **Supplies.** Compatible addons that sell items can now ask which supplies you watch.
- Changed: A toast that you moved or changed now joins the shared notices, with their place and look.
- Changed: Turn on **Show in its own group** to get your old place, size and opacity back.
- Changed: **Buttons.** The gear and close buttons now look the same as in our other addons.
- Changed: You can now set the size of the status window and notices from 25 to 250 percent.
- Changed: A notice shows the vendor, the distance and the reason. Chat still shows the other choice.
- Changed: A notice shows the Closest Vendor icon. Before, reminders and routes showed a map picture.
- Changed: Reminders that start together now show together. Before, you saw only the last one.
- Changed: **Settings.** All pages now have the same names, order and spacing as our other addons.
- Changed: **Commands.** `/cvn help` is now one short list. `/cvn help` with a topic shows the other commands.
- Changed: `/cvn get` now lists every setting. A wrong command, page or setting now gets one short answer.
- Changed: Text opacity and icon opacity of the status window are now two settings.
- Changed: New players start with the Classic theme. Your profiles keep the black windows.
- Changed: **Library.** Closest Vendor now includes LibThatThat 1.0.21.
- Fixed: Nameplates, targets and mouseovers in dungeons could cause many Lua errors. They no longer do.
- Fixed: Chat told you to reopen a merchant that the game hides. It now says that nothing was bought.
- Fixed: Art from other addons could show through the status window. The window now stays in one piece.

## 1.17.6

- Changed: **Colors.** Menus, questions, the vendor list and the debug report are now black, like the settings window.
- Changed: **Library.** Closest Vendor now includes LibThatThat 1.0.20.

## 1.17.5

- **Fixed: Ammo warnings and refills stopped on personal and named profiles.** Ammo now works on every profile.
- Fixed: Ammo settings were locked outside the Default profile. They now need only a bow, crossbow or gun.
- Fixed: A vendor question could be lost while another question was open. It now waits and then asks.
- Fixed: The reagent question did not appear after an ammo question. Reagents now ask after you answer.
- Fixed: Hiding the interface counted as No to a vendor question. The question now comes back.
- Fixed: The item list of `/cvn find` opened in a screen corner without a title. It now opens at the pointer.

## 1.17.4

- Changed: **About.** Compare active and embedded libraries at a glance. Find chat commands on the CLI tab.
- Changed: **Advanced.** Recording, Debug report and Clear each explain their action.

## 1.17.3

- Changed: **Windows.** Align the status title with the gear and show when Ammo is available.
- Changed: **Settings.** Require Default and a bow, crossbow or gun for Ammo controls. Preserve saved choices.
- Changed: **Close.** Use the shared slate button with a crimson hover.

## 1.17.2

- Compare nearby vendors in a shorter list. Choose a destination directly from its card when replacing a waypoint. Appearance and Restock now group related settings in tabs.
- Changed: **Tracker.** Low supplies stand out again. Shift-drag a row to move the tracker without changing your destination.
- **Fixed: Profiles was missing on WoW Forever.** Your personal profile now shows your full name. Saved assignments stay unchanged.
- Fixed: A missing character name or damaged settings hid Profiles. The page now explains how to get help.
- Fixed: A second sound switch did not mute reminders. Select Silent on the Sound page.
- Fixed: The Warning preview showed a toast.
- Fixed: You could not choose reagents to buy when warnings were off.
- Fixed: The settings cog had a gray box. The live title now shows only Closest Vendor.

## 1.17.1

- **Fixed: Short reports used only one line.** The text area now fills the report window.
- Fixed: Small Settings windows showed the page name twice.

## 1.17.0

- **New: Check the vendor, items, quantities and cost before you approve a refill.**
- Changed: Choose **This map** or **Closest** when two destinations are available.
- Changed: Use the chevron beside a status row to compare other vendors.
- Fixed: The status window could stop you from typing in chat.

## 1.16.0

- **New: Use Profiles to share settings and window positions or keep them separate for each character.**
- New: Create, switch, copy, reset and delete profiles in Settings.
- Changed: Existing characters keep their settings. New characters use the shared Default profile.

## 1.15.0

- **New: Compare nearby vendors before you set a waypoint.** Other vendors shows available titles from NorgannonDB.
- New: Choose a sound channel for each character.
- Changed: A small outlined arrow opens Other vendors from the status window.
- Changed: The status window has more space below the title and between rows.
- Changed: The settings sidebar groups Notifications, Status window and Sound under Appearance.
- Changed: Settings, notices, the status window and debug reports use shared controls.
- Changed: Choose a sound in Settings without playing it. Press Play to hear it.
- Changed: Missing sound packs stay silent until they load again.
- Fixed: Restock and six other settings pages still showed the old controls. All settings pages now use shared controls.
- Fixed: A scrollbar could appear beside the status window when all rows fit.
- Fixed: The status window could block typing in chat and other text boxes.

## 1.14.3

- **Fixed: Missing merchant data could cause too many ammo or reagent orders.** Closest Vendor now skips incomplete offers.
- Fixed: Best ammo could select a lower grade before all grades loaded.
- Fixed: Chat said you bought items even when the game refused the order. It now shows your request.
- Fixed: The addon could clear your map pin when it could not read the pin.
- Fixed: The addon could track a route after the game rejected its pin.
- Fixed: The demo could restore an old route over your new map pin.

## 1.14.2

- **Fixed: Your own settings come back after a test run with an old CheckThat.** Before, the test settings stayed on when CheckThat had no run end.

## 1.14.1

- **Fixed: Your own settings come back when you remove CheckThat during a test run.** Before, the test settings stayed on.

## 1.14.0

- **New: Test settings turn off when a CheckThat test run ends.** This also occurs when you stop a run early.
- New: Test settings turn on when a test run starts. Each run starts with the default settings.
- Fixed: The CheckThat reagent check said that no reagent was watched when the addon could not count a reagent. Now it gives no answer.

## 1.13.1

- **Fixed: A known vendor, trainer or auctioneer keeps its saved place when you stand a few steps away.** Before, its waypoint moved a little after each visit.

## 1.13.0

- **New: `/cvn test trainer` asks about the nearest profession trainer the addon knows.** You do not need a profession.
- Changed: The debug log tells where each vendor or trainer in a question comes from. It also gives the distance in yards.

## 1.12.0

- **New: `/cvn testsettings on` puts your settings aside while you run a test plan.** `/cvn testsettings off` brings them back.
- New: The CheckThat test plans turn test settings on at the start and off at the end. Your own settings stay as they are.

## 1.11.3

- **Changed: The debug log shows more of what the addon decides about buying, supplies and the status window.** CheckThat can check more of them without you.
- Changed: The debug log keeps the last 1000 lines. Before, it kept 300.

## 1.11.2

- **Changed: The debug log shows more of what the addon decides about vendors, trainers and waypoints.** CheckThat can check more of them without you.
- Changed: A click on an Artisan profession row says that trainer tiers are unknown only when the skill is near its limit.

## 1.11.1

- **Changed: The debug log shows more of what the addon decides about warnings.** CheckThat can check more warnings without you.

## 1.11.0

- **New: The addon works with the CheckThat test runner.** CheckThat can read the addon version and your settings. Without CheckThat, nothing changes.
- Fixed: The debug log records when you turn it off. Before, that line was missing.

## 1.10.0

- **New: `/cvn find` shows the nearest known sellers of a food, drink, pet food or class reagent item.** Type an item name or paste an item link. Pick a seller to set a waypoint.
- New: A **Find supplies** box at the end of the Home page runs the same search.
- New: When many items match, chat asks you to type more of the name.
- New: For food, drink and pet food, chat says the seller may not stock that exact item.

## 1.9.5

- **Fixed: A repair question no longer opens after you reach a merchant.** Before, a gear check could ask just after the merchant window opened.
- Fixed: After `/cvn demo`, your own map waypoint stays when the game cannot say what is there. Before, the addon could replace it.
- Fixed: When you stop `/cvn demo`, a waypoint you set very near a demo pin stays. Before, the addon could replace it.
- Fixed: `/cvn reagent` matches a reagent name in any case for accented Latin and Cyrillic letters. Before, only A to Z ignored case.
- Fixed: `/cvn settings` with a wrong page name lists `notifications` and `status-window`. Before, it left them out.

## 1.9.4

- **Fixed: The debug log keeps decisions and failures longer.** Before, durability and inventory events filled it in about 20 minutes.
- Fixed: `/cvn settings status-window` opens the Status window tab, and `/cvn settings notifications` works. Before, the first opened Appearance only and the second failed.
- Fixed: The addon remembers an Unfriendly trainer that only NorgannonDB lists. Before, it offered that trainer again.
- Fixed: When an auction house and a vendor are about the same distance, the closer one wins. Before, whole-yard rounding could choose the farther one.
- Fixed: The addon keeps your own map waypoint when it is near the addon waypoint. Before, it could remove yours.
- Fixed: After `/cvn demo`, the status window shows real rows when a timer fails. Before, the made-up rows stayed.
- Fixed: After `/cvn demo`, the addon does not set your old waypoint when the game cannot say what is there. Before, it could replace a newer waypoint.
- Fixed: A bind at the same inn is kept when you log out or reload at once. Before, the addon could lose the inn's position.
- Fixed: `/cvn reagent` accepts the reagent name in your game language. Before, only English names worked.
- Changed: Durability and inventory events start one check each burst. The addon removes old saved keys at login.

## 1.9.3

- **Fixed: When you bind again at the inn you are bound to, the addon learns where it is.** Before, a row click in a dungeon searched near your last position outside.
- Fixed: When you pick a seller from an old list, the addon checks it again. Before, it could route you to a vendor without your ammo.
- Fixed: When you unlearn a profession, its trainer waypoint goes away. Before, the waypoint stayed.
- Fixed: After `/cvn demo`, your own map waypoint comes back. Before, the demo removed it.
- Fixed: The status window updates when a timer does not start. Before, the window could stop updating.

## 1.9.2

- **Fixed: When you click a row, the open warning comes back after that trip.** Before, the warning was lost or blocked the other warnings.
- Fixed: After you answer No, the next warning waits for a map position. Before, it could stop and never show.
- Fixed: A trainer question closes when you change zone. Before, Yes could route you from the old place.
- Fixed: The bag space warning shows after you decline repair and ammo. Before, the addon did not ask about it.
- Fixed: When you change to a gun or to a pet that eats other food, the addon asks again. Before, it kept the old vendor.

## 1.9.1

- **Fixed: When you click Yes later, the addon buys only the ammo or reagents you still need.** Before, it bought the full amount, also after you bought some by hand.
- Fixed: Ammo and reagent buying works with items that you can use. Before, the addon could skip them on some clients.
- Fixed: A vendor keeps its arrows and bullets when its items load slowly. Before, the addon could forget that the vendor sells ammo.
- Fixed: "Best usable" ammo waits for the item data, then buys. Before, it said the merchant did not sell your ammo.

## 1.9.0

- **New: You can choose another seller from the status window.** A row with more than one known seller shows an arrow. Click the arrow to see up to three other sellers and pick one.
- Changed: The About page shows only the name, the version and what the addon does. `/cvn help` lists the commands.

## 1.8.0

- **New: The notification sound can come from a sound pack.** If another addon shares sounds through LibSharedMedia, they show after the built-in sounds. `/cvn sound <name>` accepts their names.
- Changed: When the sound pack is not available, the whisper ping plays. Your choice stays saved.

## 1.7.0

- New: The AddOns list shows the Closest Vendor icon and its settings pages.
- **New: With NorgannonDB, trainer questions show only trainers who teach your next tier.** This includes Artisan. Before, the addon showed the closest trainer, and that trainer could not always teach you.
- Changed: When you answer No, the addon asks about your next need. Before, it asked nothing more until the first need stopped.
- Changed: When you change zone, the addon closes the open question and asks again.
- Changed: The addon learns your hearthstone point at the inn.
- Changed: Without NorgannonDB, the addon does not route you to Artisan trainers.
- Fixed: The addon does not ask questions while you are dead. It asks when you are alive again.
- Fixed: When you close a merchant, the addon closes the purchase question. Before, the question stayed open.
- Fixed: The addon skips trainers and auction houses that will not trade with you.
- Fixed: Pet diets and reagent names show in your game language.

## 1.6.0

- New: `/cvn demo` shows real routes, questions and notifications. Then it sets your waypoint again.
- New: You can select one sound for all notifications.
- New: Move has Done and Cancel buttons. Previews do not change your settings.
- Changed: Route messages and reminders show as one type of notification: Toast (default) or Warning.
- Changed: Home holds the main settings. Ammo, Reagents and Supplies are under Restock.
- Fixed: Low rows in the status window are red.
- Fixed: The addon does not show vendors that are Unfriendly or Hostile to you.

## 1.5.0

- New: With NorgannonDB, the addon also uses its vendors in the new WoW Forever zones.

## 1.4.0

- New: `/cvn reagents on|off` turns reagent warnings on or off.
- New: One Supplies setting turns food, water, pet food and the healthstone reminder on or off.
- Changed: Ammo and Reagents each have their own setting.
- Changed: Settings pages are in alphabetical order. The status window page is last.
- Changed: In groups, the addon ignores pets of other players.
- Fixed: Ammo and reagent purchases wait for item data from the game.

## 1.3.0

- New: You can select the waypoint method: Automatic, TomTom, WaypointUI or the game waypoint (`/cvn nav`).

## 1.2.1

- Fixed: The addon does not ask about a trainer when your level is too low for the next tier.

## 1.2.0

- Changed: Each character has its own settings. All characters on the account share learned vendors, trainers and auctioneers.
- Changed: A new character starts with the earlier account settings or the default settings.

## 1.1.0

- New: Food, water and pet food warnings show the closest vendor. Pet food follows the diet of your pet.
- New: The addon reminds mages to conjure food and water. It reminds warlocks to make a healthstone.
- New: The status window and settings have a Supplies section.
- New commands: `/cvn food`, `/cvn water`, `/cvn petfood`, `/cvn sound` and `/cvn test food|water|petfood|remind`.

## 1.0.0

- New: A status window shows ammo, reagents, bag space, durability and professions. You can move it. Click a row to go to a vendor.
- New: The window is black by default for OLED screens. You can change its appearance.
- New: The addon buys reagents at merchants.
- New: The addon can route you to the closest auction house.
- Changed: The addon does not ask questions in dungeons, raids and battlegrounds.

## 0.5.0

- New: Class reagent warnings show the closest vendor for Mages, Rogues, Priests, Paladins, Shamans and Druids.
- New: You can set a reagent threshold and select each reagent.
- New: The chat message tells you why the addon selected a target.

## 0.4.1

- Changed: The on-screen message shows for approximately five seconds.

## 0.4.0

- New: When the addon selects a target without a question, chat shows its name, zone and distance.
- New: The same text shows on the screen. `/cvn notice off` hides it.

## 0.3.0

- New: The addon warns you when a profession is near its skill limit. It shows the closest trainer you used.
- New: When the closest target is on a different map, the question shows two targets.

## 0.2.0

- New: The addon buys ammo at merchants. It spends only the money you have.
- New: You can select the ammo type: same as equipped, best or cheapest.
- New: `/cvn buy ask` asks first. `/cvn buy off` stops purchases.

## 0.1.0

- First release for WoW Forever and Classic Era.
- The addon asks to route you to the closest vendor when your bags are almost full, your gear is damaged or your ammo is low.
- It shows the vendor with TomTom, WaypointUI, the game waypoint or a chat message.
- It has approximately 900 vendors. It learns more vendors when you open them.
