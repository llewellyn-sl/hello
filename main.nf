#!/usr/bin/env nextflow
nextflow.enable.dsl=2

// GxP validation fixture (llewellyn-sl/hello, branch gxp-validation).
// Upstream hello, plus a published report when params.outdir is set so
// Seqera Platform can show it through tower.yml.
params.outdir = null

process sayHello {
  input:
    val x
  output:
    stdout
  script:
    """
    echo '$x world!'
    """
}

process gxpReport {
  publishDir params.outdir, mode: 'copy'
  input:
    val greetings
  output:
    path 'gxp-report.txt'
  script:
    """
    printf 'GxP validation report\\n%s\\n' "${greetings.join('; ')}" > gxp-report.txt
    """
}

workflow {
  greetings = Channel.of('Bonjour', 'Ciao', 'Hello', 'Hola') | sayHello
  greetings.view()
  if (params.outdir) {
    greetings.map { it.trim() }.collect() | gxpReport
  }
}
