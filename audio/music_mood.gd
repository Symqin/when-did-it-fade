class_name MusicMood
extends Resource
## How the melody sounds in one chapter: loud and near, or quiet and far away.

@export_range(-40.0, 6.0, 0.5, "suffix:dB") var volume_db := -9.0
## Everything above this frequency fades. Low values sound far away.
@export_range(100.0, 20000.0, 10.0, "exp", "suffix:Hz") var cutoff_hz := 9000.0
