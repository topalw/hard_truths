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

First you need to make the 5mb windows with 4Mb step to parallelize STITCH - and for it to finish this year

The following code splits the reference in such windows then overlaps the lc SNPs and drops any window with less 
than 1k SNPs - arbitrary but good sanity check. 

```Shell
mkdir -p ../0.lists/windows 

cd ../0.lists/windows

#make 5Mb windows with 4Mb step

window=5000000
overlap=1000000
step=$((window - overlap))

while read -r chrom len rest; do
    outfile="${chrom}.bed"
    > "$outfile"
    start=0
    while [ "$start" -lt "$len" ]; do
        end=$((start + window))
        if [ "$end" -gt "$len" ]; then
            end=$len
        fi
        echo -e "${chrom}\t${start}\t${end}" >> "$outfile"
        start=$((start + step))
    done
done < /work/FAC/FBM/DEE/jgoudet/barn_owl/Common/mapping_tytoalba2026/auxiliary_files/refgenome/Final_FatherAssembly.fa.fai

# overlap snp positions 

mkdir -p ../../1.data/2.snplists/windows
min_snps=1000

for bed in Fa_chr*.bed; do
    chrom=$(basename "$bed" .bed)   # e.g. Fa_chr1

    for snplist in ../../1.data/2.snplists/*_${chrom}.snplist.txt; do
        [ -f "$snplist" ] || continue
        prefix=$(basename "$snplist" | sed "s/_${chrom}.snplist.txt//")   # e.g. 0.5x, 1x, 2x

        while read -r bchrom start end; do
            start_mb=$((start / 1000000))
            end_mb=$((end / 1000000))
            out="../../1.data/2.snplists/windows/${prefix}_${chrom}_${start_mb}_${end_mb}mb_snplist.txt"
            tmp="${out}.tmp"

            awk -v s="$start" -v e="$end" '$2 > s && $2 <= e' "$snplist" > "$tmp"
            n=$(wc -l < "$tmp")

            if [ "$n" -lt "$min_snps" ]; then
                echo "${chrom} ${start}-${end}: insufficient SNPs (${n})"
                rm -f "$tmp"
            else
                mv "$tmp" "$out"
            fi
        done < "$bed"
    done
done

```


Then we can run STITCH for each 5Mb window -- ideally this would be in a 12h run with 12 Gb RAM for 4 cores

```Shell 

for file in ../1.data/2.snplist/windows/*.txt ; do
	sbatch 3.STITCH_run1.slurm $file 
done
```

