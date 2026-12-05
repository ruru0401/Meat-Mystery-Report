To run this analysis, clone this repository and install R with the ape, ggplot2 and cluster packages, and Python with Biopython and Matplotlib. Use Bash (e.g. Git Bash on Windows) for data preparation. The DNA and protein sequence alignments were run on BluePebble using Clustal Omega 1.2.4.

### Step 1. Prepare the FASTA files

Place all FASTA files under `sequences_by_outlet/`, keep original folder structure. For example, files from Outlet 07 are stored in sequences_by_outlet/outlet_07/.
Run:
```bash
bash 01_prepare_fasta.sh
```

It collects all sequences with new naming method 'outlet_* __seq*', and put all renamed files into `prepared_fasta/`. It also changes headers in all files to include which outlets it's from, for example `>seq014` becomes `>outlet_07|seq014`. 
Run following command to combine all sequence into one new fasta file:
```bash
cat prepared_fasta/outlet_*.fasta > all_outlets_unaligned.fasta
```

### Step 2. Identify sequence groups

#### 2-1. Align the DNA sequences on BluePebble
100 DNA sequences are aligned using Clustal Omega 1.2.4 for the downstream genetic distance calculation and PCoA.
Use `scp` to upload `all_outlets_unaligned.fasta` and use `ssh` login BluePebble. 
Then load  Clustal Omega and submit the alignment job. 
Run:
```bash
sbatch align_dna.sh
```
Log out from BluePebble and download `all_outlets_aligned.fasta`. 

#### 2-2. Create PCoA plots colored by outlets or clustering
Run this part with `meat report.R` script

### step3_Select representative sequences
Run this part with `meat report.R` script

### Step4_Predict ORFs and translate
Run 1st chunk in `meat report.ipynb`

### Step5_Investigate the bacterial taxa
Run BLASTP against NCBI ClusteredNR for each of the five query proteins and select four references per group.
Select four likely protein references based on protein annotations, query coverage, amino-acid identity and E-values.
Record selected accessions and download FASTA files. 
Use group and reference numbers as filenames, for example `0101.fasta` for Group 1 Reference 1. 
Select RpoB sequence of *Caulobacter vibrioides* (`WP_010918390.1`) as `outgroup.fasta`. It belongs to Pseudomonadota, outside the two phyla represented by the selected ingroup references.

### Step6_Align the sequences
Run 2nd chunk in `meat report.ipynb` to combine representative and outgroup sequences with the query sequences
Use `scp` to upload `rpoB_for_alignment.fasta` and use `ssh` login BluePebble. 
Then load  Clustal Omega and submit the alignment job. 
Run:
```bash
sbatch align_protein.sh
```
Log out from BluePebble and download `rpoB_clustalo_aligned.fasta`. 

### Step7_Estimate a phylogeny
Run 3rd chunk in `meat report.ipynb`
