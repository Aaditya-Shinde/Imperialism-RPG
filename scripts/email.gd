extends Node

class_name Email

var subject: String
var company: StringName
var accepted: bool
var job: Job

static func create_email(subject, company, accepted, p_job: Job = null) -> Email:
	var email = Email.new()
	email.subject = subject
	email.company = company
	email.accepted = accepted
	email.job = p_job
	return email
