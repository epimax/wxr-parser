(** [Full_decoder] parses every WXR node it knows about. You can easily adapt it
    into a new decoder if you want to skip some [<channel>] elements or add
    custom fields. It does not report ignored fields, so check
    {!Wxr_parser_types} to see what you can expect. It targets exports produced
    by WordPress 7.0. *)

module Full_decoder :
  Wxr_parser_decoder_intf.DECODER with type result = Wxr_parser_types.wxr
(** The complete decoder, re-exported by the entry module. *)
