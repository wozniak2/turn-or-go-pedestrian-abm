# Should I turn or should I go? Pedestrian walking model

NetLogo model and scripts for:

> Woźniak, M., & Dzięcielski, M. (2023). Should I turn or should I go? Simulation of pedestrian behaviour in an urban environment. *Journal of Simulation*, 17(4), 462–476. https://doi.org/10.1080/17477778.2022.2029594

Agents walk from a common starting point to a destination through a residential area in Poznań (Poland). The area comes from GIS layers projected onto a grid of 201 × 201 patches (1 patch ≈ 1 m): buildings, footways and paved internal roads. At each step an agent compares five directions (ahead, 30° and 90° to each side). A direction is worth more the closer it leads to the destination, and less when a building or another obstacle lies ahead. Agents adjust their speed to the people in front of them and turn back when they get stuck. The paper describes the model in full, with its parameters in Table 1.

## Contents

| Path | What it is |
|---|---|
| `model/sim32rev2.nlogo` | Scenario 1: walk from the start point to the destination |
| `model/sim32rev3.nlogo` | Scenario 2: the same route with an obstacle (construction) at a crossroads; the obstacle is the extra polygon in `dane/bui_m.shp` |
| `model/sim32rev4.nlogo` | Scenario 3: the same route with additional pedestrians who walk in random directions from the centre of the area |
| `model/dane/` | GIS layers loaded by the models (WGS 84): `bui` buildings, `bui_m` buildings plus the obstacle, `foot` footways, `int` paved internal roads |
| `replication/` | BehaviorSpace experiments, a Windows run script and a summary script (base R) |
| `replication/results/` | Output of the test run described below (`summary.csv`) |
| `R/original/` | The R scripts used for the paper (kept as a record, see below) |

The models were built in NetLogo 6.0.4 with the `gis` extension and run without changes in NetLogo 6.4.0.

### Differences between the three model files

The three files were developed one after another, so besides the scenario itself they differ in a few details:

* `sim32rev3` and `sim32rev4` keep the map's proportions when projecting it onto the grid (`gis:set-world-envelope`); `sim32rev2` stretches it to fill the grid (`gis:set-world-envelope-ds`). The patch numbers of the start point and the destination therefore differ between the files, but they are the same places on the map.
* In `sim32rev3` and `sim32rev4` agents adjust their speed before each step and slow down when the way ahead is blocked; in `sim32rev2` they adjust it after the step.
* The `head` reporter gives the standard deviation of agents' headings in `sim32rev2` and their mean heading in `sim32rev3` and `sim32rev4`.
* In `sim32rev4` the additional pedestrians (breed `crowds`, 105 agents) start moving at tick 75.

## Running the model

Open a model file in NetLogo, set the sliders, press **setup** and **go**. Slider names and the symbols used in the paper:

| Slider | Paper (Table 1) | Table 1 value | Saved in `sim32rev2` | Saved in `sim32rev3`, `sim32rev4` |
|---|---|---|---|---|
| `num-agen` | number of agents | 25 and 50 | 50 | 25 |
| `magnit-val` | *e*, deterministic component of walking | 0.5 | 1 | 1 |
| `scent-val` | *ld*, value of the destination patch | 50 | 50 | 50 |
| `aversion` | *a*, aversion to a blocked patch ahead | 25 | 50 | 50 |
| `discount2` | *rb*, discount for buildings | 0.5 | 0.09 | 0.31 |
| `discount` | *ro*, discount for other obstacles | 0.5 | 0.51 | 0.27 |
| `speed-limit` (set in the code) | maximum speed | 1.2 | 1.5 | 1.5 |

A speed that would drop below zero is reset to 0.4 patch per tick.

## Replication

`replication/experiments_<model>.xml` repeat the design of the paper: each scenario with 25 and 50 agents, 100 runs of 300 ticks, run *i* with `random-seed i`. Each file has two experiments: `archived` uses the slider values saved in the model file, `table1` uses the values of Table 1.

