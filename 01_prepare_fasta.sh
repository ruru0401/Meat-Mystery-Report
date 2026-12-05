#!/usr/bin/env bash

mkdir -p prepared_fasta

for file in sequences_by_outlet/outlet_*/*.fasta
do
    outlet=$(basename "$(dirname "$file")")
    filename=$(basename "$file")

    sed "s/^>/>${outlet}|/" "$file" > "prepared_fasta/${outlet}__${filename}"
done
