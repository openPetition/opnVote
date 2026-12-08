#!/bin/sh
#
# Starts the command of the container
#
# Log output will be appended to:
#   /logs/<LOG_NAME>-out.log     stdout
#   /logs/<LOG_NAME>-error.log   stderr
# 
# Without LOG_NAME the output will be sent to the console (docker logs).


if [ -z "$LOG_NAME" ]; then
    exec "$@"
fi

out_file="/logs/${LOG_NAME}-out.log"
error_file="/logs/${LOG_NAME}-error.log"

exec "$@" >> "$out_file" 2>> "$error_file"
