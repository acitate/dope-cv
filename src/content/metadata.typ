// Default PDF metadata, used when setup(metadata: ...) leaves a field out.

/// The default PDF description, such as "Résumé John Smith".
#let default-description(document-label, name) = document-label + " " + name
