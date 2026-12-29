# How the game is put together

Everything you see or hear is a scene. Open it in the editor, look at it, drag it, retime it.
Scripts only say how things behave.

## The scene tree of the game

```
Main                     game/main.tscn          open this one to see the whole game
├─ GameUi                ui/game_ui.tscn         heading, dialogue, menus, boards, cards
├─ StageView             stage/stage_view.tscn   the picture; GameUi takes it into its page
│  ├─ a Room             stage/rooms/*.tscn      backdrop, curtain, things to press
│  ├─ the Actors         stage/characters/*.tscn photographer, archivist, woman
│  └─ a SuspectFigure    stage/suspects/*.tscn   careful, mirror, applause, later, clockman, trophy
└─ Director              game/director.tscn      the order of events
   ├─ Detectives, DialogueActing, CaseFileOpener
   └─ the step that is running                   game/steps/, see GAME_FLOW.md

Sound (autoload)         audio/sound.tscn        one player for each sound, and the Music
GameState (autoload)     game/game_state.gd      progress and settings
```

`game` knows all other folders. `stage` and `ui` never know each other or `game`; they report
with signals. `story` holds the words (JSON files and the small classes for them), `assets` the
drawings, sounds and fonts, `tests` the checks.

## I want to change ...

| Wish | Open |
| --- | --- |
| words, tips, questions, answers | `story/data/*.json` |
| the case in another language (the menu stays English) | `story/translations/dialogue.<locale>.po`, named in `PlayerSettings.LANGUAGES` |
| where a room's things and pressable spots are | `stage/rooms/<room>_room.tscn` |
| how a character looks or moves | `stage/characters/<name>.tscn` |
| how pale people turn at a hint | `stage/look/stage_look.gd` |
| the shadow under the child | Shadow in `stage/rooms/*_view.tscn`, moved by the steps of her game |
| the credits | `assets/credits.txt`; the licences of fonts and engine are added by `credits_screen.gd` |
| the icon of the game | `assets/art/icon/`, named in `project.godot` and `export_presets.cfg` |
| how a suspect looks | `stage/suspects/<name>.tscn` |
| the eyes when a feeling has just come up | `peak_eyes` in `*_expressions.tres`, `peaks` in `ui/portraits/*_face.tscn` |
| how mouths move while talking | `stage/characters/speaking.tres`, pictures in `*_expressions.tres` |
| the eyes in the middle of a blink | `closed_eyes` in `*_expressions.tres` |
| how fast a posture is taken | `_POSTURE_SECONDS` in `stage/actor.gd` |
| the hands of a suspect | animations `rest` and `talk` of the node Hands in `stage/suspects/*.tscn` |
| where the detectives stop in a room | PlacesByRoom in `game/steps/chapter_runner.tscn` |
| the second hand and the dust | SecondHand and Dust in `stage/rooms/*_room.tscn` |
| how a suspect comes in and leaves | `stage/suspects/ways/<name>_ways.tres` |
| the pencil line around things to press | `stage/rooms/pencil_frame.gdshader`, colours in `spot_theme.tres` |
| rain, curtains, dust | `window_rain.tscn`, `cloth.gdshader`, `floating_bits.gd` in `stage/props` |
| the weight when somebody stops walking | the animation `stop` of the character |
| the pinned drawing, the friends outside the windows | `stage/props/*.tscn` |
| what the child sees while time is frozen, and her game | `stage/rooms/*_view.tscn`: `start` and `step_1`, `step_2` ... in GamePlayer, with their sounds; `miss_1` ... for a wrong press; `hold_` and `let_go_` + spot id in HoldPlayer; the words are `"game"` in the chapter file |
| where people stand at the door, on arrival, for the last photo | `game/places/*.tscn` |
| the corridor: doors, light and shadows after each chapter | `progress` in `stage/rooms/corridor_room.tscn` |
| where people stand in the corridor | `game/steps/corridor.tscn` |
| how a right answer is picked up and laid back | `Motion.lift`, `PhotoCard.settle`, `SEEN_SECONDS` in `question_board.gd` |
| the new photo that slides to the counter | `ui/parts/photo_print.tscn`; not on an upright phone, where it would cross the words |
| how the message on the phone is typed | `ui/screens/phone_screen.tscn` |
| where people stand while a suspect is questioned | `game/steps/chapter_runner.tscn` |
| where the woman walks at the end, and the waits | `game/steps/close_ending.tscn` |
| where the Archivist walks when she is alone | `game/steps/file_ending.tscn` |
| the two moments when the picture comes closer | markers `ChildFound` in `close_ending.tscn` and `SeenClosely` in `last_photo.tscn`; speed in `Frame` of `stage/stage_view.tscn` (`picture_lens.gd`). Keep it to these two |
| the scenes without words | `stage/cutscenes/*.tscn`, animation `play` |
| the girl in them | `stage/characters/girl.tscn`, the woman's scene with other proportions and another jumper; `play` sets her `pose`, `facing` and mood |
| distances and camera timing of the detectives | `Detectives` in `game/director.tscn` |
| a sound: file, volume, pitch | `audio/sound.tscn` |
| how the music sounds in a chapter | `audio/moods/*.tres` |
| the melodies, their order and the rest between them | `audio/music.tscn` |
| what is heard in a room | `audio/ambience.tscn` |
| colours, fonts, buttons | `ui/theme/` |
| the four page layouts and their sizes | `ui/layout/*.tres`, chosen by `screen_layout.gd` |
| a panel or a screen | `ui/panels/`, `ui/screens/` |
| the order of events | `game/director.gd`, then the step it runs |

