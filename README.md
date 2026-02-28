# 📝 Mini Task Manager (Bash)

A simple command-line Task Manager built using Bash scripting.  
This project allows users to manage tasks directly from the terminal.

---

## 🚀 Features

- Add new tasks
- List all tasks
- Filter by status or priority
- Sort by due date or priority
- Update existing tasks
- Delete tasks
- Search tasks by title
- Generate reports
- Export tasks to CSV file

---

## 📂 Task Format

Tasks are stored in a file called:

tasks.txt

Each task follows this structure:

ID | Title | Priority | Due Date | Status

Example:

1|Finish Project|high|2026-03-01|pending

---

## 🛠 Technologies Used

- Bash
- awk
- sed
- grep
- sort

---

## ▶️ How to Run

1. Give execution permission:

chmod +x task_manager.sh

2. Run the script:

./task_manager.sh

---

## 📊 Reports Available

- Task Summary (pending / in-progress / done)
- Overdue Tasks
- Priority Report (high / medium / low)

---

## 📤 Export to CSV

You can export tasks to a CSV file for use in Excel or Google Sheets.

---

## 🎯 Future Improvements

- Add categories
- Add user authentication
- Add task reminders
- Convert to web app

