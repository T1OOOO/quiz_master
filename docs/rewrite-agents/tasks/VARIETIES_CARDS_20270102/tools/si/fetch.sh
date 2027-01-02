#!/bin/bash
# Rebuild the open-access picture index (si/u.pkl) from scratch.
# Usage: cp -r tools /tmp/quiz-cards && cd /tmp/quiz-cards && bash si/fetch.sh [keys-file]
# Needs about 1.2 GB of disk. Hosts: smithsonian-open-access.s3.amazonaws.com, storage.googleapis.com
set -e
cd "$(dirname "$0")"; K=${1:-smithsonian-keys.txt}; mkdir -p meta ../m2/im ../n8x ../nx
B=https://smithsonian-open-access.s3.amazonaws.com; G=https://storage.googleapis.com/gcs-public-data--met
[ -s MetObjects.csv ] || curl -sf -o MetObjects.csv $G/MetObjects-public.csv
[ -s met_image.csv ] || curl -sf -o met_image.csv $G/met_image.csv
export B
xargs -P 8 -I{} sh -c 'f=meta/$(echo {} | cut -d/ -f3- | tr / _); [ -e $f ] || curl -s $B/{} | grep -a online_media | grep -a CC0 > $f || true' < "$K"
python3 m1.py | head -1; python3 m2.py
# the later scripts expect these files to exist
touch red_nmah.jsonl red_nmnheducation.jsonl ../nt/all.k ../nx/drop14.txt
