#!/bin/sh
#chmod +x ~/.xinitrc
exec i3
exec --no-startup-id xss-lock --transfer-sleep-lock -- i3lock -n
