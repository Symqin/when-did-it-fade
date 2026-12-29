# The order of events

Everything in `game/steps/` that has a beginning and an end is a `StoryStep`: a node that is added,
plays its part in `perform()`, returns an outcome and is freed.

```
Director
├─ TitleMenu          continue, new case, load a case, settings, sketchbook (animations), quit
├─ AnimationViewer    └─ AnimationDemo, one for each action
├─ ChapterRunner      once for each chapter: card, intro, board, suspects
│  └─ Investigation   until RoomProgress has every photo and note, and the player is done
├─ Corridor           after each chapter but the last: a talk and one choice
├─ LastPhoto
├─ Report             leads to one of the endings
├─ FileEnding         an hour that is not true: back to the report, or to the title
├─ FreezeEnding       back to the report, or through all chapters again
└─ CloseEnding        back to the title
```

`Director.perform()` and `_play_case()` read like this list; start there. The scenes of the steps
are set in the Inspector of `game/director.tscn`.

A step has a scene when there is something to place or tune: markers for the people, seconds for
the waits. `TitleMenu` and `Report` have neither and are only scripts. Places that two steps share
are scenes in `game/places/`, so moving a marker there changes both:

| Scene | Used by |
| --- | --- |
| `door.tscn`, `first_places.tscn` | `ChapterRunner`, `FreezeEnding` |
| `last_photo_places.tscn` | `LastPhoto`, `FreezeEnding`, `FileEnding` |

These nodes stay for the whole game and help the steps. The first three are in `game/director.tscn`:

| Node | Does |
| --- | --- |
| `Detectives` | walks the characters about and takes photos |
| `DialogueActing` | faces, mouths and poses while somebody speaks |
| `CaseFileOpener` | opens the case file when its button is pressed |
| `SettingsOpener` | the settings during a case, also over a board, and the way back to the title |
| `GameState` (autoload) | progress of up to three cases and settings, and the files they are kept in |

## The child and her games

While time is frozen a room shows what the child saw (`ChildView`), and she can be played with.
`"game"` in the chapter file lists the places to press, in order. With `"wrong"` all of them can be
pressed, and these lines answer a press on the wrong one; without it only the next one is there. A step can
have a `"tip"` of its own; the others use the tip of the game. Every finished step is saved.
Before those lines she reacts herself (`miss_1`, `miss_2` in her scene). In the school hall and the waiting
room she has to be held: the picture shows how far it is, and letting go early costs nothing. Holds get longer
in the hall (0.8 s, 1.6 s, a tap) and shorter in the waiting room (1.6 s, 0.8 s, a tap).
After the last step she can be photographed. In the office two stamps are followed by three hops,
one foot, one foot, both feet; the last one ends exactly as her photo (`closeup_skipping`) shows her. In the chapter with `"alone_until"` the Archivist is
alone, and takes the photo herself. At the very end `CloseEnding` turns this round: the player
looks at the wardrobe, counts (`CountScreen`), opens it with one more press, and finds her.
What she says at that wardrobe (`"last_door"`) depends on the choice in the last corridor.
The colours, the music and the birds come back together, with the curtain.

A last page with a `"last_line"` (`EndingPage`) stops before its last field, and the player fills it in.
The other last pages fill themselves in.

## Silence

`Sound.hush_music()` is real silence: from the last photo until its closing lines, while the Archivist is
alone in `FileEnding`, and in `CloseEnding` from the count to the curtain. Whoever asks for it ends it with
`Sound.resume_music()` or `Sound.restart_music()`. `TitleMenu` does so too, for players who leave in between.

## Photos and notes

The Photographer takes photos, the Archivist writes notes. Every look of hers is kept in the case
file, but a room only waits for the notes that one of its questions asks for: an answer of the form
`{ "note": "bear" }`. `RoomProgress` counts both. Her words stand once, in the spot itself.
Who looks at something stands where the least is hidden of what nobody has seen yet (`Detectives.keep_clear`).

Only what is pressed last while they are busy is remembered (`RememberedPress`); they go there next. Freeze time,
the other detective and a complete room make them forget it, and presses during a talk do not count.
`"meanwhile"` in a chapter file lets its first suspect comment after so many photos (`"after_photos"`), in the first
round only. In the first room the second photo brings the tip `"first_freeze"`, as long as the child has no photo.

With a gamepad, left and right on the cross (or the shoulder buttons, which are Tab) go through everything
that can be pressed, in a circle; the stick walks. `ui.show_prompt` gives the focus to the one thing in the picture.

A wrong answer brings a reply, the second one also the `"nudge"`, and from the third on the `"second_nudge"`.
In a question about photos the reply to a wrong one can stand under `"replies"`, by the id of the photo;
without it the Archivist only says no.
In a `choice` the `"nudge"` comes with the first wrong answer; see `Question.patience()`.

## Saving

The game is saved after every photo, look, question, suspect and corridor choice. The endings save nothing:
after any of them the case can be opened again at the report. When a file cannot be written, `GameState`
emits `save_failed` and `Main` shows a note.
`GameState.finished` holds the names of the parts that are over, for example
`kitchen/question_0`; `ChapterRunner` and `Director` leave those out when the player continues.
`office/photographer_back` is the reunion of the detectives. Cases saved before it had a name are recognised by
what comes after it.
The name of a question is its `"id"` in the chapter file. Questions can be moved and new ones can be put
between them, but an `"id"` never changes: saved cases would ask that question once more.
A question that was put in front of others is not asked when one of those behind it is answered
already, and a suspect whose question is answered has no statements asked afterwards.

## Cutscenes

A cutscene is a scene without words in `stage/cutscenes/`. Its animation `play` is all there is to it,
sounds included, so it is retimed in the Animation panel. `await stage.play_cutscene(id)` shows one; the ids
are in `CutscenePlace`. A press while "Press to skip" is seen skips it; the first press shows that note. Nothing depends on having seen one.

`View` is the camera. The node below it, with the place and everybody in it, is in the group
`still_ground`: a camera that comes closer is then no wind for the hair and no step for the feet
(`StillGround`). In `your_turn` the hops move `Figure` against `Targets`, which bends the knees, and the
`Swing` markers move the hands on top of the posture.

| Id | Shown |
| --- | --- |
| `opening` | by `Director`, before a new case |
| `snapshot`, `seven_sundays` | by `ChapterRunner`, after the question that has the entry `"cutscene"` |
| `developing` | by `LastPhoto`, before the photo is shown; its last picture stays until the photo is put down |
| `your_turn` | by `CloseEnding`, after the message has been sent; the last page comes out of its dark end |

## What the detectives remember

An `"echo"` in `corridors.json` names an earlier corridor (`"after"`) and what is said for each choice
there. `"echo_alone"` is the same for the Archivist, after the Photographer has left her.
`"echo_again"` answers what was chosen in this corridor in the round before "Freeze time";
`GameState.previous_choices` keeps that. A new case and saves from before it have none, and nothing is said.
`"lines_again"` and the texts ending in `_again` are for the second round, after "Freeze time".
That round is shorter: only the clock and the child have to be photographed, only questions with `"after_again"` are asked, and no suspect comes.

## Builds

`export_presets.cfg` has Windows, Web and Android. Android needs the SDK and a key in the editor settings
of whoever builds it, and a package name of their own; neither belongs into this folder.

## Waiting and stopping

A step waits with `await`, for example `await ui.say(lines)`. When a node is freed, Godot forgets
what it was waiting for, so nothing has to be cancelled by hand. To abandon a running game, free
the `Director`. Do it from outside: a node cannot be freed inside one of its own signals.
