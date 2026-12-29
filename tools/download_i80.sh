#!/bin/bash
# Download the public I-80 rows from the U.S. DOT ITS DataHub (about 250 MB, no account).
# Then in MATLAB:  startup_hh; convertPortal('data/raw/i80.csv','data/processed',hhConfig())
cd "$(dirname "$0")/.." || exit 1; mkdir -p data/raw; out=data/raw/i80.csv; rm -f "$out"
api=https://data.transportation.gov/resource/8ect-6jqj.csv
col=vehicle_id,frame_id,total_frames,global_time,local_x,local_y,v_length,v_class,lane_id
part(){ # start and end in ms; one request at a time, the portal refuses many at once
  for try in 1 2 3 4 5; do
    curl -sSf -m 180 -G "$api" --data-urlencode "\$select=$col" --data-urlencode "\$limit=2000000" \
      --data-urlencode "\$where=location='i-80' AND global_time>=$1 AND global_time<$2" -o data/raw/part.csv && break; sleep $((try*5)); done
  [ -s "$out" ] || head -1 data/raw/part.csv | tr -d '"' > "$out"; tail -n +2 data/raw/part.csv | tr -d '"' >> "$out"; }
for t in $(seq 1113433135300 200000 1113434135300) $(seq 1113436735300 200000 1113438535300); do part "$t" $((t+200000)); done
rm -f data/raw/part.csv; echo "$(($(wc -l < "$out")-1)) rows (4566387 expected)"
