#!/bin/bash

# ===========================
# Mini Task Manager (Enhanced)
# ===========================

TASK_FILE="tasks.txt"
touch "$TASK_FILE"

# -------------------------------
# Color codes
# -------------------------------
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
BLUE=$(tput setaf 4)
MAGENTA=$(tput setaf 5)
CYAN=$(tput setaf 6)
RESET=$(tput sgr0)

# -------------------------------
# Helper Functions
# -------------------------------

generate_id() {
    if [ ! -s "$TASK_FILE" ]; then
        echo 1
    else
        awk -F'|' '{print $1}' "$TASK_FILE" | sort -n | tail -1 | awk '{print $1+1}'
    fi
}

validate_date() {
    date -d "$1" "+%Y-%m-%d" >/dev/null 2>&1
    return $?
}

validate_priority() {
    [[ "$1" =~ ^(high|medium|low)$ ]]
}

check_id_exists() {
    grep -q "^$1|" "$TASK_FILE"
    return $?
}

display_tasks() {
    printf "${CYAN}%-3s | %-20s | %-7s | %-10s | %-10s${RESET}\n" "ID" "Title" "Priority" "Due Date" "Status"
    echo "-------------------------------------------------------------"
    awk -F'|' '{printf "%-3s | %-20s | %-7s | %-10s | %-10s\n", $1,$2,$3,$4,$5}' "$1"
    echo "-------------------------------------------------------------"
}
validate_title() {
    [[ "$1" =~ ^[A-Za-z][A-Za-z0-9[:space:]]*$ ]]
}

# -------------------------------
# CRUD Functions
# -------------------------------

add_task() {
    read -p "Enter task title: " title
while ! validate_title "$title"; do
    echo "${RED}Invalid title! Use only letters, numbers, and spaces.${RESET}"
    read -p "Enter task title: " title
done

    read -p "Enter priority (high/medium/low): " priority
    while ! validate_priority "$priority"; do
        echo "${RED}Invalid priority! Choose high, medium, or low.${RESET}"
        read -p "Enter priority: " priority
    done

    read -p "Enter due date (YYYY-MM-DD): " due
    while ! validate_date "$due"; do
        echo "${RED}Invalid date format!${RESET}"
        read -p "Enter due date (YYYY-MM-DD): " due
    done

    id=$(generate_id)
    status="pending"
    echo "$id|$title|$priority|$due|$status" >> "$TASK_FILE"
    echo "${GREEN}Task added successfully with ID $id!${RESET}"
}

list_tasks() {
    echo "1) List all tasks"
    echo "2) Filter by status"
    echo "3) Filter by priority"
    echo "4) Sort by due date"
    echo "5) Sort by priority"
    read -p "Choose option: " opt
    case $opt in
        1) display_tasks "$TASK_FILE" ;;
        2)
            read -p "Enter status (pending/in-progress/done): " status
            awk -F'|' -v st="$status" '$5==st {print $0}' "$TASK_FILE" | display_tasks /dev/stdin
            ;;
        3)
            read -p "Enter priority (high/medium/low): " pr
            awk -F'|' -v pr="$pr" '$3==pr {print $0}' "$TASK_FILE" | display_tasks /dev/stdin
            ;;
        4)
            sort -t'|' -k4 "$TASK_FILE" | display_tasks /dev/stdin
            ;;
        5)
            awk -F'|' '{
                if($3=="high") h[++c]=$0;
                else if($3=="medium") m[++d]=$0;
                else l[++e]=$0
            }
            END{
                for(i=1;i<=c;i++) print h[i];
                for(i=1;i<=d;i++) print m[i];
                for(i=1;i<=e;i++) print l[i];
            }' "$TASK_FILE" | display_tasks /dev/stdin
            ;;
        *) echo "${RED}Invalid option!${RESET}" ;;
    esac
}

