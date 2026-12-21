extends Resource
class_name VoiceProfile

@export var font: Font
@export var font_size: int = 24
@export var voice_blips: Array[AudioStream] = []
@export var char_delay: float = 0.035
@export var pitch_min: float = 0.95
@export var pitch_max: float = 1.05
