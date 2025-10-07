# Hepatitis Delta Virus Genome Alignment Pipeline

Nextflow pipeline for automated alignment and analysis of Hepatitis delta virus genomes from NGS sequencing.

## Author

Mitra Aftabi - NGS Analysis Exam - Pipelining Module

## Description

This pipeline automates the workflow for comparing Hepatitis delta virus genomes to a reference genome. It performs:

1. Downloads reference genome from NCBI GenBank
2. Concatenates reference with sample genomes using `collect()` and `cat`
3. Aligns sequences using MAFFT
4. Cleans alignment using TrimAl with `-automated1` method
5. Generates visualization report (HTML)

## Requirements

- Nextflow (≥22.10.0)
- Singularity/Apptainer
- Internet connection

## Quick Start

### Basic usage
```bash
nextflow run main_3.nf -profile singularity
