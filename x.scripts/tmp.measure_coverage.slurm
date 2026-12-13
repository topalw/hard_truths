#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=15:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=cov
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load samtools

bam=${1}

# get current coverage
current=$(samtools coverage -d 500 -q 20 -Q 20 ${bam} | awk 'NR>1{sum+=$7*($3-$2+1); len+=($3-$2+1)} END{print sum/len}' )

echo "$bam $current" >> ../0.lists/lc_depths.txt


