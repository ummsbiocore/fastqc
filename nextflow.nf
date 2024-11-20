$HOSTNAME = ""
params.outdir = 'results'  


if (!params.reads){params.reads = ""} 
if (!params.mate){params.mate = ""} 
if (!params.samplesheet){params.samplesheet = ""} 
// Stage empty file to be used as an optional input where required
ch_empty_file_1 = file("$baseDir/.emptyfiles/NO_FILE_1", hidden:true)
ch_empty_file_2 = file("$baseDir/.emptyfiles/NO_FILE_2", hidden:true)

if (params.reads){
Channel
	.fromFilePairs( params.reads,checkExists:true , size: params.mate == "single" ? 1 : params.mate == "pair" ? 2 : params.mate == "triple" ? 3 : params.mate == "quadruple" ? 4 : -1 ) 
	.set{g_1_1_g_6}
  } else {  
	g_1_1_g_6 = Channel.empty()
 }

Channel.value(params.mate).set{g_3_0_g_6}
if (params.samplesheet){
Channel
	.fromFilePairs( params.samplesheet,checkExists:true , size: params.mate == "single" ? 1 : params.mate == "pair" ? 2 : params.mate == "triple" ? 3 : params.mate == "quadruple" ? 4 : -1 ) 
	.set{g_9_2_g_6}
  } else {  
	g_9_2_g_6 = Channel.empty()
 }



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 8
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process FastQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.(html|zip)$/) "fastqc/$filename"}
input:
 val mate
 tuple val(name), file(reads)
 tuple val(sampleSheetReadName), file(sampleSheetReads)

output:
 path '*.{html,zip}'  ,emit:g_6_FastQCout04_g_7 

container 'quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0'

when:
params.run_FastQC == "yes"

script:
oldNameArr = ""
newNameArr = ""
nameUsed = ""
filesUsed = ""
// Detect the source of the reads( reads or samplesheet_reads)
if (!name.toString().contains("NO_FILE_")){
	nameUsed = name
	filesUsed = reads
} else {
	nameUsed = sampleSheetReadName
	filesUsed = sampleSheetReads
}

if (filesUsed.name instanceof List ) {
    oldNameArr = filesUsed.name.collect{ '"' + it + '"'}.toString().replaceAll("\\[", "").replaceAll("\\]","").replaceAll(","," ") 
    newNameArr = """ "${nameUsed}.R1.fastq.gz" "${nameUsed}.R2.fastq.gz" """
} else { 
	oldNameArr = """ "${filesUsed.name}" """
	newNameArr = """ "${nameUsed}.R1.fastq.gz" """
}
finalReads = newNameArr.replaceAll('"', "")


// The total amount of allocated RAM by FastQC is equal to the number of threads defined (--threads) time the amount of RAM defined (--memory)
// https://github.com/s-andrews/FastQC/blob/1faeea0412093224d7f6a07f777fad60a5650795/fastqc#L211-L222
// Dividing the task.memory by task.cpu allows to stick to requested amount of RAM in the label
def memory_in_mb = MemoryUnit.of("${task.memory}").toUnit('MB') / task.cpus
// FastQC memory value allowed range (100 - 10000)
def fastqc_memory = memory_in_mb > 10000 ? 10000 : (memory_in_mb < 100 ? 100 : memory_in_mb)
"""
old=(${oldNameArr})
new=(${newNameArr})

# Loop through the file pairs and perform renaming
for i in "\${!old[@]}"; do
    old_file="\${old[\$i]}"
    new_file="\${new[\$i]}"

    # Check conditions to avoid overwriting
    if [[ "\$old_file" != "\$new_file" && -e "\$old_file" && ! -e "\$new_file" ]]; then
        mv "\$old_file" "\$new_file"
        echo "Renamed \$old_file to \$new_file."
    else
        echo "Skipping \$old_file."
    fi
done
ls
fastqc ${finalReads}  --threads $task.cpus --memory $fastqc_memory 
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 12
}
//* platform
//* platform
//* autofill

process MultiQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /multiqc_report.html$/) "multiqc/$filename"}
input:
 path "fastqc/*"

output:
 path "multiqc_report.html" ,optional:true  ,emit:g_7_outputHTML00 

container 'quay.io/biocontainers/multiqc:1.21--pyhdfd78af_0'

script:
multiqc_parameters = params.MultiQC.multiqc_parameters
"""
multiqc ${multiqc_parameters}  -d -dd 2 .
"""

}


workflow {

g_1_1_g_6= g_1_1_g_6.ifEmpty(ch_empty_file_1) 
g_9_2_g_6= g_9_2_g_6.ifEmpty(ch_empty_file_2) 


FastQC(g_3_0_g_6, ( params.reads ? g_1_1_g_6 : g_1_1_g_6.first() ) , ( params.samplesheet ? g_9_2_g_6.map{i-> return i[1][0]}.splitCsv(header:['name','file1','file2'],skip:1).map { it -> if (it.file2){ return tuple( it.name,  tuple(file(it.file1), file(it.file2)))   } else { return tuple( it.name, file(it.file1) )  }} : g_9_2_g_6.first() ) )
g_6_FastQCout04_g_7 = FastQC.out.g_6_FastQCout04_g_7


MultiQC(g_6_FastQCout04_g_7.flatten().toList())
g_7_outputHTML00 = MultiQC.out.g_7_outputHTML00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
