#!/usr/bin/env bash
# -------------------------------------------------------
# FASTA Analysis Pipeline
# Usage: ./analyze_sequences.sh <file.fasta>
# -------------------------------------------------------

# --- 1) Argument check ---
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <file.fasta>"
  exit 1
fi

in="$1"

if [[ ! -f "$in" ]]; then
  echo "Error: File '$in' not found."
  exit 1
fi

# --- 2) Total number of sequences (lines starting with '>') ---
num_seqs=$(grep -c '^>' "$in")

# --- 3) Total number of bases (excluding header lines) ---
total_bases=$(grep -v '^>' "$in" | tr -d '\n' | wc -c)

# --- 4) GC content (%) ---
seq_data=$(grep -v '^>' "$in" | tr -d '\n' | tr '[:lower:]' '[:upper:]')
GC=$(echo "$seq_data" | tr -cd 'GC' | wc -c)
ATGC=$(echo "$seq_data" | tr -cd 'ATGC' | wc -c)
GC_pct=$(awk -v g="$GC" -v atgc="$ATGC" 'BEGIN { if (atgc>0) printf("%.2f",100*g/atgc); else print "0.00" }')

# --- 5) Sequence lengths ---
lengths=$(awk '
  /^>/ { if (len>0) print len; len=0; next }
  { len+=length($0) }
  END { if (len>0) print len }
' "$in")

shortest=$(echo "$lengths" | sort -n | head -1)
longest=$(echo  "$lengths" | sort -n | tail -1)

# --- 6) Output results ---
echo "-----------------------------------------"
echo "FASTA Analysis Report"
echo "-----------------------------------------"
printf "%-28s %s\n" "File:" "$in"
printf "%-28s %s\n" "Total sequences:" "$num_seqs"
printf "%-28s %s\n" "Total bases:" "$total_bases"
printf "%-28s %s%%\n" "GC content:" "$GC_pct"
printf "%-28s %s\n" "Shortest sequence length:" "$shortest"
printf "%-28s %s\n" "Longest sequence length:" "$longest"
echo "-----------------------------------------"

