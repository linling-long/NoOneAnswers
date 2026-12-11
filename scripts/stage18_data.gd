extends RefCounted
## 第十八阶段的全部文案与数据，集中放这里，避免 office.gd 继续膨胀

const LOG_DATE: String = "1998-03-17"
const EMPLOYEE_ID: String = "EMPLOYEE #002"
const SHIFT_STATUS: String = "SHIFT STATUS: STILL ON DUTY."
const FINAL_CALL_LINE: String = "YOU HAVE BEEN HERE FOR A VERY LONG TIME."


static func act1_lines() -> Array[String]:
	return [
		"墙上的钟。",
		"秒针停在 03:17，一秒都没有动。",
		"我伸手去拨它。",
		"指针自己滑了回来。"
	]


static func act2_lines() -> Array[String]:
	return [
		"监控右下角的时间在动。",
		"可它在倒着走。",
		"03:16:59…… 03:16:58……",
		"画面里那条走廊，我好像走过。"
	]


static func act3_lines() -> Array[String]:
	return [
		"桌上多了一张旧记录。",
		"纸已经黄了，边缘发脆。",
		"上面的日期，不是今天。"
	]


static func act4_lines() -> Array[String]:
	return [
		"You remember the date, don't you?",
		"March 17th, 1998.",
		"You came here for your shift.",
		"You answered the phone.",
		"You checked the monitors.",
		"And then you forgot."
	]


static func log_body_text() -> String:
	return (
		EMPLOYEE_ID
		+ "\nNIGHT SHIFT\n\n"
		+ "03:17  ANSWERED THE PHONE\n"
		+ "03:17  CHECKED THE MONITORS\n"
		+ "03:17  WENT TO THE BASEMENT\n"
		+ "03:17  RETURNED TO THE OFFICE\n\n"
		+ "NOTE: SUBJECT HAS NOT LEFT THE BUILDING."
	)