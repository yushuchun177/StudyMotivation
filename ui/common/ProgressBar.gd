extends ProgressBar

func set_ratio(value: float, maximum: float = 1.0) -> void:
	max_value = maximum
	self.value = clampf(value, 0.0, maximum)
