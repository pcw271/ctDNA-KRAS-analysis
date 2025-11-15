%%bash
cat << 'EOF' > scripts/02_leftalign.sh
#!/bin/bash
set -e

BAM_DIR=bam
OUT_DIR=bam_realigned
REF=reference/hg19.fa

mkdir -p $OUT_DIR

for SAMPLE in baseline ontx pbmc; do
    echo "Left-aligning indels for $SAMPLE"

    gatk LeftAlignIndels \
        -I $BAM_DIR/${SAMPLE}.bam \
        -R $REF \
        -O $OUT_DIR/${SAMPLE}.left.bam

    samtools index $OUT_DIR/${SAMPLE}.left.bam
done
EOF

chmod +x scripts/02_leftalign.sh