update_task() {
    read -p "Enter task ID to update: " id
    if ! check_id_exists "$id"; then
        echo "${RED}Task ID $id does not exist!${RESET}"
        return
    fi

    task=$(grep "^$id|" "$TASK_FILE")
    IFS='|' read -r tid title priority due status <<< "$task"

    read -p "Enter new title ($title): " new_title
    new_title=${new_title:-$title}

    read -p "Enter new priority ($priority): " new_priority
    while [ -n "$new_priority" ] && ! validate_priority "$new_priority"; do
        echo "${RED}Invalid priority!${RESET}"
        read -p "Enter priority (high/medium/low): " new_priority
    done
    new_priority=${new_priority:-$priority}

    read -p "Enter new due date ($due): " new_due
    while [ -n "$new_due" ] && ! validate_date "$new_due"; do
        echo "${RED}Invalid date!${RESET}"
        read -p "Enter due date (YYYY-MM-DD): " new_due
    done
    new_due=${new_due:-$due}

    read -p "Enter new status ($status): " new_status
    while [ -n "$new_status" ] && ! [[ "$new_status" =~ ^(pending|in-progress|done)$ ]]; do
        echo "${RED}Invalid status!${RESET}"
        read -p "Enter status (pending/in-progress/done): " new_status
    done
    new_status=${new_status:-$status}

    sed -i "" "s/^$id|.*/$id|$new_title|$new_priority|$new_due|$new_status/" "$TASK_FILE" 2>/dev/null || \
    sed -i "s/^$id|.*/$id|$new_title|$new_priority|$new_due|$new_status/" "$TASK_FILE"
    echo "${GREEN}Task $id updated!${RESET}"
}

delete_task() {
    read -p "Enter task ID to delete: " id
    if ! check_id_exists "$id"; then
        echo "${RED}Task ID $id does not exist!${RESET}"
        return
    fi
    read -p "Are you sure you want to delete task $id? (y/n): " confirm
    if [[ "$confirm" == "y" ]]; then
        sed -i "" "/^$id|/d" "$TASK_FILE" 2>/dev/null || sed -i "/^$id|/d" "$TASK_FILE"
        echo "${GREEN}Task $id deleted!${RESET}"
    else
        echo "${YELLOW}Deletion cancelled.${RESET}"
    fi
}

search_task() {
    read -p "Enter keyword to search in title: " kw
    grep -i "$kw" "$TASK_FILE" | display_tasks /dev/stdin
}

export_csv() {
    read -p "Enter CSV filename: " csvfile
    awk -F'|' 'BEGIN{OFS=","; print "ID,Title,Priority,Due Date,Status"} {print $1,$2,$3,$4,$5}' "$TASK_FILE" > "$csvfile"
    echo "${GREEN}Tasks exported to $csvfile successfully!${RESET}"
}

# -------------------------------
# Reports
# -------------------------------

task_summary() {
    echo "${BLUE}Task Summary:${RESET}"
    for s in pending in-progress done; do
        count=$(awk -F'|' -v st="$s" '$5==st {c++} END{print c+0}' "$TASK_FILE")
        echo "${YELLOW}$s: ${count}${RESET}"
    done
}

overdue_tasks() {
    today=$(date +%Y-%m-%d)
    awk -F'|' -v today="$today" '$4 < today && $5 != "done" {print $0}' "$TASK_FILE" | display_tasks /dev/stdin
}

priority_report() {
    for p in high medium low; do
        echo "${MAGENTA}Priority: $p${RESET}"
        awk -F'|' -v pr="$p" '$3==pr {print $0}' "$TASK_FILE" | display_tasks /dev/stdin
    done
}

# -------------------------------
# Main Menu
# -------------------------------

while true; do
    echo "${CYAN}================== Mini Task Manager ==================${RESET}"
    echo "1) Add Task"
    echo "2) List Tasks"
    echo "3) Update Task"
    echo "4) Delete Task"
    echo "5) Search Tasks"
    echo "6) Reports"
    echo "7) Export to CSV"
    echo "8) Exit"
    read -p "Choose an option: " choice

    case $choice in
        1) add_task ;;
        2) list_tasks ;;
        3) update_task ;;
        4) delete_task ;;
        5) search_task ;;
        6)
            echo "1) Task Summary"
            echo "2) Overdue Tasks"
            echo "3) Priority Report"
            read -p "Choose report: " rep
            case $rep in
                1) task_summary ;;
                2) overdue_tasks ;;
                3) priority_report ;;
                *) echo "${RED}Invalid report option${RESET}" ;;
            esac
            ;;
        7) export_csv ;;
        8) echo "${GREEN}Goodbye!${RESET}"; exit 0 ;;
        *) echo "${RED}Invalid option!${RESET}" ;;
    esac
done

