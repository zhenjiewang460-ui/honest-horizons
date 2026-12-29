@echo off
rem One-click acceptance on Windows. Needs MATLAB R2019a or later on the PATH.
cd /d "%~dp0"
matlab -batch "r=tum_acceptance;exit(~strcmp(r.verdict,'ACCEPTED'))"
pause
