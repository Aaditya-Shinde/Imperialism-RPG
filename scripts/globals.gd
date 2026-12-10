extends Node

var emails = []
var jobs = []

var timers = []

func _ready() -> void:
	jobs.append(Job.create_job("Big Boss", 200000, "test-company.com"))
	jobs.append(Job.create_job("Big Boss 1", 200000, "test-company.com"))
	jobs.append(Job.create_job("Big Boss 2", 200000, "test-company.com"))
	jobs.append(Job.create_job("Big Boss 3", 200000, "test-company.com"))

func _process(delta: float) -> void:
	for timer in timers:
		timer -= delta
