(** Types used by the decoder and exposed in the parsing result. *)

(** {1 Shared records} *)
type xml_name = { namespace : string option; local_name : string }
(** An XML name represented by its namespace URI and local name. *)

type author = {
  id : int;
  login : string;
  email : string;
  display_name : string;
  first_name : string;
  last_name : string;
}
(** A repeatable field in [<channel>] identifying an author. *)

type category = { id : int; nicename : string; parent : string; name : string }
(** A root-level category; this differs from an [<item>] category. *)

type image = {
  url : string;
  title : string;
  link : string;
  width : int;
  height : int;
}
(** The image identifying the site. *)

type tag = { id : int; slug : string; name : string }
(** A tag declared at channel level. *)

type term = {
  id : int;
  taxonomy : string;
  slug : string;
  parent : string;
  name : string;
}
(** A term declared at channel level. *)

type meta_kvp = { key : string; value : string }
(** A key-value pair used for post metadata and comment metadata. *)

type comment = {
  id : int;
  author : string;
  author_email : string;
  author_url : string;
  author_ip : string;
  date_string : string;
  date_gmt_string : string;
  content : string;
  approved : bool;
  comment_type : string;
  parent : int;
  user_id : int;
  comment_metas : meta_kvp list;
}
(** A comment attached to an item. *)

type item_category = {
  domain : string;
  nice_name : string;
  display_name : string;
}
(** A repeatable [<category>] field in an [<item>]. These categories have no
    IDs, so match them using their [nice_name] or [display_name] fields. *)

type item = {
  title : string;
  link : string;
  pubDate : string;
  creator : string;
  guid : string * bool;
  description : string;
  content : string;
  excerpt : string;
  post_id : int;
  post_date_string : string;
  post_date_gmt_string : string;
  post_modified_string : string;
  post_modified_gmt_string : string;
  comment_status : string;
  ping_status : string;
  post_name : string;
  status : string;
  post_parent : int;
  menu_order : int;
  post_type : string;
  post_password : string;
  is_sticky : bool;
  attachment_url : string;
  categories : item_category list;
  post_metas : meta_kvp list;
  comments : comment list;
}
(** An article, attachment, or other item. Not all fields are mandatory; missing
    values default to empty strings or zeroes. *)

type channel = {
  title : string;
  link : string;
  description : string;
  pubDate : string;
  language : string;
  wxr_version : string;
  base_site_url : string;
  base_blog_url : string;
  generator : string;
  image : image;
  authors : author list;
  categories : category list;
  terms : term list;
  tags : tag list;
  items : item list;
}
(** The decoder fills this according to the export type. A complete export
    should populate every field, while a partial export containing only media or
    articles leaves some fields empty. Missing values are represented by empty
    strings or zeroes rather than [option] values. *)

type wxr = { channel : channel }
(** The result type of the Full_decoder. *)

val empty_wxr : unit -> wxr
(** {2 Helpers for state management} *)

val empty_author : unit -> author
val empty_category : unit -> category
val empty_image : unit -> image
val empty_tag : unit -> tag
val empty_term : unit -> term
val empty_meta_kvp : unit -> meta_kvp
val empty_comment : unit -> comment
val empty_item_category : unit -> item_category
val empty_item : unit -> item
