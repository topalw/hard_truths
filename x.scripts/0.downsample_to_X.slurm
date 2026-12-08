#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=downsample
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load samtools

ref='/work/FAC/FBM/DEE/jgoudet/barn_owl/Common/mapping_tytoalba2026/auxiliary_files/refgenome/Final_FatherAssembly.fa'

target=${1}
bam=${2}

outbam="../1.data/1.bam/${target}x/$(basename $bam .bam)_downsampled.bam"

# get current coverage 
current=$(samtools coverage -d 500 -q 20 -Q 20 ${bam} | awk 'NR>1{sum+=$7*($3-$2+1); len+=($3-$2+1)} END{print sum/len}' )

echo "${bam}" 
echo "current coverage is ${current} X"

fraction=$(echo "$target / $current" | bc -l)

echo "fraction of coverage is $fraction"

samtools view -b -s 42"${fraction#0}" $bam > $outbam

new=$(samtools coverage -d 500 -q 20 -Q 20 ${outbam} | awk 'NR>1{sum+=$7*($3-$2+1); len+=($3-$2+1)} END{print sum/len}' )

echo "new coverage is $new"

