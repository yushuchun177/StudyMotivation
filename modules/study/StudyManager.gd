class_name StudyManager
extends Node

signal question_changed(data: QuestionData)
signal answer_checked(result: Dictionary)
signal grade_changed(grade: int)

var all_questions: Array[QuestionData] = []
var questions: Array[QuestionData] = []
var current_index: int = -1
var score: int = 0
var grade: int = 1

func load_questions() -> void:
	all_questions = DataManager.get_questions()
	_set_grade_questions()

func set_grade(new_grade: int) -> void:
	if new_grade < 1 or new_grade > 5:
		return
	grade = new_grade
	score = 0
	current_index = -1
	_set_grade_questions()
	grade_changed.emit(grade)

func _set_grade_questions() -> void:
	questions = []
	for q in all_questions:
		if q.grade == grade:
			questions.append(q)
	current_index = 0 if not questions.is_empty() else -1
	if current_index >= 0:
		question_changed.emit(questions[current_index])

func current_question() -> QuestionData:
	if current_index < 0 or current_index >= questions.size():
		return null
	return questions[current_index]

func next_question() -> QuestionData:
	if questions.is_empty():
		return null
	current_index = (current_index + 1) % questions.size()
	question_changed.emit(questions[current_index])
	return questions[current_index]

func submit_answer(answer_index: int) -> Dictionary:
	var q: QuestionData = current_question()
	if q == null or answer_index < 0 or answer_index >= q.options.size():
		return {"valid": false, "correct": false, "points_awarded": 0, "expected": -1}
	var correct: bool = answer_index == q.answer_index
	var awarded: int = 0
	if correct:
		awarded = q.points
		score += awarded
		DataManager.add_points("study", awarded)
		DataManager.get_player_data().clear_wrong(q.question_id)
		DataManager.notify_changed()
	else:
		DataManager.get_player_data().record_wrong(q.question_id, answer_index)
		DataManager.notify_changed()
	var result: Dictionary = {
		"valid": true, "correct": correct, "points_awarded": awarded,
		"expected": q.answer_index, "question_id": q.question_id
	}
	answer_checked.emit(result)
	return result

func get_score() -> int:
	return score

func get_wrong_count() -> int:
	return DataManager.get_player_data().get_wrong_answers().size()
