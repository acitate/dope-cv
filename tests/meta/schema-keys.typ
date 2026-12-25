// Exposes the schema's key paths to tests/run.py through `typst query`.
#import "/src/config/schema.typ": documents, key-paths, schema

#let map-paths(node, prefix) = {
  let found = ()
  for (key, child) in node.keys {
    if prefix == "" and key in documents { continue }
    let path = if prefix == "" { key } else { prefix + "." + key }
    if child.kind == "map" { found.push(path) }
    if child.kind == "table" { found += map-paths(child, path) }
  }
  found
}

#metadata((paths: key-paths(), maps: map-paths(schema, ""))) <schema-keys>

// Every leaf with its spec, for the reach suite.
#let leaves(node, prefix) = {
  let found = ()
  for (key, child) in node.keys {
    if prefix == "" and key in documents { continue }
    let path = if prefix == "" { key } else { prefix + "." + key }
    if child.kind == "table" { found += leaves(child, path) } else { found.push((path: path, spec: child)) }
  }
  found
}
#metadata(leaves(schema, "")) <schema-leaves>
