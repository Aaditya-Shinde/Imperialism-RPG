extends Node

var emails = []
var jobs = []
var current_interview_job: Job = null
var hired_jobs: Array = []

signal email_updated
signal jobs_updated

var job_titles = [
	"Administrative Assistant",
	"Operations Manager",
	"Accountant",
	"Auditor",
	"Financial Analyst",
	"Human Resources (HR) Generalist",
	"Human Resources (HR) Manager",
	"Project Manager",
	"Executive Assistant",
	"Software Engineer",
	"Software Developer",
	"Data Analyst",
	"Data Scientist",
	"Systems Administrator",
	"Product Manager",
	"Civil Engineer",
	"Mechanical Engineer",
	"Electrical Engineer",
	"Marketing Manager",
	"Marketing Specialist",
	"Account Executive",
	"Graphic Designer",
	"Art Director",
	"UX/UI Designer",
	"Content Writer",
	"Editor",
	"PR Specialist",
	"Registered Nurse",
	"Nurse Practitioner",
	"Physician",
	"Physician Assistant",
	"Medical Assistant",
	"Phlebotomist",
	"Physical Therapist",
	"Pharmacist",
	"Pharmacy Technician",
	"Electrician",
	"Plumber",
	"Carpenter",
	"Automotive Technician",
	"Mechanic",
	"Customer Service Representative",
	"Chef",
	"Line Cook",
	"Bartender",
	"Retail Associate",
	"Teacher",
]

var companies = [
	"JPMorgan Chase",
	"Goldman Sachs",
	"Bank of America",
	"Deloitte",
	"PwC",
	"EY",
	"KPMG",
	"American Express",
	"Visa",
	"Google",
	"Microsoft",
	"Apple",
	"Amazon",
	"Meta",
	"Netflix",
	"NVIDIA",
	"Intel",
	"Cisco",
	"Adobe",
	"Salesforce",
	"HubSpot",
	"Shopify",
	"Spotify",
	"Nike",
	"Coca-Cola",
	"Procter & Gamble",
	"Walt Disney",
	"UnitedHealth Group",
	"CVS Health",
	"Johnson & Johnson",
	"Pfizer",
	"Mayo Clinic",
	"Kaiser Permanente",
	"Walgreens",
	"Abbott Laboratories",
	"Merck",
	"Home Depot",
	"Lowe's",
	"Walmart",
	"Target",
	"Starbucks",
	"McDonald's",
	"UPS",
	"FedEx",
	"Ford Motor Company",
	"General Motors",
	"Marriott International",
]


func _ready() -> void:
	job_loop.call_deferred()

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

func _process(_delta: float) -> void:
	pass
