// Renders the sample resume or letter with styling passed on the command line:
// typst compile --input style='...' --input doc=resume|letter
#import "/tests/variants/_common.typ": sample-letter, sample-resume
#let source = sys.inputs.at("style", default: "")
#if sys.inputs.at("doc", default: "resume") == "letter" { sample-letter(source) } else { sample-resume(source) }
