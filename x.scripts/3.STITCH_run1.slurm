#!/bin/bash
#SBATCH --time=24:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=STITCH
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

# file limit
ulimit -n 1500
# location of conda
module purge 
unset R_LIBS R_LIBS_USER R_LIBS_SITE
source ~/work/miniconda3/etc/profile.d/conda.sh

conda activate stitch

K=30
# SNP file 
pos=${1}  
# e.g. 2x_Fa_chr8_8_13mb_snplist.txt
ss=`basename $pos .snplist.txt | cut -d '_' -f 2,3`
region=`basename $pos .snplist.txt | cut -d '_' -f 4,5`
target=`basename $pos | cut -d '_' -f 1` # note it carries the x
bams="${target}.bamlist.txt"

out="../1.data/3.vcf/STITCH/${target}_${ss}_run1.vcf.gz"

Ne=10000 # user-defined 
ngen=1350  # scales with Ne and K 

# make output dir
mkdir -p ../1.data/3.vcf/STITCH/run1/${target}

# command to run STITCH
STITCH.R \
 --chr=${ss} \
 --bamlist=${bams} \
 --posfile=${pos} \
 --outputdir=../1.data/3.vcf/STITCH/run1/${target} \
 --K=${K} \
 --nGen=${ngen} \
 --nCores=4 \
 --method='diploid'

