nextflow.enable.dsl=2

// params:

params.sheet            = "sample-sheet.csv"
params.help             = false
params.id               = "ARCAS_PROJECT"
params.ref              = "/app/arcasHLA"
params.genotype         = "${projectDir}/ARCAS_GENOTYPES*.json"

if( params.help ) {

log.info """
A R C A S  -  H  L  A      W  O  R  K  F  L  O  W  -  @bixBeta
=======================================================================================================================================================================
Usage:
    nextflow run main.nf < args ... >

Args:
    * --help           : Prints this help documentation
    * --id             : Project ID 
    * --sheet          : sample-sheet.csv < default: looks for a file named sample-sheet.csv in the project dir >

        -------------------------------------------
        Sample Sheet Example:    
        label   bam          
        SS1     SS1_R1.bam 
        SS2     SS2_R1.bam 
        .
        .
        . etc.
        -------------------------------------------

"""

    exit 0
}


ch_sheet = channel.fromPath(params.sheet)
ch_ref   = channel.value(params.ref)
meta_ch = ch_sheet
        |  splitCsv( header:true )
        |  map { row -> [row.label, file(row.bam)] }
        |  view 


include {EXTRACT; GENOTYPE; MERGE  } from './modules/arcas'








workflow{

    EXTRACT(meta_ch)

    ch_fqs = EXTRACT.out.extract_fqs.view()
    GENOTYPE(ch_fqs)

    ch_genotypes = GENOTYPE.out.genotype_json.map { id, json -> json }
                        | collect
                        | view
    // RENAME_JSON(ch_genotypes)

    // ch_named_genotype = RENAME_JSON.out.named_genotype
    //                     | collect
    //                     | view 
    //ch_named_genotype = channel.fromPath(params.genotype)

    MERGE(ch_genotypes)
}