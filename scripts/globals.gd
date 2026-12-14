extends Node

var emails = []
var jobs = []
var current_interview_job: Job = null
var hired_jobs: Array = []
<<<<<<< Updated upstream
<<<<<<< Updated upstream
=======

# Global language choice set in main scene ("english" or "xhosa")
var selected_language: String = "english"
>>>>>>> Stashed changes
=======

# Global language choice set in main scene ("english" or "xhosa")
var selected_language: String = "english"
>>>>>>> Stashed changes

signal email_updated
signal jobs_updated

var corporate_job_titles = [
	"Software Engineer",
	"Product Manager",
	"Financial Analyst",
	"Operations Manager",
	"Data Scientist",
	"Marketing Manager",
	"Account Executive",
	"UX/UI Designer",
	"Project Manager",
	"Executive Assistant",
	"Accountant",
]

var corporate_companies = [
	"Nike",
	"Amazon",
	"Google",
	"Apple",
	"Microsoft",
	"JPMorgan Chase",
	"Goldman Sachs",
	"Meta",
	"Netflix",
	"Deloitte",
	"Coca-Cola",
	"Walt Disney",
]

var suburban_job_titles = [
	"Maid",
	"Domestic Worker",
	"Retail Associate",
	"Customer Service Rep",
	"Line Cook",
	"Administrative Assistant",
	"Delivery Driver",
]

var suburban_employers = [
	"Oakwood Estates",
	"Suburban Care Co.",
	"Greenfield Market",
	"Cedarwood Bistro",
	"Hillcrest Homes",
	"Valley Services",
]

var rural_job_titles = [
	"Toilet Cleaner",
	"Janitor",
	"Street Sweeper",
	"Dishwasher",
	"Custodian",
	"General Laborer",
]

var rural_employers = [
	"Metro Sanitation",
	"Township Maintenance",
	"District Grounds",
	"QuickClean Services",
	"Roadside Diner",
]


func _ready() -> void:
	# Seed one job from each district
	_spawn_corporate_job()
	_spawn_suburban_job()
	_spawn_rural_job()
	job_loop.call_deferred()


func get_job_district(job: Job) -> String:
	if job == null:
		return "corporate"
	if job.title in rural_job_titles or String(job.company) in rural_employers:
		return "rural"
	if job.title in suburban_job_titles or String(job.company) in suburban_employers:
		return "suburban"
	if job.title in corporate_job_titles or String(job.company) in corporate_companies:
		return "corporate"
	if job.sallary >= 75000.0:
		return "corporate"
	elif job.sallary >= 35000.0:
		return "suburban"
	return "rural"


func add_email(email):
	emails.append(email)
	email_updated.emit()

func remove_email(email):
	emails.erase(email)

func add_job(job):
	jobs.append(job)
	jobs_updated.emit()

func remove_job(job):
	jobs.erase(job)

<<<<<<< Updated upstream
<<<<<<< Updated upstream
func job_loop():
	add_job(Job.create_job(job_titles.pick_random(), randi_range(50000, 100000), companies.pick_random()))
	var timer = Timer.new()
	timer.one_shot = true
	get_tree().root.add_child(timer)
	timer.start(500)
	timer.timeout.connect(func():
		timer.queue_free()
		job_loop()
	)

=======
func _spawn_corporate_job() -> void:
	add_job(Job.create_job(
		corporate_job_titles.pick_random(),
		randi_range(80000, 140000),
		corporate_companies.pick_random()
	))

=======
func _spawn_corporate_job() -> void:
	add_job(Job.create_job(
		corporate_job_titles.pick_random(),
		randi_range(80000, 140000),
		corporate_companies.pick_random()
	))

>>>>>>> Stashed changes
func _spawn_suburban_job() -> void:
	add_job(Job.create_job(
		suburban_job_titles.pick_random(),
		randi_range(36000, 58000),
		suburban_employers.pick_random()
	))

func _spawn_rural_job() -> void:
	add_job(Job.create_job(
		rural_job_titles.pick_random(),
		randi_range(18000, 32000),
		rural_employers.pick_random()
	))

func job_loop():
	var r := randf()
	if r < 0.34:
		_spawn_corporate_job()
	elif r < 0.67:
		_spawn_suburban_job()
	else:
		_spawn_rural_job()

	var timer = Timer.new()
	timer.one_shot = true
	get_tree().root.add_child(timer)
	timer.start(20)
	timer.timeout.connect(func():
		timer.queue_free()
		job_loop()
	)

<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
func _process(_delta: float) -> void:
	pass
