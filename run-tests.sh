#!/bin/bash

# make sure we're in the project directory
cd $(dirname "$0")

# just to include the functions defined in ./bd
. ./bd /dev/null > /dev/null

red='\e[0;31m'
green='\e[0;32m'
nocolor='\e[0m'

success=0
failure=0
total=0

assertEquals() {
    ((total++))
    expected=$1
    actual=$2
    if [[ $expected = $actual ]]; then
        ((success++))
    else
        ((failure++))
        {
            echo Assertion failed on line $(caller 0)
            echo "  Expected: $expected"
            echo "  Actual  : $actual"
            echo
        } >&2
    fi
}

# Helper function to reset global variables before each test
reset_vars() {
    NEWPWD=""
    MATCHES=()
    LIST_MODE=0
    NTH_MATCH=0
    NO_MATCH=0
    LIST_OUTPUT=""
}

# Test for NO_MATCH flag
reset_vars
oldpwd=/usr/share/info
newpwd $oldpwd nonexistent
assertEquals 1 $NO_MATCH

# should do nothing if run with no args
reset_vars
oldpwd=/usr/share/info
newpwd $oldpwd
assertEquals $oldpwd $NEWPWD

# should jump for exact match
reset_vars
newpwd /usr/share/info share
assertEquals /usr/share/ $NEWPWD

# should jump for closest exact match
reset_vars
newpwd /usr/share/info/share/bin share
assertEquals /usr/share/info/share/ $NEWPWD

# should do nothing for prefix match without -s
reset_vars
oldpwd=/usr/share/info
newpwd $oldpwd sh
assertEquals $oldpwd $NEWPWD

# should jump for prefix match with -s
reset_vars
newpwd /usr/share/info -s sh
assertEquals /usr/share/ $NEWPWD

# should jump for closest prefix match with -s
reset_vars
newpwd /usr/share/info/share/bin -s sh
assertEquals /usr/share/info/share/ $NEWPWD

# should do nothing for mismatched case prefix match without -si
reset_vars
oldpwd=/usr/share/info
newpwd $oldpwd -s Sh
assertEquals $oldpwd $NEWPWD

# should jump for mismatched case prefix match with -si
reset_vars
newpwd /usr/share/info -si Sh
assertEquals /usr/share/ $NEWPWD

# should jump for mismatched case prefix match with -si
reset_vars
newpwd /usr/sHAre/info -si Sh
assertEquals /usr/sHAre/ $NEWPWD

# should jump for closest mismatched case prefix match with -si
reset_vars
newpwd /usr/share/info/share/bin -si Sh
assertEquals /usr/share/info/share/ $NEWPWD

# handling spaces: should do nothing for prefix match without -s
reset_vars
newpwd '/home/user/my project/src' my
assertEquals '/home/user/my project/src' "$NEWPWD"

# handling spaces: should jump for exact match
reset_vars
newpwd '/home/user/my project/src' -s my
assertEquals '/home/user/my project/' "$NEWPWD"

# New tests for -l option: list all matching directories
reset_vars
newpwd /usr/share/info/share/bin -l share
assertEquals "/usr/share/"$'\n'"/usr/share/info/share/" "$LIST_OUTPUT"

# Test list mode with -s prefix match
reset_vars
newpwd /usr/share/info/share/bin -l -s sh
assertEquals "/usr/share/"$'\n'"/usr/share/info/share/" "$LIST_OUTPUT"

# New tests for -n option: jump to nth match
reset_vars
newpwd /usr/share/info/share/bin -n 1 share
assertEquals /usr/share/ $NEWPWD

reset_vars
newpwd /usr/share/info/share/bin -n 2 share
assertEquals /usr/share/info/share/ $NEWPWD

# Test nth match with -s prefix
reset_vars
newpwd /usr/share/info/share/bin -s -n 1 sh
assertEquals /usr/share/ $NEWPWD

reset_vars
newpwd /usr/share/info/share/bin -s -n 2 sh
assertEquals /usr/share/info/share/ $NEWPWD

# Test that MATCHES array contains all matches
reset_vars
newpwd /usr/share/info/share/bin share
assertEquals 2 ${#MATCHES[@]}
assertEquals /usr/share/ ${MATCHES[0]}
assertEquals /usr/share/info/share/ ${MATCHES[1]}

# Test combined options
reset_vars
newpwd /usr/share/info/share/bin -ls share
assertEquals "/usr/share/"$'\n'"/usr/share/info/share/" "$LIST_OUTPUT"

echo
[[ $failure = 0 ]] && printf $green || printf $red
echo "Tests run: $total ($success success, $failure failed)"
printf $nocolor
echo
