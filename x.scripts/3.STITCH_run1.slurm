#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=downsample
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load 

K=30
# should we run it for POS LIST ? 
# should we run it for SS ? 
# incorporate target coverage 

bams="2x.bamlist.txt"
pos=${}  

ss=`basename $pos _pos.txt | cut -d '_' -f 1,2`
out=`basename $pos _pos.txt`

Ne=10000 # user-defined 
ngen=1350  # scales with Ne and K 

# make output dir
if [ ! -e ../1.data/3.vcf/STITCH/${out} ]
then
        mkdir -p ../1.data/0.vcfs/STITCH/results/${out}
fi
# file limit
ulimit -n 3000
# location of conda 
source ~/work/miniconda3/etc/profile.d/conda.sh
conda activate stitch
# command to run STITCH
STITCH.R --chr=${ss} --bamlist=${bams} --posfile=${pos} --outputdir=../1.data/0.vcfs/STITCH/results/${out}/ --K=${K} --nGen=${ngen} --nCores=4 --method='diploid'