In the interface an ink outline means "this can be pressed"; paper that is only read has a soft
shadow and no outline. The yellow button is the one that goes on.

Rooms, close-ups, suspects and cutscenes are loaded when they are needed, by the path of their file, so
a phone never holds all of them at once. The room behind the markers in `game/places/` and `game/steps/`
(`RoomGuide`) is loaded in the editor only. Where the spots of all rooms are is also in
`stage/rooms/room_plans.json`, because opening every room at the start takes seconds. Nobody edits that
file: it is written by itself whenever the game or the tests run from the editor. Commit it with the room.

Positions on the stage are in room units: a room is 640 x 400 and people stand at y 386.
Numbers you can tune are in the Inspector; hold the mouse over a name to read what it does.

## How to ...

**Retime an animation.** Open the scene, select its AnimationPlayer, choose the animation in
the Animation panel at the bottom, and drag the keys. Press the play button there to look.

**Move a thing that can be pressed.** Open the room scene, select the spot and drag or stretch
it. The photo of it follows. Its `id` must be the one in the story file. With `hold_seconds` it has to be
held down; the `hold_...` animation in the child's scene must be exactly as long.

**Change the child or the friends outside.** Then take their photos again with
`tests/manual/take_closeups.tscn`; the script says how.

**Add a room.** Right-click the base room scene in `stage/rooms/`, choose *New Inherited Scene*,
set the backdrop and place the spots. Add the scene to `SCENES` in `stage/rooms/room_plan.gd`. Then add
the chapter, see the README.

**Add a character.** Duplicate the character scene that is most like the new one and swap the
pictures. The root must stay an `Actor` with its origin on the floor between the feet. Add the
scene to `Cast` in `stage/stage_view.tscn`, a player for the steps to `audio/sound.tscn`, and body language to
`game/dialogue_acting.gd`.

**Add a mood.** Add the face to the character scene and to the portrait of the speaker, then use
its name as `mood` in the story files.

**Change a sound.** Open `audio/sound.tscn`, select the player and drop another file on
*Stream*. Several files in an `AudioStreamRandomizer` are played in turn at random; *Random
Pitch* and *Random Volume* keep repetitions from sounding the same.

**Add a sound.** Add a name at the end of `Effect` in `audio/sound.gd` and a player below
`Effects`, then connect the two in *Effect Players* of the root node. Credit the file in
`CREDITS.md`.

**Move somebody in a scene of the story.** Open the step in `game/steps/` and drag the marker.
The room behind the markers is only there to help in the editor.

## House rules

`tests/project_rules_test.gd` checks those marked with ✔.

- **A thing in the game is a scene**; a script holds behaviour. ✔ No node is made with `.new()`
  and nothing is painted with `_draw` in `stage/` and `ui/`. The exceptions are listed in that
  test, each with its reason.
  ([Scenes versus scripts](https://docs.godotengine.org/en/4.7/tutorials/best_practices/scenes_versus_scripts.html))
- **A step or helper without anything to place or tune stays a script.** `TitleMenu` and `Report`
  are plain logic, so they have no scene.
- **A scene works by itself.** It never reaches up or sideways: its owner calls its functions,
  and it answers with signals. Inside a scene use `%UniqueName`.
  ([Scene organization](https://docs.godotengine.org/en/4.7/tutorials/best_practices/scene_organization.html))
- **Files lie beside what they belong to**, in `snake_case`; ✔ nodes are in `PascalCase`, and
  ✔ no drawing, sound or script is left over.
  ([Project organization](https://docs.godotengine.org/en/4.7/tutorials/best_practices/project_organization.html))
- **Characters are cutouts**: pictures on a skeleton, moved by an AnimationPlayer with few keys.
  ([Cutout animation](https://docs.godotengine.org/en/4.7/tutorials/animation/cutout_animation.html))
- **What moves by itself on the stage has `set_time_rate`**, because time can freeze. Nothing
  there reads the clock in another way.
- ✔ Every script starts with a `##` line, is typed and stays under 250 lines. It does one job.
- Whole words for names. A comment explains *why*; the code explains *what*.
- No text of the story in code. Styles come from the one Theme.
- A script that waits (`await`) belongs to a node; freeing the node ends the script.
