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


