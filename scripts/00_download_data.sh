# Automatically set project root to the current directory
PROJECT=$(pwd)

# Directories
SRA_DIR=$PROJECT/sra
RAW_FASTQ_DIR=$PROJECT/raw_fastq

mkdir -p "$SRA_DIR" "$RAW_FASTQ_DIR"

# Patient CTC341 runs
BASELINE=SRR13973727
ONTX=SRR13973726
PBMC=SRR13973943
#TUMOR=SRR13973883

# 1. Download SRA files
for RUN in $BASELINE $ONTX $PBMC; do
  prefetch --output-directory "$SRA_DIR" $RUN
done

# 2. Convert to FASTQ (manual gzip for universal compatibility)
for RUN in $BASELINE $ONTX $PBMC; do
  fasterq-dump "$SRA_DIR/$RUN/$RUN.sra" \
    --outdir "$RAW_FASTQ_DIR" \
    --split-files

  gzip "$RAW_FASTQ_DIR/${RUN}_1.fastq"
  gzip "$RAW_FASTQ_DIR/${RUN}_2.fastq"
done