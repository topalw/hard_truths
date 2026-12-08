#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=call_hc
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load bcftools 

ref='/work/FAC/FBM/DEE/jgoudet/barn_owl/Common/mapping_tytoalba2026/auxiliary_files/refgenome/Final_FatherAssembly.fa'

# scaffold
ss=${1}

bamlist="../0.lists/RP_bams_to_use.txt"

SNPs="../1.data/3.vcf/High_Coverage_SNPcall_${ss}.vcf.gz"

# make mask if needed
fullmask="/work/FAC/FBM/DEE/jgoudet/barn_owl/Common/ref_genome_2025/TytoAlbaRefGenome2025/FatherAssembly/5_MappabilityMask/Final_FatherAssembly.150.90.SNPableRegions.bed"

mask="../1.data/2.snplists/masks/${ss}_SNPable_mask.bed"

if [ ! -e ${mask} ] ; then
	grep -w "${ss}" $fullmask > $mask
fi

# call SNPs (permissively) 
bcftools mpileup -B -q 20 -Q 20 -a "INFO/AD,AD,DP" -f ${ref} -R ${mask} -Ou -b ${bamlist} | bcftools call -V indels -mv -Ou | bcftools view -m2 -M2 -Oz -o ${SNPs}


