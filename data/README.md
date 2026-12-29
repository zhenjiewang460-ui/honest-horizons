# Data

All trajectories are public. No employer data and no participant data are used. The results of the main study contain no
synthetic trajectories. The V2 stress tests add invented events (hard braking, cut-in) to recorded traffic and say so.

**V2 package:** only `processed/us101_C.mat` and the sample are included. The other files are in the V1 package.
`loop_vehicles.csv` lists the cars that the closed-loop tests follow.

**Source.** U.S. Department of Transportation, Federal Highway Administration (2016):
*Next Generation Simulation (NGSIM) Vehicle Trajectories and Supporting Data.*
ITS DataHub, https://doi.org/10.21949/1504477. US Highway 101 (Hollywood Freeway), Los
Angeles, 15 June 2005, 07:50-08:35, recorded by cameras at 10 Hz on a 640 m section.
Interstate 80, Emeryville near San Francisco, 13 April 2005, 16:00-16:15 and 17:00-17:30,
about 500 m, six through lanes, of which lane 1 is a carpool lane.
License: **CC BY-SA** (the dataset's metadata names version 3.0; its landing page also
mentions 4.0). The converted files in this folder are adaptations and stay under the same
license.

| File | Recording | Role | Vehicles | Rows |
|------|-----------|------|---------:|-----:|
| `processed/us101_A.mat` | 07:50-08:05 | training | 2169 | 1,180,598 |
| `processed/us101_B.mat` | 08:05-08:20 | development, calibration | 1533 | 1,048,575 |
| `processed/us101_C.mat` | 08:20-08:35 | locked test | 1298 | 1,048,575 |
| `processed/us101_Corig.mat` | 08:20-08:35, original file | unseen last minutes (C2), data check | 1915 | 1,515,240 |
| `processed/i80_I1.mat` | I-80, 16:00-16:15 | external site | 2052 | 1,262,678 |
| `processed/i80_I2.mat` | I-80, 17:00-17:15 | external site | 1836 | 1,549,918 |
| `processed/i80_I3.mat` | I-80, 17:15-17:30 | external site | 1790 | 1,753,791 |
| `sample/us101_sample.mat` | 130 s of B | quick demo, unit tests | | |

**How the files were obtained.** The official portal was not reachable when the study began.
Block A is the original text file from the public repository
`stellina18/Traffic-Data-Analysis-for-Modelling`; blocks B and C come from
`Rim-El-Ballouli/NGSIM-US-101-trajectory-dataset-smoothing`. After block C had been scored,
the portal became reachable. I-80 was then downloaded from it (`tools/download_i80.sh`,
4,566,387 rows, no duplicates, converted with `src/convertPortal.m`), together with the archive
`US-101-LosAngeles-CA.zip`, which holds the original US-101 files. For a vehicle that was
checked, the portal table and the original file agree exactly.

**Changes made** (`src/convertBlocks.m`, `src/convertRaw.m`)

1. Unit conversion from feet to metres; integers in millimetres to save space.
2. The B and C mirrors carry *smoothed* local coordinates. The smoothing is not causal, so
   it would leak the future into model inputs. Their unsmoothed global coordinates are
   mapped back to road coordinates with a polynomial fitted on block A (residual 0.10 m
   lateral, 0.07 m longitudinal).
3. The B and C mirrors end at 1,048,576 rows, a spreadsheet limit. The vehicles after that
   row are missing. The time after the last complete entry is therefore not used
   (B up to 691 s, C up to 630 s).
4. The recordings overlap by about 90 s of clock time, and some vehicles appear in two
   files under different numbers. Training stops 60 s before block B begins.

**Known limitation of NGSIM.** Position errors, impossible accelerations and occasional
tracking errors are documented in the literature (Punzo et al. 2011; Montanino & Punzo
2013; Coifman & Li 2017). They are one reason why this project uses positions, not the
published speeds and accelerations, and tests added noise explicitly.

**Check of the mirrors against the originals.** All 1,048,575 rows of B and of C have a partner
in the original files with the same lane. The restored positions differ by a constant
offset along the road (12.3 m for B, 10.6 m for C), which has no effect because models
use relative positions. Around that offset the standard deviation is 0.06 m along the road and 0.10 m
across it. Scoring block C on the original coordinates: `results/check_mirror_C.csv`.

**Using other original files.** `convertRaw(file,'us101_B','data/processed',hhConfig())`
converts an 18-column text file.
