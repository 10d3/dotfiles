#!/usr/bin/env python3
import json
import datetime
import os
import sys

SCHEDULE_PATH = os.path.expanduser("~/.config/schedule.json")
OVERRIDE_PATH = os.path.expanduser("~/.config/schedule_override.json")

def time_to_mins(t_str):
    h, m = map(int, t_str.split(':'))
    return h * 60 + m

def get_current_and_next():
    now = datetime.datetime.now()
    now_mins = now.hour * 60 + now.minute
    
    if not os.path.exists(SCHEDULE_PATH):
        return None, None, 0

    with open(SCHEDULE_PATH, 'r') as f:
        full_schedule = json.load(f)
        
    day_name = now.strftime("%A")
    tasks = full_schedule.get(day_name, [])
    
    if not tasks:
        return None, None, 0

    for i, t in enumerate(tasks):
        start = time_to_mins(t['start'])
        end = time_to_mins(t['end'])
        
        if start <= now_mins < end:
            next_task = tasks[i+1] if i + 1 < len(tasks) else None
            return t, next_task, end - now_mins
            
        elif now_mins < start:
            # Catch gaps between scheduled blocks
            virtual_current = {"start": str(now.hour), "end": t['start'], "task": "Break / Intermission ☕"}
            return virtual_current, t, start - now_mins
            
    return None, None, 0

def clear_override():
    if os.path.exists(OVERRIDE_PATH):
        os.remove(OVERRIDE_PATH)

def apply_swap():
    current, next_t, _ = get_current_and_next()
    if not current or not next_t:
        return # Nothing to swap
        
    # Create the override payload swapping the tasks for the remainder of this block
    override_data = {
        "current": next_t['task'],
        "next": current['task'],
        "expires_at_mins": time_to_mins(current['end'])
    }
    
    with open(OVERRIDE_PATH, 'w') as f:
        json.dump(override_data, f)

def output_state():
    now = datetime.datetime.now()
    now_mins = now.hour * 60 + now.minute

    # Check if a live runtime override exists
    if os.path.exists(OVERRIDE_PATH):
        with open(OVERRIDE_PATH, 'r') as f:
            override = json.load(f)
            
        if now_mins < override['expires_at_mins']:
            time_left = override['expires_at_mins'] - now_mins
            print(json.dumps({
                "current": "🔄 " + override['current'],
                "next": override['next'],
                "remaining": f"{time_left}m left"
            }))
            return
        else:
            clear_override() # Clean up expired override file

    # Fallback to standard time execution mapping
    current, next_t, time_left = get_current_and_next()
    
    current_str = current['task'] if current else "Free Time ☕"
    next_str = f"{next_t['start']} - {next_t['task']}" if next_t else "End of Day 🌙"
    
    print(json.dumps({
        "current": current_str,
        "next": next_str,
        "remaining": f"{time_left}m left" if time_left > 0 else ""
    }))

if __name__ == "__main__":
    if len(sys.argv) > 1:
        if sys.argv[1] == "--swap":
            apply_swap()
        elif sys.argv[1] == "--clear":
            clear_override()
    else:
        output_state()
