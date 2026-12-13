# From BAM to STITCH 

0. Downsample to 2x, 1x, 0.5x 

Use the script `0.downsample_to_X.slurm` with the target coverage and the BAM path

BAM paths are in `../0.lists/RP_bams_to_use.txt` for the high coverage and in `../0.lists/lc_bams_to_use.txt` for the low-coverage samples.

Submit as such 

```shell

awk '{print "sbatch 0.downsample_to_X.slurm 2 "$1}' ../0.lists/RP_bams_to_use.txt | bash
awk '{print "sbatch 0.downsample_to_X.slurm 1 "$1}' ../0.lists/RP_bams_to_use.txt | bash
awk '{print "sbatch 0.downsample_to_X.slurm 0.5 "$1}' ../0.lists/RP_bams_to_use.txt | bash

awk '{print "sbatch 0.downsample_to_X.slurm 2 "$1}' ../0.lists/lc_bams_to_use.txt | bash
awk '{print "sbatch 0.downsample_to_X.slurm 1 "$1}' ../0.lists/lc_bams_to_use.txt | bash
awk '{print "sbatch 0.downsample_to_X.slurm 0.5 "$1}' ../0.lists/lc_bams_to_use.txt | bash
```

Careful the latter commands will submit 1.2k jobs each so space them out. 

Also good idea to keep the job ids to match to sample names probs through adding ` &> 2x_jobs.txt` after each command and adjusting the number to the right coverage. 

After this index all bam files by :
```shell
# run in screen cause long
cd ../1.data/1.bam/2x/
module load samtools 
for file in *.bam ; do samtools index $file ;done 
```

1. Call variant positions in the low coverage samples 

STITCH needs a set of variant positions to run so we need to call variants in the lc data we downsampled 

do it with `1.call_variants_lc.slurm`

```shell
awk '{print "sbatch 1.call_variants_lc.slurm 2 "$1}' ../0.lists/autosomes.txt | bash
awk '{print "sbatch 1.call_variants_lc.slurm 1 "$1}' ../0.lists/autosomes.txt | bash
awk '{print "sbatch 1.call_variants_lc.slurm 0.5 "$1}' ../0.lists/autosomes.txt | bash
```

This writes a file of SNP positions and alleles in `../1.data/2.snplists/` which can be used with STITCH

2. Variant calling in high-coverage samples 

Call SNPs in the 93 High Coverage samples per autosomal scaffold using `2.0.call_variants_hc.slurm`

```shell
awk '{print "sbatch 2.0.call_variants_hc.slurm "$1}' ../0.lists/autosomes.txt | bash 
```

3. Run STITCH


