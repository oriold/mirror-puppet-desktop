#!/usr/bin/env bash

case "${1}":
     pre)
	 if [ -e /usr/local/bin/suspend.sh ]
	 then
	     /usr/local/bin/suspend.sh
	 fi
	 ;;
     post)
	 if [ -e /usr/local/bin/resume.sh ]
	 then
	     /usr/local/bin/resume.sh
	 fi
	 ;;
esac
	 
	     
	     
