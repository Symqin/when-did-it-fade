# When Did It Fade

Two detectives. One missing person nobody will name. Find the hour.

![Time has stopped: the child sails a cardboard box through the childhood room](docs/images/childhood_room.jpg)

A cheerful Photographer and a quiet Archivist are given a form with one empty line: *last seen at*.
Take photos, look closer, and stop time to play along with the child who is hiding in every room.
Then connect the evidence on the deduction board. Seven rooms, six suspects, three endings, drawn in
coloured pencil.

![The two detectives question a suspect in the waiting room](docs/images/waiting_room.jpg)

A short story game made with Godot 4.7 (GL Compatibility renderer, no add-ons).
Which scene to open for which wish, and the house rules: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
The order of events in the game: [docs/GAME_FLOW.md](docs/GAME_FLOW.md).
Sounds and fonts: [CREDITS.md](CREDITS.md).

## Open, run, test, export

`godot` stands for the Godot 4.7 program.

- **Open:** import `project.godot` in the project manager, then open `game/main.tscn`.
  The very first time, Godot reports that the theme cannot be loaded; that is over once the
  import has finished.
- **Run:** press F5, or `godot --path .`
- **Test:** `godot --headless --path . res://tests/run_tests.tscn`
  runs everything in about four minutes. The exit code is 0 when all is well and 1 when something
  failed. Add names to run only some: `-- save story`. A new file `tests/<name>_test.gd` with a
  function `run(check)` is found by itself. On a fresh copy run
  `godot --headless --path . --import` first.
- **Play the real scenes automatically:** `godot --path . res://tests/playthrough_real.tscn`
  It takes about two minutes, needs a window, saves pictures in `user://playthrough` and lists
  all errors. Parts can run at the same time, such as `-- --until=4` and `-- --from=5`.
- **Try real clicks and keys at any window size:**
  `godot --path . --resolution 812x375 res://tests/manual/real_input.tscn`
  It reports what is missing or covered; pictures go to `user://real_input`. The other scenes in `tests/manual/` show every character
  pose, room and panel.
- **Export:** *Project > Export* has presets for Windows, Web and Android; export into `export/`
  (ignored by git).
- **Android signing:** until 1.0 the app is exported as a debug build (*Export With Debug*), signed with Godot's own debug key. Always use the same `debug.keystore`, or players cannot update.

The player's progress and settings are kept in `user://`; only `game/game_state.gd` touches them.

## Change something

**A line of dialogue.** Find it in `story/data/` and change `text`. `mood` picks the face; the
moods a speaker has are the files `portrait_<speaker>_<mood>` in `assets/art/portraits`.
`"reaction"` adds a laugh, a sigh or a short word before the line; the ones a speaker has are listed
on their node under `Voices` in `audio/sound.tscn`. Use it rarely.
Tips and prompts are there as well. Words on fixed buttons, such as "Next", are in `ui/`.

**A chapter.** Copy a chapter file in `story/data/` and give every photo a new id. Make its room in
`stage/rooms/` and give the spots there the same ids. Add the file name to `CHAPTER_FILES` in
`story/story_library.gd`; the last chapter in that list is where the story ends. Add a mood for the
music to the list of the `Music` node in `audio/music.tscn`, the clock's hour to `report.json`,
and the way to the next room to `corridors.json`. When the detectives would cover something,
give the room its own places under `PlacesByRoom` in `game/steps/chapter_runner.tscn`.

**A question.** `"kind"` in the chapter file says how it is answered: `photos` (the usual one,
it can be left out), `choice` (one of a few sentences) or `order` (put things in order).
In a `choice`, `{ "note": "bear" }` offers what the Archivist wrote about that spot, also in an earlier room.
In `photos`, `"replies"` can hold an answer to a wrong photo, by its id. A new kind
needs a class that extends `Question` in `story/` and a board that inherits
`ui/screens/question_board.tscn`; `GameUi` picks the board.

**Everything else** (rooms, characters, animations, sounds, colours) is changed in the editor:
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) says which scene to open.

Run the tests afterwards: they notice missing drawings, unknown photo ids, spots outside the
room, lines that are never said, files that nothing uses, and broken house rules.