Windows: run `replication\run_replication.bat` (set `NETLOGO` if NetLogo is not in `C:\Program Files\NetLogo 6.4.0`; NetLogo's headless launcher needs Java 17 or newer on `PATH` or in `JAVA_HOME`). On macOS or Linux, from the repository root, for each model and experiment:

```sh
"/path/to/NetLogo 6.4.0/netlogo-headless.sh" --model model/sim32rev2.nlogo \
  --setup-file replication/experiments_sim32rev2.xml --experiment archived \
  --table replication/output/o2_sim32rev2_archived.csv --threads 10
Rscript replication/summarise.R replication/output
```

### Test run (December 2026)

All three models were run without changes in NetLogo 6.4.0 with the design above: 1,200 runs in total, none failed (`replication/results/summary.csv`). With the parameter values of Table 1 (experiment `table1`), averages over 100 runs, with Table 2 of the paper in brackets:

| Scenario | Agents | Incoherence | Coverage | Completion | Pace |
|---|---|---|---|---|---|
| 1 | 25 | 22.1 (25) | 0.17 (0.16) | 0.24 (0.21) | 1.12 (1.03) |
| 1 | 50 | 15.1 (18) | 0.21 (0.19) | 0.14 (0.15) | 1.02 (0.90) |
| 2 | 25 | 26.2 (24) | 0.15 (0.15) | 0.02 (0.16) | 0.80 (0.97) |
| 2 | 50 | 19.0 (19) | 0.17 (0.16) | 0.01 (0.10) | 0.69 (0.79) |
| 3 | 25 | 22.8 (28) | 0.22 (0.17) | 0.36 (0.35) | 0.83 (1.06) |
| 3 | 50 | 17.0 (20) | 0.27 (0.21) | 0.19 (0.25) | 0.73 (0.95) |

Incoherence is the standard deviation over time of the `head` reporter, coverage the share of walkable patches visited, completion the share of agents at the destination after 300 ticks, and pace the mean speed in patches per tick.

The patterns described in the paper hold. With more agents, incoherence, completion and pace fall and coverage rises. Coverage is highest in Scenario 3 and lowest in Scenario 2. Two differences stand out: fewer agents get past the obstacle in Scenario 2 within 300 ticks than in Table 2, and agents in Scenarios 2 and 3 walk about 20% slower. Exact numbers cannot be reproduced because the original random seeds were not recorded and the paper used NetLogo 6.0.4.

Experiment `archived` (slider values saved in the files, maximum speed 1.5) gives faster walking and higher completion. Its Scenario 1 agrees with the saved run behind Figures 5–8: 74% of 25 agents reach the destination here, 68% in the saved run.

## Original scripts

`R/original/` holds the R scripts used for the paper. They ran the model from R through the RNetLogo package (NetLogo 6.0.4) and were run interactively, so some of them refer to objects or files that are not part of this repository. Two changes were made before publishing: absolute file paths were replaced by paths relative to the repository root, and Google Maps API keys (used only for background maps) were replaced by `Sys.getenv("GOOGLE_MAPS_API_KEY")`.

| Script | Use in the paper |
|---|---|
| `sim_scenarios.R` | walking criteria for the three scenarios (Figure 9, Table 2) |
| `simulations.R`, `sim_rev3.R` | agents' trajectories and density plots (Figures 5–8) |
| `fig1.R` | map of the simulated area (Figure 1) |

## Licence and data

Code: MIT licence (see `LICENSE`).

`bui`, `bui_m` (except the added obstacle polygon) and `foot` are extracts of OpenStreetMap data, © OpenStreetMap contributors, available under the Open Database License (ODbL) 1.0 (https://www.openstreetmap.org/copyright). `int` (paved internal roads) was digitised from the City of Poznań web map service.

## Citation

Please cite the article above (see also `CITATION.cff`).
