type xml_name = { namespace : string option; local_name : string }

type author = {
  id : int;
  login : string;
  email : string;
  display_name : string;
  first_name : string;
  last_name : string;
}

let empty_author () =
  {
    id = 0;
    login = "";
    email = "";
    display_name = "";
    first_name = "";
    last_name = "";
  }

type category = { id : int; nicename : string; parent : string; name : string }

type image = {
  url : string;
  title : string;
  link : string;
  width : int;
  height : int;
}

let empty_image () = { url = ""; title = ""; link = ""; width = 0; height = 0 }
let empty_category () = { id = 0; nicename = ""; parent = ""; name = "" }

type tag = { id : int; slug : string; name : string }

let empty_tag () = { id = 0; slug = ""; name = "" }

type term = {
  id : int;
  taxonomy : string;
  slug : string;
  parent : string;
  name : string;
}

let empty_term () = { id = 0; taxonomy = ""; slug = ""; parent = ""; name = "" }

type meta_kvp = { key : string; value : string }

let empty_meta_kvp () = { key = ""; value = "" }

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

let empty_comment () =
  {
    id = 0;
    author = "";
    author_email = "";
    author_url = "";
    author_ip = "";
    date_string = "";
    date_gmt_string = "";
    content = "";
    approved = false;
    comment_type = "";
    parent = 0;
    user_id = 0;
    comment_metas = [];
  }

type item_category = {
  domain : string;
  nice_name : string;
  display_name : string;
}

let empty_item_category () = { domain = ""; nice_name = ""; display_name = "" }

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

let empty_item () =
  {
    title = "";
    link = "";
    pubDate = "";
    creator = "";
    guid = ("", false);
    description = "";
    content = "";
    excerpt = "";
    post_id = 0;
    post_date_string = "";
    post_date_gmt_string = "";
    post_modified_string = "";
    post_modified_gmt_string = "";
    comment_status = "";
    ping_status = "";
    post_name = "";
    status = "";
    post_parent = 0;
    menu_order = 0;
    post_type = "";
    post_password = "";
    is_sticky = false;
    attachment_url = "";
    categories = [];
    post_metas = [];
    comments = [];
  }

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

type wxr = { channel : channel }

let empty_wxr () =
  {
    channel =
      {
        title = "";
        link = "";
        description = "";
        pubDate = "";
        language = "";
        wxr_version = "";
        base_site_url = "";
        base_blog_url = "";
        generator = "";
        image = empty_image ();
        authors = [];
        categories = [];
        terms = [];
        tags = [];
        items = [];
      };
  }
