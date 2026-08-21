(lang dune 3.24)

(name wxr-parser)

(generate_opam_files true)

(source
 (github epimax/wxr-parser))

(authors "epimax <maxime@epimax.fr>")

(maintainers "epimax <maxime@epimax.fr>")

(license MIT)

(version 1.0)

(package
 (name wxr-parser)
 (synopsis "A parser for Wordpress WXR (XML).")
 (description "Extract data from your WordPress exports with the help of this library and Xmlm.")
 (depends
   (ocaml (>= 5.0.0))
   xmlm
   (alcotest :with-test)
   (odoc :with-doc)))
