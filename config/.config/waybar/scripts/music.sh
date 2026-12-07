#!/bin/bash

# To know if it comes from separator, or from the actual music module
mode=$1

parent=$PPID
recheck=${RECHECK:-10}

# To initialize in bash
last=__init__

render() {
    local out="" icon="" title artist
    case "$(playerctl status 2>/dev/null)" in
        Playing) icon=" " ;;
        Paused)  icon=" " ;;
    esac

    # If icon is not null
    if [ -n "$icon" ]; then
        title=$(playerctl metadata title 2>/dev/null)
        artist=$(playerctl metadata artist 2>/dev/null)
        if [ -n "$title" ]; then
            if [ "$mode" = sep ]; then
                out="•"
            else
                [ -n "$artist" ] && title="$title - $artist"
                out="$icon $title"
            fi
        fi
    fi

    # If it changes then echoes the last thing
    if [ "$out" != "$last" ]; then
        echo "$out"
        last=$out
    fi
}

trap 'exit' TERM HUP INT
trap 'pkill -P $$ 2>/dev/null' EXIT

# To see if the parent process is still alive
while kill -0 "$parent" 2>/dev/null; do
    exec 3< <(playerctl --follow metadata --format '{{status}}|{{title}}|{{artist}}' 2>/dev/null)
    while kill -0 "$parent" 2>/dev/null; do
        render
        # -t: limit of RECHECK seconds
        # -r: it doesnt read /
        # -u 3: reads from file descriptor 3 (playerctl)
        read -r -t "$recheck" -u 3 _
        # $?: return code of last command (read)
        # read returns 1 when reaching EOF
        [ $? -eq 1 ] && break # playerctl ended (no reproduction)
    done
    # Closes file descriptor 3 to free the pipe
    exec 3<&-
    # Kills every child process which father is the own script ($$)
    pkill -P $$ 2>/dev/null
    # Sends a last render which will clean up everything since there is nothing reproducting
    render
    sleep 2
done
