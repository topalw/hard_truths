#!/bin/bash
#SBATCH --partition cpu
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --account jgoudet_barn_owl
#SBATCH --job-name=get_SNP_pos
#SBATCH -o OUT/%x_%A.stdout
#SBATCH -e OUT/%x_%A.stderr

module load bcftools 

ref='/work/FAC/FBM/DEE/jgoudet/barn_owl/Common/mapping_tytoalba2026/auxiliary_files/refgenome/Final_FatherAssembly.fa'

# target coverage 
target=${1}
# scaffold
ss=${2}

bamlist=${target}x.bamlist.txt 

if [ ! -e ${bamlist} ] ; then
	ls ../1.data/1.bam/${target}x/*.bam > ${bamlist}
fi

SNPs="../1.data/2.snplists/${target}x_${ss}.snplist.txt"

ulimit -n 1500 # file limit 

# make mask if needed

fullmask="/work/FAC/FBM/DEE/jgoudet/barn_owl/Common/ref_genome_2025/TytoAlbaRefGenome2025/FatherAssembly/5_MappabilityMask/Final_FatherAssembly.150.90.SNPableRegions.bed"

mask="../1.data/2.snplists/masks/${ss}_SNPable_mask.bed"

if [ ! -e ${mask} ] ; then
	grep -w "${ss}" $fullmask > $mask
fi

# call SNPs (permissively) 

bcftools mpileup -B -q 20 -Q 20 -a "INFO/AD,AD,DP" -f ${ref} -R ${mask} -Ou -b ${bamlist} |\
 bcftools call -V indels -mv -Ou |\
 bcftools view -m2 -M2 -Ou |\
 bcftools query -i 'F_MISSING<=0.3 && QUAL>=20' -f "%CHROM\t%POS\t%REF\t%ALT" >\
 ${SNPs}


