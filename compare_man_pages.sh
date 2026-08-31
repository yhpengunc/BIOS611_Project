#!/bin/bash

results_file="/tmp/bios611_man_page_lengths.csv"

echo "man,$(man man | wc -l)" > "$results_file"
echo "ls,$(man ls | wc -l)" >> "$results_file"
echo "find,$(man find | wc -l)" >> "$results_file"

sort -t, -k2,2gr "$results_file"
rm "$results_file"
