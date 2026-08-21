include Wxr_parser_types

module type DECODER = Wxr_parser_decoder_intf.DECODER

module type PARSER = sig
  type result

  val parse : Xmlm.input -> result
end

let make_channel filename =
  let ic = open_in filename in
  Xmlm.make_input (`Channel ic)

module Make_parser (D : Wxr_parser_decoder_intf.DECODER) :
  PARSER with type result = D.result = struct
  type result = D.result

  let make_xml_name ((uri, local), _) : Wxr_parser_types.xml_name =
    match (uri, local) with
    | "", local_name -> { namespace = None; local_name }
    | namespace, local_name -> { namespace = Some namespace; local_name }

  let get_attrs ((_, _), attrs) = attrs

  let parse input =
    let rec pull input names state =
      match Xmlm.input input with
      | `El_start tag ->
          let new_names = make_xml_name tag :: names in
          D.start_element state new_names (get_attrs tag);
          pull input new_names state
      | `El_end ->
          begin match names with
          | [ _ ] -> D.finish state
          | _ :: tail ->
              D.end_element state names;
              pull input tail state
          | [] -> assert false
          end
      | `Data data ->
          D.data state names data;
          pull input names state
      | `Dtd _ -> pull input names state
    in
    pull input [] (D.start ())
end

module Full_decoder = Wxr_parser_decoder.Full_decoder
module Full_parser = Make_parser (Wxr_parser_decoder.Full_decoder)
