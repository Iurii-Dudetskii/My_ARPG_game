extends AudioStreamPlayer2D

func _ready():
		stream.loop = true
		play()
		
func _process(_delta):
	pass
