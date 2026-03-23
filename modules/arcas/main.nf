

process EXTRACT {

    maxForks 8
    tag "$id"
    label 'process_arcashla'
    
    // publishDir "trimmed_fastqs", mode: "symlink", overwrite: true
    // publishDir "fastp_logs", mode: "symlink", overwrite: true, pattern:"*.fastp.json"
    publishDir "ARCAS_OUTS",        mode: "symlink", overwrite: true

    input:
        tuple val(id), path(bam)
    
    
    output:
        tuple val(id), path("${id}_extract_out")                        , emit: ext_fulldir
        tuple val(id), path("${id}_extract.log")                        , emit: extract_log
        tuple val(id), path("${id}_extract_out/*.gz")                   , emit: extract_fqs
        

    script:

        """
            export PATH=\$PATH:/app/arcasHLA/
            export PATH=\$PATH:/app/arcasHLA/scripts

            # arcasHLA reference --version 3.9.0

            arcasHLA extract \\
                ${bam} \\
                -o ${id}_extract_out \\
                -t 12 -v --log ${id}_extract.log 

        """
    

}



process GENOTYPE {

    maxForks 8
    tag "$id"
    label 'process_arcashla'
    

    publishDir "ARCAS_OUTS",        mode: "symlink", overwrite: true

    input:
        tuple val(id), path(reads)
    
    
    output:
        tuple val(id), path("${id}_geno_out")                           , emit: geno_fulldir
        tuple val(id), path("${id}_geno_out/*genes.json")               , emit: gene_json
        tuple val(id), path("${id}_geno_out/*genotype.json")            , emit: genotype_json
        tuple val(id), path("${id}_genotype.log")                       , emit: genotype_log
        

    script:

        """
            export PATH=\$PATH:/app/arcasHLA/
            export PATH=\$PATH:/app/arcasHLA/scripts

            # arcasHLA reference --version 3.9.0

            arcasHLA genotype \\
                ${reads[0]} ${reads[1]} \\
                -o ${id}_geno_out \\
                -t 12 -v --log ${id}_genotype.log 

        """
    

}

// process RENAME_JSON {
//     publishDir "ARCAS_GENOTYPES" , mode: "copy"

//     input:
//     tuple val(id), path(json)

//     output:
//     path "${id}.genotype.json"          , emit: named_genotype

//     script:
//     """
//     cp ${json} ${id}.genotype.json
//     """
// }



process MERGE {

    maxForks 8
    tag "$id"
    label 'process_arcashla'
    

    publishDir "MERGED_OUTS",        mode: "symlink", overwrite: true

    input:
        path(jsons)
    
    
    output:
        path("*")               , emit: merged_genotype_tsv
        

    script:

        """
            export PATH=\$PATH:/app/arcasHLA/
            export PATH=\$PATH:/app/arcasHLA/scripts

            # arcasHLA reference --version 3.9.0

            arcasHLA merge --indir `pwd`

        """
    

}