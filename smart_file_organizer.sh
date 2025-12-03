#!/bin/bash

# -------- COLORS --------
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
BOLD="\e[1m"
RESET="\e[0m"

# --------- GLOBAL VARIABLES ---------
LOG_FILE="file_organizer.log"

# --------- FUNCTION: choose directory ---------
choose_directory() {
    echo "Enter the directory you want to organize."
    echo "Press ENTER for current directory:"
    read TARGET_DIR

    if [ -z "$TARGET_DIR" ]; then
        TARGET_DIR="."
    fi

    if [ ! -d "$TARGET_DIR" ]; then
        echo -e "${RED}Directory does not exist.${RESET} Using current directory instead."
        TARGET_DIR="."
    fi

    echo "Using directory: $TARGET_DIR"
    echo
}

# --------- FUNCTION: create category folders ---------
create_folders() {
    mkdir -p "$TARGET_DIR/Documents"
    mkdir -p "$TARGET_DIR/Images"
    mkdir -p "$TARGET_DIR/Videos"
    mkdir -p "$TARGET_DIR/Code"
    mkdir -p "$TARGET_DIR/Others"
}

# --------- FUNCTION: organize files ---------
organize_files() {
    echo -e "${BLUE}Organizing files in: ${BOLD}$TARGET_DIR${RESET}"
    create_folders

    doc_count=0
    img_count=0
    vid_count=0
    code_count=0
    other_count=0

    for item in "$TARGET_DIR"/*; do
        [ -f "$item" ] || continue

        filename=$(basename "$item")

        case "$filename" in
            *.pdf|*.doc|*.docx|*.txt|*.xls|*.xlsx|*.ppt|*.pptx)
                category="Documents"
                doc_count=$((doc_count + 1))
                ;;
            *.jpg|*.jpeg|*.png|*.gif|*.bmp)
                category="Images"
                img_count=$((img_count + 1))
                ;;
            *.mp4|*.mkv|*.avi|*.mov)
                category="Videos"
                vid_count=$((vid_count + 1))
                ;;
            *.c|*.cpp|*.h|*.sh|*.py|*.java)
                category="Code"
                code_count=$((code_count + 1))
                ;;
            *)
                category="Others"
                other_count=$((other_count + 1))
                ;;
        esac

        # Move the file to the chosen category folder
        mv "$item" "$TARGET_DIR/$category/"
        echo -e "${GREEN}Moved${RESET} $filename ${BLUE}->${RESET} $category/"

    done

    echo
    echo -e "${BOLD}Summary of moved files:${RESET}"
    echo "Category    Files"
    echo "-------------------"
    printf "%-10s %5s\n" "Documents" "$doc_count"
    printf "%-10s %5s\n" "Images"    "$img_count"
    printf "%-10s %5s\n" "Videos"    "$vid_count"
    printf "%-10s %5s\n" "Code"      "$code_count"
    printf "%-10s %5s\n" "Others"    "$other_count"
    echo


    {
        echo "--------------------------------------------"
        echo "Run time : $(date)"
        echo "Directory: $TARGET_DIR"
        echo "Moved files summary:"
        echo "  Documents : $doc_count"
        echo "  Images    : $img_count"
        echo "  Videos    : $vid_count"
        echo "  Code      : $code_count"
        echo "  Others    : $other_count"
    } >> "$LOG_FILE"
}

# --------- FUNCTION: generate disk usage report ---------
generate_report() {
    report_name="disk_report_$(date +%Y%m%d_%H%M%S).txt"
    report_path="$TARGET_DIR/$report_name"

    echo -e "${GREEN}Creating disk usage report:${RESET} $report_path"
    echo

    {
        echo "SMART FILE ORGANIZER - DISK REPORT"
        echo "Generated on: $(date)"
        echo "Directory   : $TARGET_DIR"
        echo
        echo "Category    Files   Total Size"
        echo "--------------------------------"

        for folder in Documents Images Videos Code Others; do
            full_path="$TARGET_DIR/$folder"

            if [ -d "$full_path" ]; then
                file_count=$(find "$full_path" -type f | wc -l)
                total_size=$(du -sh "$full_path" 2>/dev/null | cut -f1)
                printf "%-11s %-7s %s\n" "$folder" "$file_count" "$total_size"
            fi
        done

    } | tee "$report_path"

    echo
    echo "Report also saved to: $report_path"
    echo
}

# --------- FUNCTION: view log ---------
view_log() {
    if [ -f "$LOG_FILE" ]; then
        echo "Showing log file: $LOG_FILE"
        echo
        cat "$LOG_FILE"
        echo
    else
        echo "Log file does not exist yet."
        echo
    fi
}

show_largest_files() {
    echo -e "${BLUE}Top 5 largest files in: ${BOLD}$TARGET_DIR${RESET}"
    echo "Size      File Path"
    echo "---------------------------"

    find "$TARGET_DIR" -type f -exec du -h {} + 2>/dev/null | sort -h | tail -n 5

    echo
    echo -e "${YELLOW}Note:${RESET} The last line above is the LARGEST file."
    echo
}


# --------- MAIN PROGRAM ---------
choose_directory

while true; do
    echo -e "${BOLD}${CYAN}========== SMART FILE ORGANIZER ==========${RESET}"
    echo -e "${YELLOW}1)${RESET} Organize files by category"
    echo -e "${YELLOW}2)${RESET} Generate disk usage report"
    echo -e "${YELLOW}3)${RESET} View log file"
    echo -e "${YELLOW}4)${RESET} Show top 5 largest files"
    echo -e "${YELLOW}5)${RESET} Exit"
    echo "------------------------------------------"
    read -p "Enter your choice (1-5): " choice
    echo

    case "$choice" in
        1) organize_files ;;
        2) generate_report ;;
        3) view_log ;;
        4) show_largest_files ;;
        5) echo -e "${BLUE}Exiting... Bye!${RESET}"; break ;;
        *) echo -e "${RED}Invalid choice. Please try again.${RESET}"; echo ;;
    esac
done
