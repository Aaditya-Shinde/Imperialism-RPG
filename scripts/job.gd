extends Node

class_name Job

var title: String
var sallary: float
var company: StringName

static func create_job(title, sallary, company) -> Job:
	var job = Job.new()
	
	job.title = title
	job.sallary = sallary
	job.company = company
	
	return job
