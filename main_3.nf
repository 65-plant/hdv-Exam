
nextflow.enable.dsl=2

params.accession = 'M21012'
params.input_dir = './data/hepatitis'
params.outdir = './results'

log.info """\
    HDV GENOME ALIGNMENT PIPELINE
    ========================================
    Reference accession : ${params.accession}
    Input directory     : ${params.input_dir}
    Output directory    : ${params.outdir}
    ========================================
    """
    .stripIndent()

process DOWNLOAD_REFERENCE {
    tag "${params.accession}"
    publishDir "${params.outdir}/reference", mode: 'copy'
    
    output:
    path "${params.accession}.fasta"
    
    script:
    """
    wget "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=${params.accession}&rettype=fasta&retmode=text" -O ${params.accession}.fasta
    """
}

process CONCATENATE_FASTAS {
    publishDir "${params.outdir}/combined", mode: 'copy'
    
    input:
    path reference
    path sample_fastas
    
    output:
    path "all_sequences.fasta"
    
    script:
    """
    cat ${reference} ${sample_fastas} > all_sequences.fasta
    """
}

process MAFFT_ALIGN {
    tag "MAFFT alignment"
    container 'https://depot.galaxyproject.org/singularity/mafft:7.520--h031d066_3'
    publishDir "${params.outdir}/alignment", mode: 'copy'
    
    input:
    path combined_fasta
    
    output:
    path "aligned.fasta"
    
    script:
    """
    mafft --auto ${combined_fasta} > aligned.fasta
    """
}

process TRIMAL_CLEANUP {
    tag "TrimAl cleanup"
    container 'https://depot.galaxyproject.org/singularity/trimal:1.4.1--h9f5acd7_6'
    publishDir "${params.outdir}/trimmed", mode: 'copy'
    
    input:
    path aligned_fasta
    
    output:
    path "alignment_trimmed.fasta", emit: fasta
    path "alignment_trimmed.html", emit: html
    
    script:
    """
    trimal -in ${aligned_fasta} -out alignment_trimmed.fasta -htmlout alignment_trimmed.html -automated1
    """
}

workflow {
    reference_ch = DOWNLOAD_REFERENCE()
    
    sample_fastas_ch = Channel
        .fromPath("${params.input_dir}/*.fasta")
        .collect()
    
    combined_ch = CONCATENATE_FASTAS(reference_ch, sample_fastas_ch)
    
    aligned_ch = MAFFT_ALIGN(combined_ch)
    
    TRIMAL_CLEANUP(aligned_ch)
}

workflow.onComplete {
    log.info """\
        Pipeline completed!
        ---------------------------
        Status      : ${workflow.success ? 'SUCCESS' : 'FAILED'}
        Duration    : ${workflow.duration}
        Results dir : ${params.outdir}/trimmed
        
        Main outputs:
        - ${params.outdir}/trimmed/alignment_trimmed.fasta
        - ${params.outdir}/trimmed/alignment_trimmed.html
        """
        .stripIndent()
}
