module type DECODER = sig
  type state
  type result

  val start : unit -> state

  val start_element :
    state -> Wxr_parser_types.xml_name list -> Xmlm.attribute list -> unit

  val data : state -> Wxr_parser_types.xml_name list -> string -> unit
  val end_element : state -> Wxr_parser_types.xml_name list -> unit
  val finish : state -> result
end
