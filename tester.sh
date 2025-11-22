#!/bin/bash

# ==============================================================================
# ⚡️ AGGRESSIVE 42 PHILO TESTER ⚡️
# ==============================================================================

# --- CONFIGURATION ---
PHILO_EXEC="./philo"
VALGRIND="valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes"

# Colors
RESET="\033[0m"
BOLD="\033[1m"
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"

print_header() {
    echo -e "\n${BLUE}========================================================${RESET}"
    echo -e "${BOLD}$1${RESET}"
    echo -e "${BLUE}========================================================${RESET}"
}

print_result() {
    if [ "$1" == "OK" ]; then
        echo -e "[ ${GREEN}OK${RESET} ] $2"
    else
        echo -e "[ ${RED}KO${RESET} ] $2"
    fi
}

# ==============================================================================
# 1. LOGIC SIMULATION TESTS
# ==============================================================================
print_header "LOGIC & SURVIVAL TESTS"

run_test() {
    NAME="$1"
    ARGS="$2"
    EXPECT_DEATH="$3"
    DURATION="$4"
    
    # Start Philo
    $PHILO_EXEC $ARGS > test_out.log &
    PID=$!

    # Visual Countdown
    echo -n "   Testing \"$NAME\" ($DURATION s)... "
    
    # Active Polling Loop
    ELAPSED=0
    LIMIT=$((DURATION * 10)) # tenths of seconds
    
    while [ $ELAPSED -lt $LIMIT ]; do
        if ! ps -p $PID > /dev/null; then
            # Process died early
            break
        fi
        sleep 0.1
        ELAPSED=$((ELAPSED + 1))
    done

    # FORCE KILL if still running
    if ps -p $PID > /dev/null; then
        kill -9 $PID 2>/dev/null # <--- SIGKILL (Instant Death)
        wait $PID 2>/dev/null
    fi
    
    echo -e "Done."

    # Analyze Output
    DIED_COUNT=$(grep -c "died" test_out.log)

    if [ "$EXPECT_DEATH" -eq 1 ]; then
        if [ "$DIED_COUNT" -ge 1 ]; then
            print_result "OK" "$NAME (Philosopher died correctly)"
        else
            print_result "KO" "$NAME (Should have died but didn't!)"
        fi
    else 
        # Survival Test
        if [ "$DIED_COUNT" -eq 0 ]; then
             print_result "OK" "$NAME (Survived stability check)"
        else
             print_result "KO" "$NAME (Died early!)"
             grep "died" test_out.log
        fi
    fi
    rm -f test_out.log
}

# 1. Should Die (Fast)
# 1 Philo waits 800ms then dies. Tester waits max 2s.
run_test "1 Philosopher" "1 800 200 200" 1 2

# 2. Should Survive (Infinite)
# These MUST wait the full duration to prove they don't crash.
# We use 2 seconds to be quick, but enough to catch instant segfaults.
run_test "5 Philos (Infinite)" "5 800 200 200" 0 2
run_test "4 Philos (Tight)" "4 410 200 200" 0 2

# 3. Starvation (Fast)
# 310ms die time < (200 eat + 100 sleep). Someone should die quickly.
run_test "Starvation Test" "4 310 200 100" 1 2

# ==============================================================================
# 2. MEAL COUNT (OPTIONAL)
# ==============================================================================
print_header "OPTIONAL: MEAL COUNT"

# Run with meal limit 7
$PHILO_EXEC 5 800 200 200 7 > test_out.log &
PID=$!

echo -n "   Waiting for simulation to finish (Max 5s)... "
ELAPSED=0
while [ $ELAPSED -lt 50 ]; do
    if ! ps -p $PID > /dev/null; then
        break
    fi
    sleep 0.1
    ELAPSED=$((ELAPSED + 1))
done

if ps -p $PID > /dev/null; then
    kill -9 $PID
    echo "Timed out."
    print_result "KO" "Simulation failed to stop automatically!"
else
    echo "Stopped."
    # Check meal count (5 philos * 7 meals = 35 "is eating")
    EAT_COUNT=$(grep -c "is eating" test_out.log)
    if [ "$EAT_COUNT" -ge 35 ]; then
        print_result "OK" "Stopped correctly ($EAT_COUNT meals)."
    else
        print_result "KO" "Stopped too early ($EAT_COUNT meals)."
    fi
fi
rm -f test_out.log

# ==============================================================================
# 3. VALGRIND LEAKS
# ==============================================================================
# ==============================================================================
# 3. VALGRIND LEAKS (PRETTIFIED)
# ==============================================================================
print_header "MEMORY LEAKS (Valgrind)"

if command -v valgrind &> /dev/null; then
    echo -n "   Running Valgrind..."
    
    # Run with --leak-check=full and save to log
    $VALGRIND $PHILO_EXEC 5 800 200 200 2 > valgrind_out.log 2>&1
    
    # Check for errors
    if grep -q "ERROR SUMMARY: 0 errors" valgrind_out.log; then
        echo " Done."
        print_result "OK" "No Leaks found."
        rm -f valgrind_out.log
    else
        echo " Done."
        print_result "KO" "Leaks Found!"
        
        echo -e "\n${BOLD}   🔍 DETAILED LEAK ANALYSIS:${RESET}"
        
        # 1. Extract and format the Summary Data
        # We use sed to strip the Valgrind prefix "==123==" and labels
        DL=$(grep "definitely lost:" valgrind_out.log | sed -E 's/.*definitely lost: //')
        IL=$(grep "indirectly lost:" valgrind_out.log | sed -E 's/.*indirectly lost: //')
        PL=$(grep "possibly lost:" valgrind_out.log   | sed -E 's/.*possibly lost: //')
        SR=$(grep "still reachable:" valgrind_out.log | sed -E 's/.*still reachable: //')
        
        echo -e "   ${RED}● Definitely Lost:${RESET} $DL"
        echo -e "   ${YELLOW}● Indirectly Lost:${RESET} $IL"
        echo -e "   ${CYAN}● Possibly Lost:${RESET}   $PL"
        echo -e "   ${RESET}● Still Reachable:${RESET} $SR"
        
        # 2. "The Blame Game" - Find the exact lines in YOUR code
        echo -e "\n${BOLD}   📍 SUSPECTED CULPRITS (Source locations):${RESET}"
        
        # This grep looks for lines containing .c or .h followed by a line number (e.g., main.c:42)
        # It ignores standard library functions to focus on YOUR code.
        CULPRITS=$(grep -E "[a-zA-Z0-9_]+\.(c|h):[0-9]+" valgrind_out.log | awk '{print $NF}' | sort | uniq | head -n 5)
        
        if [ -z "$CULPRITS" ]; then
            echo -e "      (No specific line numbers found. Make sure you compiled with ${BOLD}-g${RESET})"
        else
            for loc in $CULPRITS; do
                # Clean up parentheses (main.c:10) -> main.c:10
                CLEAN_LOC=$(echo $loc | tr -d '()')
                echo -e "      👉 ${BOLD}$CLEAN_LOC${RESET}"
            done
        fi
        
        echo -e "\n   ${YELLOW}Full report saved to: ./valgrind_out.log${RESET}"
        # We DO NOT remove the log file so you can inspect it
    fi
else
    echo "Valgrind not installed."
fi

echo -e "\n${GREEN}Done.${RESET}"echo -e "\n${GREEN}Done.${RESET}"
