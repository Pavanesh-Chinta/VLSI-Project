#!/bin/bash
CELL=$1
timeout 120 magic -dnull -noconsole -rcfile magicrc -T SCN6M_DEEP.09.tech27 << EOF
load $CELL
drc check
drc catchup
set count [drc list count total]
puts "=== DRC RESULT ==="
puts "DRC ERRORS: \$count"
if {\$count > 0} {
    puts "DRC WHY:"
    drc find
    puts [drc why]
}
quit -noprompt
EOF
