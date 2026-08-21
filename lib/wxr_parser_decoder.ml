open Wxr_parser_types

type wxr_decoder_mode =
  | Channel_base
  | Image
  | Item
  | Rss
  | Wp_tag
  | Wp_category
  | Wp_term
  | Root

let parent_mode = function
  | Image | Item -> Channel_base
  | Channel_base | Rss -> Root
  | Wp_tag | Wp_category | Wp_term -> Channel_base
  | Root -> Root

module Full_decoder : Wxr_parser_decoder_intf.DECODER with type result = wxr =
struct
  type state = {
    mutable mode : wxr_decoder_mode;
    mutable title : string;
    mutable link : string;
    mutable description : string;
    mutable pubDate : string;
    mutable language : string;
    mutable wxr_version : string;
    mutable base_site_url : string;
    mutable base_blog_url : string;
    mutable generator : string;
    mutable image : image;
    mutable authors : author list;
    mutable categories : category list;
    mutable terms : term list;
    mutable tags : tag list;
    mutable items : item list;
    mutable current_image : image;
    mutable current_author : author;
    mutable current_category : category;
    mutable current_tag : tag;
    mutable current_term : term;
    mutable current_item : item;
    mutable current_item_category : item_category;
    mutable current_post_meta : meta_kvp;
    mutable current_comment : comment;
    mutable current_comments : comment list;
    mutable current_comment_meta : meta_kvp;
    mutable current_comment_metas : meta_kvp list;
    mutable current_post_metas : meta_kvp list;
    mutable current_item_categories : item_category list;
    mutable content_buffer : Buffer.t;
  }

  type result = wxr

  let init_state () =
    {
      mode = Channel_base;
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
      current_image = empty_image ();
      current_author = empty_author ();
      current_category = empty_category ();
      current_tag = empty_tag ();
      current_term = empty_term ();
      current_item = empty_item ();
      current_item_category = empty_item_category ();
      current_post_meta = empty_meta_kvp ();
      current_comment = empty_comment ();
      current_comments = [];
      current_comment_meta = empty_meta_kvp ();
      current_comment_metas = [];
      current_post_metas = [];
      current_item_categories = [];
      content_buffer = Buffer.create 65536;
    }

  let start () = init_state ()

  let is_excerpt_uri = function
    | Some "http://wordpress.org/export/1.2/excerpt/" -> true
    | _ -> false

  let is_content_uri = function
    | Some "http://purl.org/rss/1.0/modules/content/" -> true
    | _ -> false

  let is_dc_uri = function
    | Some "http://purl.org/dc/elements/1.1/" -> true
    | _ -> false

  let is_wp_uri = function
    | Some "http://wordpress.org/export/1.2/" -> true
    | _ -> false

  let is_parent_postmeta = function
    | { namespace; local_name = "postmeta" } when is_wp_uri namespace -> true
    | _ -> false

  let is_parent_commentmeta = function
    | { namespace; local_name = "commentmeta" } when is_wp_uri namespace -> true
    | _ -> false

  let item_matcher = function
    | { local_name = "meta_key" } :: parent :: _ when is_parent_postmeta parent
      ->
        Some "postmeta_key"
    | { local_name = "meta_key" } :: parent :: _
      when is_parent_commentmeta parent ->
        Some "commentmeta_key"
    | { local_name = "meta_value" } :: parent :: _
      when is_parent_postmeta parent ->
        Some "postmeta_value"
    | { local_name = "meta_value" } :: parent :: _
      when is_parent_commentmeta parent ->
        Some "commentmeta_value"
    | { namespace; local_name } :: _ when namespace = None -> Some local_name
    | { namespace; local_name } :: _ when is_wp_uri namespace -> Some local_name
    | { namespace; local_name = "encoded" } :: _ when is_content_uri namespace
      ->
        Some "content"
    | { namespace; local_name = "encoded" } :: _ when is_excerpt_uri namespace
      ->
        Some "excerpt"
    | { namespace; local_name = "creator" } :: _ when is_dc_uri namespace ->
        Some "creator"
    | _ -> None

  let channel_matcher = function
    | { namespace; local_name } :: _ when namespace = None -> Some local_name
    | { namespace; local_name } :: _ when is_wp_uri namespace -> Some local_name
    | _ -> None

  let image_matcher = function
    | { namespace; local_name } :: _ when namespace = None -> Some local_name
    | _ -> None

  let wp_matcher = function
    | { namespace; local_name } :: _ when is_wp_uri namespace -> Some local_name
    | _ -> None

  let set_item_cat_attrs st attrs =
    let rec aux acc = function
      | ((_, "nicename"), payload) :: tl ->
          aux { acc with nice_name = payload } tl
      | ((_, "domain"), payload) :: tl -> aux { acc with domain = payload } tl
      | [] -> acc
      | ((_, _), _) :: tl -> aux acc tl
    in
    st.current_item_category <-
      aux { domain = ""; nice_name = ""; display_name = "" } attrs

  let set_guid_attrs st attrs =
    let rec aux = function
      | ((_, "isPermaLink"), payload) :: tl ->
          let data, _ = st.current_item.guid in
          st.current_item <-
            { st.current_item with guid = (data, bool_of_string payload) };
          aux tl
      | _ -> ()
    in
    aux attrs

  let update_decoder_mode st = function
    | { namespace = None; local_name = "channel" } :: _ ->
        st.mode <- Channel_base
    | { namespace = None; local_name = "image" } :: _ -> st.mode <- Image
    | { namespace = None; local_name = "item" } :: _ -> st.mode <- Item
    | {
        namespace = Some "http://wordpress.org/export/1.2/";
        local_name = "category";
      }
      :: _ ->
        st.mode <- Wp_category
    | {
        namespace = Some "http://wordpress.org/export/1.2/";
        local_name = "tag";
      }
      :: _ ->
        st.mode <- Wp_tag
    | {
        namespace = Some "http://wordpress.org/export/1.2/";
        local_name = "term";
      }
      :: _ ->
        st.mode <- Wp_term
    | _ -> ()

  let start_element st names attrs =
    update_decoder_mode st names;
    match List.hd names with
    | { namespace = None; local_name = "image" } ->
        st.current_image <- empty_image ()
    | { namespace = None; local_name = "item" } ->
        st.current_item <- empty_item ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "author";
    } ->
        st.current_author <- empty_author ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "category";
    } ->
        st.current_category <- empty_category ()
    | { namespace = None; local_name = "category" } ->
        st.current_item_category <- empty_item_category ();
        set_item_cat_attrs st attrs
    | { namespace = None; local_name = "guid" } -> set_guid_attrs st attrs
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "tag";
    } ->
        st.current_tag <- empty_tag ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "term";
    } ->
        st.current_term <- empty_term ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "comment";
    } ->
        st.current_comment <- empty_comment ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "commentmeta";
    } ->
        st.current_comment_meta <- empty_meta_kvp ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "postmeta";
    } ->
        st.current_post_meta <- empty_meta_kvp ()
    | _ -> ()

  let extract_channel_nodes st names data =
    match channel_matcher names with
    | Some "title" -> st.title <- data
    | Some "link" -> st.link <- data
    | Some "description" -> st.description <- data
    | Some "pubDate" -> st.pubDate <- data
    | Some "language" -> st.language <- data
    | Some "wxr_version" -> st.wxr_version <- data
    | Some "base_site_url" -> st.base_site_url <- data
    | Some "base_blog_url" -> st.base_blog_url <- data
    | Some "generator" -> st.generator <- data
    | Some "author_id" ->
        st.current_author <- { st.current_author with id = int_of_string data }
    | Some "author_login" ->
        st.current_author <- { st.current_author with login = data }
    | Some "author_email" ->
        st.current_author <- { st.current_author with email = data }
    | Some "author_display_name" ->
        st.current_author <- { st.current_author with display_name = data }
    | Some "author_first_name" ->
        st.current_author <- { st.current_author with first_name = data }
    | Some "author_last_name" ->
        st.current_author <- { st.current_author with last_name = data }
    | None | Some _ -> ()

  let extract_image_nodes st names data =
    match image_matcher names with
    | Some "title" -> st.current_image <- { st.current_image with title = data }
    | Some "link" -> st.current_image <- { st.current_image with link = data }
    | Some "url" -> st.current_image <- { st.current_image with url = data }
    | Some "width" ->
        st.current_image <- { st.current_image with width = int_of_string data }
    | Some "height" ->
        st.current_image <-
          { st.current_image with height = int_of_string data }
    | None | Some _ -> ()

  let extract_item_nodes st names data =
    match item_matcher names with
    | Some "title" -> st.current_item <- { st.current_item with title = data }
    | Some "link" -> st.current_item <- { st.current_item with link = data }
    | Some "description" ->
        st.current_item <- { st.current_item with description = data }
    | Some "pubDate" ->
        st.current_item <- { st.current_item with pubDate = data }
    | Some "postmeta_key" ->
        st.current_post_meta <- { st.current_post_meta with key = data }
    | Some "commentmeta_key" ->
        st.current_comment_meta <- { st.current_comment_meta with key = data }
    | Some "postmeta_value" ->
        st.current_post_meta <- { st.current_post_meta with value = data }
    | Some "commentmeta_value" ->
        st.current_comment_meta <- { st.current_comment_meta with value = data }
    | Some "creator" ->
        st.current_item <- { st.current_item with creator = data }
    | Some "guid" ->
        let _, permalink = st.current_item.guid in
        st.current_item <- { st.current_item with guid = (data, permalink) }
    | Some "content" -> Buffer.add_string st.content_buffer data
    | Some "excerpt" ->
        st.current_item <- { st.current_item with excerpt = data }
    | Some "post_id" ->
        st.current_item <- { st.current_item with post_id = int_of_string data }
    | Some "post_date" ->
        st.current_item <- { st.current_item with post_date_string = data }
    | Some "post_date_gmt" ->
        st.current_item <- { st.current_item with post_date_gmt_string = data }
    | Some "post_modified" ->
        st.current_item <- { st.current_item with post_modified_string = data }
    | Some "post_modified_gmt" ->
        st.current_item <-
          { st.current_item with post_modified_gmt_string = data }
    | Some "comment_status" ->
        st.current_item <- { st.current_item with comment_status = data }
    | Some "ping_status" ->
        st.current_item <- { st.current_item with ping_status = data }
    | Some "post_name" ->
        st.current_item <- { st.current_item with post_name = data }
    | Some "status" -> st.current_item <- { st.current_item with status = data }
    | Some "post_parent" ->
        st.current_item <-
          { st.current_item with post_parent = int_of_string data }
    | Some "menu_order" ->
        st.current_item <-
          { st.current_item with menu_order = int_of_string data }
    | Some "post_type" ->
        st.current_item <- { st.current_item with post_type = data }
    | Some "post_password" ->
        st.current_item <- { st.current_item with post_password = data }
    | Some "is_sticky" ->
        st.current_item <- { st.current_item with is_sticky = data <> "0" }
    | Some "attachment_url" ->
        st.current_item <- { st.current_item with attachment_url = data }
    | Some "comment_id" ->
        st.current_comment <-
          { st.current_comment with id = int_of_string data }
    | Some "comment_author" ->
        st.current_comment <- { st.current_comment with author = data }
    | Some "comment_author_email" ->
        st.current_comment <- { st.current_comment with author_email = data }
    | Some "comment_author_url" ->
        st.current_comment <- { st.current_comment with author_url = data }
    | Some "comment_author_IP" ->
        st.current_comment <- { st.current_comment with author_ip = data }
    | Some "comment_date" ->
        st.current_comment <- { st.current_comment with date_string = data }
    | Some "comment_date_gmt" ->
        st.current_comment <- { st.current_comment with date_gmt_string = data }
    | Some "comment_content" ->
        st.current_comment <- { st.current_comment with content = data }
    | Some "comment_approved" ->
        st.current_comment <- { st.current_comment with approved = data = "1" }
    | Some "comment_type" ->
        st.current_comment <- { st.current_comment with comment_type = data }
    | Some "comment_parent" ->
        st.current_comment <-
          { st.current_comment with parent = int_of_string data }
    | Some "comment_user_id" ->
        st.current_comment <-
          { st.current_comment with user_id = int_of_string data }
    | Some "category" ->
        st.current_item_category <-
          { st.current_item_category with display_name = data }
    | None | Some _ -> ()

  let extract_category_nodes st names data =
    match wp_matcher names with
    | Some "term_id" ->
        st.current_category <-
          { st.current_category with id = int_of_string data }
    | Some "category_nicename" ->
        st.current_category <- { st.current_category with nicename = data }
    | Some "category_parent" ->
        st.current_category <- { st.current_category with parent = data }
    | Some "cat_name" ->
        st.current_category <- { st.current_category with name = data }
    | None | Some _ -> ()

  let extract_tag_nodes st names data =
    match wp_matcher names with
    | Some "term_id" ->
        st.current_tag <- { st.current_tag with id = int_of_string data }
    | Some "tag_name" -> st.current_tag <- { st.current_tag with name = data }
    | Some "tag_slug" -> st.current_tag <- { st.current_tag with slug = data }
    | None | Some _ -> ()

  let extract_term_nodes st names data =
    match wp_matcher names with
    | Some "term_id" ->
        st.current_term <- { st.current_term with id = int_of_string data }
    | Some "term_taxonomy" ->
        st.current_term <- { st.current_term with taxonomy = data }
    | Some "term_slug" ->
        st.current_term <- { st.current_term with slug = data }
    | Some "term_parent" ->
        st.current_term <- { st.current_term with parent = data }
    | Some "term_name" ->
        st.current_term <- { st.current_term with name = data }
    | None | Some _ -> ()

  let data st names payload =
    match st.mode with
    | Channel_base -> extract_channel_nodes st names payload
    | Image -> extract_image_nodes st names payload
    | Item -> extract_item_nodes st names payload
    | Wp_category -> extract_category_nodes st names payload
    | Wp_tag -> extract_tag_nodes st names payload
    | Wp_term -> extract_term_nodes st names payload
    | Rss | Root -> ()

  let end_element st names =
    match List.hd names with
    | { namespace = None; local_name = "image" } ->
        st.image <- st.current_image;
        st.current_image <- empty_image ()
    | { namespace = None; local_name = "item" } when st.mode = Item ->
        st.items <-
          {
            st.current_item with
            comments = List.rev st.current_comments;
            post_metas = List.rev st.current_post_metas;
            categories = List.rev st.current_item_categories;
          }
          :: st.items;
        st.current_item <- empty_item ();
        st.current_comments <- [];
        st.current_item_categories <- [];
        st.current_post_metas <- []
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "author";
    } ->
        st.authors <- st.current_author :: st.authors;
        st.current_author <- empty_author ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "category";
    } ->
        st.categories <- st.current_category :: st.categories;
        st.current_category <- empty_category ()
    | { namespace = None; local_name = "category" } ->
        st.current_item_categories <-
          st.current_item_category :: st.current_item_categories;
        st.current_item_category <- empty_item_category ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "tag";
    } ->
        st.tags <- st.current_tag :: st.tags;
        st.current_tag <- empty_tag ();
        st.mode <- parent_mode st.mode
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "term";
    } ->
        st.terms <- st.current_term :: st.terms;
        st.current_term <- empty_term ();
        st.mode <- parent_mode st.mode
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "comment";
    } ->
        st.current_comments <-
          {
            st.current_comment with
            comment_metas = List.rev st.current_comment_metas;
          }
          :: st.current_comments;
        st.current_comment <- empty_comment ();
        st.current_comment_metas <- []
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "commentmeta";
    } ->
        st.current_comment_metas <-
          st.current_comment_meta :: st.current_comment_metas;
        st.current_comment_meta <- empty_meta_kvp ()
    | {
     namespace = Some "http://wordpress.org/export/1.2/";
     local_name = "postmeta";
    } ->
        st.current_post_metas <- st.current_post_meta :: st.current_post_metas;
        st.current_post_meta <- empty_meta_kvp ()
    | {
     namespace = Some "http://purl.org/rss/1.0/modules/content/";
     local_name = "encoded";
    } ->
        st.current_item <-
          { st.current_item with content = Buffer.contents st.content_buffer };
        Buffer.clear st.content_buffer
    | _ -> ()

  let finish st =
    {
      channel =
        {
          title = st.title;
          link = st.link;
          description = st.description;
          pubDate = st.pubDate;
          language = st.language;
          wxr_version = st.wxr_version;
          base_site_url = st.base_site_url;
          base_blog_url = st.base_blog_url;
          generator = st.generator;
          image = st.image;
          authors = List.rev st.authors;
          categories = List.rev st.categories;
          tags = List.rev st.tags;
          terms = List.rev st.terms;
          items = List.rev st.items;
        };
    }
end
