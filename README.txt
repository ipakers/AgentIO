AgentIO
=======

Plain-text instructions and scripts written by Claude for Isaac to use on
other machines (like the Steam Machine), without typing long commands.

Each topic has its own folder. Files are numbered in the order to use them.
Open the .txt file in a browser on the other machine and copy-paste from it.

HOW TO USE
----------
In the cloned folder, just run:   ./run.sh
It pulls the latest from GitHub, then runs the script named in current.txt
(and makes it executable). Claude updates current.txt for each new step.
First time only, if ./run.sh says "Permission denied":  chmod +x run.sh
