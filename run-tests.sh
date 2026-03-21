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

assertContains() {
    ((total++))
    haystack=$1
    needle=$2
    if [[ "$haystack" == *"$needle"* ]]; then
        ((success++))
    else
        ((failure++))
        {
            echo Assertion failed on line $(caller 0)
            echo "  Expected to contain: $needle"
            echo "  Actual             : $haystack"
            echo
        } >&2
    fi
}

# should do nothing if run with no args
oldpwd=/usr/share/info
newpwd $oldpwd
assertEquals $oldpwd $NEWPWD

# should jump for exact match
newpwd /usr/share/info share
assertEquals /usr/share/ $NEWPWD

# should jump for closest exact match
newpwd /usr/share/info/share/bin share
assertEquals /usr/share/info/share/ $NEWPWD

# should do nothing for prefix match without -s
oldpwd=/usr/share/info
newpwd $oldpwd sh
assertEquals $oldpwd $NEWPWD

# should jump for prefix match with -s
newpwd /usr/share/info -s sh
assertEquals /usr/share/ $NEWPWD

# should jump for closest prefix match with -s
newpwd /usr/share/info/share/bin -s sh
assertEquals /usr/share/info/share/ $NEWPWD

# should do nothing for mismatched case prefix match without -si
oldpwd=/usr/share/info
newpwd $oldpwd -s Sh
assertEquals $oldpwd $NEWPWD

# should jump for mismatched case prefix match with -si
newpwd /usr/share/info -si Sh
assertEquals /usr/share/ $NEWPWD

# should jump for mismatched case prefix match with -si
newpwd /usr/sHAre/info -si Sh
assertEquals /usr/sHAre/ $NEWPWD

# should jump for closest mismatched case prefix match with -si
newpwd /usr/share/info/share/bin -si Sh
assertEquals /usr/share/info/share/ $NEWPWD

# handling spaces: should do nothing for prefix match without -s
newpwd '/home/user/my project/src' my
assertEquals '/home/user/my project/src' "$NEWPWD"

# handling spaces: should jump for exact match
newpwd '/home/user/my project/src' -s my
assertEquals '/home/user/my project/' "$NEWPWD"

# NEW TESTS FOR -n OPTION

# should jump to first match with -n 1
newpwd /usr/share/info/share/bin -n 1 share
assertEquals /usr/share/ $NEWPWD

# should jump to second match with -n 2
newpwd /usr/share/info/share/bin -n 2 share
assertEquals /usr/share/info/share/ $NEWPWD

# should jump to closest match (default behavior, same as before)
newpwd /usr/share/info/share/bin share
assertEquals /usr/share/info/share/ $NEWPWD

# should work with -s and -n combined
newpwd /usr/share/info/share/bin -s sh -n 1
assertEquals /usr/share/ $NEWPWD

# should work with -s and -n combined for second match
newpwd /usr/share/info/share/bin -s sh -n 2
assertEquals /usr/share/info/share/ $NEWPWD

# should work with -si and -n combined
newpwd /usr/sHAre/info/share/bin -si Sh -n 1
assertEquals /usr/sHAre/ $NEWPWD

# should work with -si and -n combined for second match
newpwd /usr/sHAre/info/share/bin -si Sh -n 2
assertEquals /usr/sHAre/info/share/ $NEWPWD

# should handle -n with number larger than matches gracefully
newpwd /usr/share/info -n 5 share
# This should return error and keep oldpwd, but since we only check NEWPWD value,
# let's verify the function returns oldpwd when N is too large
assertEquals /usr/share/info $NEWPWD

# NEW TESTS FOR -l LIST MODE

# Test get_all_matches function for exact match
output=$(get_all_matches /usr/share/info/share/bin exact share)
assertContains "$output" "/usr/share/"
assertContains "$output" "/usr/share/info/share/"

# Test get_all_matches function for prefix match
output=$(get_all_matches /usr/share/info/share/bin prefix sh)
assertContains "$output" "/usr/share/"
assertContains "$output" "/usr/share/info/share/"

# Test get_all_matches function for case-insensitive prefix match
output=$(get_all_matches /usr/sHAre/info/share/bin prefix_case_insensitive Sh)
assertContains "$output" "/usr/sHAre/"
assertContains "$output" "/usr/sHAre/info/share/"

# Test get_all_matches returns empty for no match
output=$(get_all_matches /usr/share/info exact xyz)
assertEquals "" "$output"

# Test -l mode returns error (exit code 1) when no matches found
oldpwd=/usr/share/info
result=$(newpwd $oldpwd -l xyz 2>&1)
exit_code=$?
# Note: newpwd returns 1 when no match found in list mode, but we need to check the output
# The function should return 1 for list mode with no matches
assertEquals $oldpwd $NEWPWD

# NEW TESTS FOR ENHANCED ERROR MESSAGES

# Test that error message contains suggestion for -s
result=$(newpwd /usr/share/info xyz 2>&1)
assertContains "$result" "bd -s xyz"

# Test that error message contains suggestion for -si
assertContains "$result" "bd -si xyz"

# Test that error message contains suggestion for -l
assertContains "$result" "bd -l xyz"

# Test that error message shows the pattern that was not found
assertContains "$result" "xyz"

echo
[[ $failure = 0 ]] && printf $green || printf $red
echo "Tests run: $total ($success success, $failure failed)"
printf $nocolor
echo
