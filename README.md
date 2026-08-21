# Wxr-parser

**A parser for the WordPress WXR format in OCaml.**

[Documentation](https://epimax.github.io/wxr-parser/)

This library parses WordPress WXR exports: XML files produced when exporting data from a WordPress site. These exports are useful for migrating between WordPress installations, but this library can also help you extract data and prepare a migration to a completely different backend.

It uses [Xmlm](https://github.com/dbuenzli/xmlm) and provides a complete decoder tested with exports produced by WordPress exporter 7.0.0 through 7.0.2.

## Scope

The library provides a decoder that stores WXR data in OCaml records containing scalar types.

It covers the standard fields in a WordPress export. If plugins add custom fields, the decoder ignores them, unless they use one of the standard repeatable fields.

The implementation and tests were developed from a single export, represented both as a complete export and as filtered media and article exports. They provide coverage of the WXR fields supported by this library.

If your export is older, make sure that it does not use namespace URIs other than:
```
  <rss version="2.0"
          xmlns:excerpt="http://wordpress.org/export/1.2/excerpt/"
          xmlns:content="http://purl.org/rss/1.0/modules/content/"
          xmlns:wfw="http://wellformedweb.org/CommentAPI/"
          xmlns:dc="http://purl.org/dc/elements/1.1/"
          xmlns:wp="http://wordpress.org/export/1.2/">
```

These URIs are currently hard-coded in the library. If your export uses different URIs, you can adapt the decoder, but parser compatibility is not guaranteed.

See `lib/wxr_parser_types.mli` for the way WXR data is represented in the different records.
`Full_decoder` does not use `option` or `result` values for missing fields; it uses empty strings and zeroes instead.

## Requirements

Currently tested with:

* OCaml >= 5.0
* Dune >= 3.24
* Xmlm >= 1.4.0

## Installation

The library is not currently released on opam, so you must install it from this repository.

Clone this repository:
```
git clone https://github.com/epimax/wxr-parser.git
cd wxr-parser/
```

Either create a switch:
```
opam switch create . 5.0.0
eval $(opam env)
```

Or switch to a compatible existing switch:
```
opam switch set my_project_switch
eval $(opam env)
```

Install dependencies for development:
```
opam install . --deps-only --with-test
```

Build:
```
dune build
```

Or install for direct usage in your switch:
```
opam install .
```

The library should then be available in your switch.

## Tests

Unit tests do not require external services:
```
dune runtest
```

## Examples

The export only needs to be readable by the process.
```
let () =
  let input = Wxr_parser.make_channel "/path/to/your/wxr.xml"
  in
  let wxr = Wxr_parser.Full_parser.parse input
  in
  Printf.printf "Ready to extract from: %s\n" wxr.channel.title
  ...
```

## Documentation

Documentation generated with odoc is available here: https://epimax.github.io/wxr-parser/.

## AI Disclaimer

This project was developed and reviewed by its maintainer. OpenAI Codex was
used as a coding assistant for parts of the refactoring, test scaffolding, and
documentation review. The design decisions and final changes were reviewed and
accepted by the maintainer; AI-generated suggestions may still contain errors.
