#!/bin/bash
#SBATCH --job-name=rnaseq_test
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=slurm-%j.out

set -euo pipefail

module purge
module spider Java >/dev/null 2>&1 && module load Java/17 || true

# Nextflow in ~/bin
export PATH="$HOME/bin:$PATH"

# Caches on scratch + Apptainer
export NXF_CONTAINER_ENGINE=apptainer
export NXF_APPTAINER_CACHEDIR=/parallel_scratch/$USER/nfcore/rnaseq_test/singularity
export APPTAINER_CACHEDIR="$NXF_APPTAINER_CACHEDIR"
export APPTAINER_TMPDIR=/parallel_scratch/$USER/nfcore/rnaseq_test/tmp
export NXF_WORK=/parallel_scratch/$USER/nfcore/rnaseq_test/work
mkdir -p "$NXF_WORK" "$APPTAINER_CACHEDIR" "$APPTAINER_TMPDIR"

cd /parallel_scratch/$USER/nfcore/rnaseq_test

# Run TEST dataset; use Apptainer and Slurm executor
nextflow run nf-core/rnaseq \
  -profile test,singularity \
  -process.executor slurm \
  --outdir /parallel_scratch/$USER/nfcore/rnaseq_test/results \
  -work-dir /parallel_scratch/$USER/nfcore/rnaseq_test/work \
  -with-report -with-trace -with-timeline \
  -resume
