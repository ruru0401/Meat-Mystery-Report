#!/bin/bash
#SBATCH --job-name=alignment_job
#SBATCH --partition=teach_cpu
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --time=00:30:00
#SBATCH --mem=4G
#SBATCH --account=bisc040764

module load clustal-omega/1.2.4-skoy

clustalo -i "$HOME/all_outlets_unaligned.fasta" \
  -o "$HOME/all_outlets_aligned.fasta" 
