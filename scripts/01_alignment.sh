#!/bin/bash
set -e

echo "=== STEP 01: Automatic Reference Setup + Alignment ==="

# ------------------------------------------------------------------------------
# 1. Set project paths
# ------------------------------------------------------------------------------
PROJECT=$(pwd | sed 's/\/scripts$//')
RAW_FASTQ=$PROJECT/raw_fastq
REF_DIR=$PROJECT/reference
BAM_DIR=$PROJECT/bam

mkdir -p $REF_DIR $BAM_DIR

# ------------------------------------------------------------------------------
# 2. Download hg19 reference genome (Broad Institute mirror)
# ------------------------------------------------------------------------------
REF_FASTA=$REF_DIR/hg19.fa
REF_URL="http://hgdownload.soe.ucsc.edu/goldenPath/hg19/bigZips/hg19.fa.gz"

if [ ! -f "$REF_FASTA" ]; then
    echo "[REF] Downloading hg19 reference genome from UCSC..."

    if command -v wget >/dev/null 2>&1; then
        wget -O "$REF_FASTA.gz" "$REF_URL"
    elif command -v curl >/dev/null 2>&1; then
        curl -L -o "$REF_FASTA.gz" "$REF_URL"
    else
        echo "ERROR: install wget or curl"
        exit 1
    fi

    gunzip "$REF_FASTA.gz"
    echo "[REF] Reference download complete."
else
    echo "[REF] hg19 reference already exists."
fi

# ------------------------------------------------------------------------------
# 3. Build reference indices
# ------------------------------------------------------------------------------
if [ ! -f "$REF_FASTA.fai" ]; then
    echo "[REF] Creating samtools FASTA index..."
    samtools faidx $REF_FASTA
fi

DICT_FILE="$REF_DIR/hg19.dict"
if [ ! -f "$DICT_FILE" ]; then
    echo "[REF] Creating GATK sequence dictionary..."
    gatk CreateSequenceDictionary \
        -R $REF_FASTA \
        -O $DICT_FILE
fi

if [ ! -f "$REF_FASTA.bwt" ]; then
    echo "[REF] Creating BWA index..."
    bwa index $REF_FASTA
fi

# ------------------------------------------------------------------------------
# 4. Run BWA alignment
# ------------------------------------------------------------------------------
echo "[BWA] Starting alignment..."

BASELINE=SRR13973727
ONTX=SRR13973726
PBMC=SRR13973943
TUMOR=SRR13973883

align() {
    SAMPLE=$1
    RUN=$2
    echo "[BWA] Aligning $SAMPLE ($RUN)..."
    bwa mem -t 8 -R "@RG\tID:$SAMPLE\tSM:$SAMPLE\tPL:ILLUMINA" \
        $REF_FASTA \
        $RAW_FASTQ/${RUN}_1.fastq.gz \
        $RAW_FASTQ/${RUN}_2.fastq.gz \
        | samtools sort -o $BAM_DIR/${SAMPLE}.bam

    samtools index $BAM_DIR/${SAMPLE}.bam
}

align baseline $BASELINE
align ontx $ONTX
align pbmc $PBMC
#align tumor $TUMOR

echo "=== STEP 01 COMPLETED ==="
echo "BAM files saved in: $BAM_DIR/"
