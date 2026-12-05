#!/bin/bash
#SBATCH --job-name=rpob_protein_alignment
#SBATCH --partition=teach_cpu
#SBATCH --account=bisc040764
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=2
#SBATCH --time=00:30:00
#SBATCH --mem=4G
#SBATCH --output=rpob-clustalo-%j.log

module load clustal-omega/1.2.4-skoy

clustalo -i "$HOME/rpoB_for_alignment.fasta" \
  -o "$HOME/rpoB_clustalo_aligned.fasta" \
  --seqtype=Protein --outfmt=fasta --threads=2
