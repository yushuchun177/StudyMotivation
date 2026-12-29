class_name QuestionData
extends Resource

@export var question_id: String = ""
@export var grade: int = 1
@export var term: String = "上"
@export var subject: String = ""
@export var prompt: String = ""
@export var latex: String = ""
@export var options: Array[String] = []
@export var answer_index: int = 0
@export var points: int = 10

static func from_dict(data: Dictionary) -> QuestionData:
	var q: QuestionData = QuestionData.new()
	q.question_id = str(data.get("question_id", ""))
	q.grade = int(data.get("grade", 1))
	q.term = str(data.get("term", "上"))
	q.subject = str(data.get("subject", ""))
	q.prompt = str(data.get("prompt", ""))
	q.latex = str(data.get("latex", ""))
	var opts: Array[String] = []
	for item in data.get("options", []):
		opts.append(str(item))
	q.options = opts
	q.answer_index = int(data.get("answer_index", 0))
	q.points = maxi(1, int(data.get("points", 10)))
	return q
