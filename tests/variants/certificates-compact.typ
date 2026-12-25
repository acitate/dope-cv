// Certificates: compact lines, reordered parts.
#import "_common.typ": *
#sample-resume(```toml
[certificates]
layout = "compact"
order = ["date", "name", "issuer"]
separator = " · "
```)
