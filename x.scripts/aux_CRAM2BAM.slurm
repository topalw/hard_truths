#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=CRAM2BAM
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load samtools

ref='/work/FAC/FBM/DEE/jgoudet/barn_owl/atopalou/ref_genome_2020/Tyto_reference_Jan2020.fasta'

bam="$(basename ${1} .cram).bam"

samtools view -@ 4 -T ${ref} -B -o ../1.data/1.bam/${bam} ${1}

rm $1
