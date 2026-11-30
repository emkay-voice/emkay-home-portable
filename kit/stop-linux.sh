#!/bin/sh
# Stop Emkay Home on this Linux PC:  sh stop-linux.sh
exec bash "$(dirname "$0")/unix/emkay-home.sh" stop
