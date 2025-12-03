#!/bin/bash

NOTES_FILE="notes.txt"

# ---------- Function: Add Note ----------
add_note() {
    echo "Enter your note:"
    read note

    if [ -z "$note" ]; then
        echo "Note cannot be empty!"
        return
    fi

    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "$timestamp - $note" >> "$NOTES_FILE"

    echo "Note added successfully."
}

# ---------- Function: View Notes ----------
view_notes() {
    echo "------ Saved Notes ------"

    if [ ! -f "$NOTES_FILE" ]; then
        echo "No notes found!"
        return
    fi

    cat "$NOTES_FILE"
    echo
}

# ---------- Function: Search Notes ----------
search_notes() {
    echo "Enter keyword to search:"
    read keyword

    if [ -z "$keyword" ]; then
        echo "Search keyword cannot be empty!"
        return
    fi

    if [ ! -f "$NOTES_FILE" ]; then
        echo "No notes file found to search in."
        return
    fi

    echo "------ Search Results ------"
    grep -i "$keyword" "$NOTES_FILE"
    echo
}

# ---------- Function: Delete All Notes ----------
delete_notes() {
    echo "Are you sure you want to delete all notes? (y/n)"
    read choice

    if [ "$choice" = "y" ]; then
        > "$NOTES_FILE"
        echo "All notes deleted."
    else
        echo "Delete cancelled."
    fi
}

# ---------- MAIN MENU ----------
while true; do
    echo "========== NOTES MANAGER =========="
    echo "1) Add Note"
    echo "2) View Notes"
    echo "3) Search Notes"
    echo "4) Delete All Notes"
    echo "5) Exit"
    echo "-----------------------------------"

    read -p "Enter your choice (1-5): " choice
    echo

    case $choice in
        1) add_note ;;
        2) view_notes ;;
        3) search_notes ;;
        4) delete_notes ;;
        5) echo "Goodbye!"; exit ;;
        *) echo "Invalid choice! Try again." ;;
    esac
done
