# The order of events

Everything in `game/steps/` that has a beginning and an end is a `StoryStep`: a node that is added,
plays its part in `perform()`, returns an outcome and is freed.

```
Director
├─ TitleMenu          new case, continue, or animations
├─ AnimationViewer    └─ AnimationDemo, one for each action
├─ ChapterRunner      once for each chapter: card, intro, board, suspects
│  └─ Investigation   until all photos of the room are taken
├─ LastPhoto
├─ Report             leads to one of the endings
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
| `last_photo_places.tscn` | `LastPhoto`, `FreezeEnding` |

These nodes stay for the whole game and help the steps. The first three are in `game/director.tscn`:

| Node | Does |
| --- | --- |
| `Detectives` | walks the characters about and takes photos |
| `DialogueActing` | faces, mouths and poses while somebody speaks |
| `CaseFileOpener` | opens the case file when its button is pressed |
| `GameState` (autoload) | progress and settings, and the files they are kept in |

## Waiting and stopping

A step waits with `await`, for example `await ui.say(lines)`. When a node is freed, Godot forgets
what it was waiting for, so nothing has to be cancelled by hand. To abandon a running game, free
the `Director`. Do it from outside: a node cannot be freed inside one of its own signals.
