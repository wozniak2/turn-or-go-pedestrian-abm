@echo off
REM Replicates the scenario runs of the paper: scenarios 1-3, 25 and 50 agents, 100 runs of 300 ticks each.
REM Experiment "archived" uses the slider values saved in the model files; "table1" uses the values of Table 1 in the paper.
REM Each run uses random-seed = run number. Set NETLOGO to your NetLogo folder
REM (tested with NetLogo 6.4.0; needs Java 17+ on PATH or JAVA_HOME).
if not defined NETLOGO set "NETLOGO=C:\Program Files\NetLogo 6.4.0"
if not defined THREADS set "THREADS=10"
cd /d "%~dp0.."
if not exist replication\output mkdir replication\output
for %%m in (sim32rev2 sim32rev3 sim32rev4) do for %%e in (archived table1) do call "%NETLOGO%\netlogo-headless.bat" --model model\%%m.nlogo --setup-file replication\experiments_%%m.xml --experiment %%e --table replication\output\o2_%%m_%%e.csv --threads %THREADS%
where Rscript >nul 2>nul && (Rscript replication\summarise.R replication\output) || echo Rscript is not on PATH: start R in this folder and run source("replication/summarise.R")
