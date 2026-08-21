(** [Wxr_parser] is a parser for the WordPress WXR format. It uses
    {{:https://erratique.ch/software/xmlm}Xmlm} and provides a complete decoder
    that parses WXR XML into OCaml values.

    If your exports contain custom fields, they are ignored. You can write your
    own decoder, extend {!Full_decoder}, or keep only the fields you need when
    processing large exports. *)

include module type of Wxr_parser_types

(** {1 Module types, parser and decoder} *)

module type DECODER = Wxr_parser_decoder_intf.DECODER
(** The interface defining the callbacks needed to handle XML signals. *)

val make_channel : string -> Xmlm.input
(** Open a WXR file and create an input for {!Full_parser.parse}. *)

(** The WXR parser interface: an OCaml result type and a parsing function. *)
module type PARSER = sig
  type result

  val parse : Xmlm.input -> result
end

(** Build a parser from a custom decoder, typically for custom fields or a more
    compact result type. *)
module Make_parser (D : Wxr_parser_decoder_intf.DECODER) :
  PARSER with type result = D.result

module Full_decoder : DECODER with type result = wxr
(** A complete decoder for WordPress 7.0 exports. See {!module-Wxr_parser} for
    the WXR representation. *)

module Full_parser : PARSER with type result = wxr
(** A parser using {!Full_decoder}. *)
