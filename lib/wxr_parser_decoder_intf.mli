(** Interface for a decoder.
    A decoder provides callbacks for XML signals. The parser supplies both
    the current state and the element path so that the decoder can determine
    its position in the document. See the
    {{:https://erratique.ch/software/xmlm}Xmlm documentation} for the
    meaning of the signals. *)

(** {1 Module type for decoders} *)
module type DECODER = sig
  type state
  (** A type storing the parsing progress. It typically contains buffers and
      temporary lists, as in the {!Wxr_parser.Full_decoder}
      implementation. *)
  type result
  (** The result produced by the decoder. *)

  val start : unit -> state
  (** Create an initial decoder state. *)

  val start_element :
    state ->
    Wxr_parser_types.xml_name list ->
    Xmlm.attribute list ->
    unit
   (** Called for an [`El_start] signal. *)

  val data :
    state ->
    Wxr_parser_types.xml_name list ->
    string ->
    unit
  (** Called for a [`Data] signal. *)

  val end_element :
    state ->
    Wxr_parser_types.xml_name list ->
    unit
  (** Called for an [`El_end] signal. *)

  val finish : state -> result
  (** Called when the root element closes; returns the complete result. *)
end
