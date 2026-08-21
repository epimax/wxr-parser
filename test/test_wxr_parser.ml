module To_test = struct
  module F = Wxr_parser.Full_parser

  let common_xml_node = {|<?xml version="1.0" encoding="UTF-8" ?>|}

  let common_rss_node =
    {|
<rss version="2.0"
	xmlns:excerpt="http://wordpress.org/export/1.2/excerpt/"
	xmlns:content="http://purl.org/rss/1.0/modules/content/"
	xmlns:wfw="http://wellformedweb.org/CommentAPI/"
	xmlns:dc="http://purl.org/dc/elements/1.1/"
	xmlns:wp="http://wordpress.org/export/1.2/"
>
  |}

  let common_channel_node = "<channel>"
  let common_channel_ender = "</channel>"
  let common_rss_ender = "</rss>"

  let parse_item payload =
    let mock_xml =
      common_xml_node ^ common_rss_node ^ common_channel_node ^ payload
      ^ common_channel_ender ^ common_rss_ender
    in
    let input = Xmlm.make_input (`String (0, mock_xml)) in
    F.parse input

  let parse_channel () =
    let payload =
      {|
      <title>WXR Parser</title>
      <link>http://wxr-pars.er</link>
      <description>A WXR Parser for your Wordpress exports.</description>
      <pubDate>Tue, 18 Aug 2026 15:44:47 +0000</pubDate>
      <language>fr-FR</language>
      <wxr_version>1.2</wxr_version>
      <base_site_url>http://wxr-pars.er</base_site_url>
      <base_blog_url>http://wxr-pars.er</base_blog_url>
      <generator>https://wordpress.org/?v=7.0.0</generator>
      <wp:author>
        <wp:author_id>1</wp:author_id>
        <wp:author_login><![CDATA[epimax]]></wp:author_login>
        <wp:author_email><![CDATA[maxime@epimax.fr]]></wp:author_email>
        <wp:author_display_name><![CDATA[epimax]]></wp:author_display_name>
        <wp:author_first_name><![CDATA[]]></wp:author_first_name>
        <wp:author_last_name><![CDATA[]]></wp:author_last_name>
      </wp:author>
      <wp:category>
        <wp:term_id>2</wp:term_id>
        <wp:category_nicename><![CDATA[unit-tests]]></wp:category_nicename>
        <wp:category_parent><![CDATA[]]></wp:category_parent>
        <wp:cat_name><![CDATA[Unit tests]]></wp:cat_name>
      </wp:category>
      <wp:category>
        <wp:term_id>1</wp:term_id>
        <wp:category_nicename><![CDATA[docs]]></wp:category_nicename>
        <wp:category_parent><![CDATA[]]></wp:category_parent>
        <wp:cat_name><![CDATA[Documentation]]></wp:cat_name>
      </wp:category>
      <wp:tag>
        <wp:term_id>10</wp:term_id>
        <wp:tag_slug><![CDATA[alcotest]]></wp:tag_slug>
        <wp:tag_name><![CDATA[Alcotest]]></wp:tag_name>
      </wp:tag>
      <wp:term>
        <wp:term_id>6</wp:term_id>
        <wp:term_taxonomy><![CDATA[wxr]]></wp:term_taxonomy>
        <wp:term_slug><![CDATA[1000]]></wp:term_slug>
        <wp:term_parent><![CDATA[]]></wp:term_parent>
        <wp:term_name><![CDATA[1000]]></wp:term_name>
      </wp:term>
      <image>
        <url>http://wxr-pars.er/wp-content/uploads/2026/08/image-150x150.png</url>
        <title>Wxr Parser</title>
        <link>http://wxr-pars.er/</link>
        <width>32</width>
        <height>32</height>
      </image>
    |}
    in
    let mock_xml =
      common_xml_node ^ common_rss_node ^ common_channel_node ^ payload
      ^ common_channel_ender ^ common_rss_ender
    in
    print_endline mock_xml;
    let input = Xmlm.make_input (`String (0, mock_xml)) in
    F.parse input

  let parse_media_item () =
    let payload =
      {|
      <item>
        <title><![CDATA[La Tour - bande annonce]]></title>
        <link>http://wxr-pars.er/la-tour-bande-annonce/</link>
        <pubDate>Wed, 04 Jan 2023 20:03:11 +0000</pubDate>
        <dc:creator><![CDATA[epimax]]></dc:creator>
        <guid isPermaLink="false">http://wxr-pars.er/wp-content/uploads/2023/01/video.mp4</guid>
        <description></description>
        <content:encoded><![CDATA[Lorem ipsum]]></content:encoded>
        <excerpt:encoded><![CDATA[]]></excerpt:encoded>
        <wp:post_id>930</wp:post_id>
        <wp:post_date><![CDATA[2023-01-04 21:03:11]]></wp:post_date>
        <wp:post_date_gmt><![CDATA[2023-01-04 20:03:11]]></wp:post_date_gmt>
        <wp:post_modified><![CDATA[2023-01-04 21:03:11]]></wp:post_modified>
        <wp:post_modified_gmt><![CDATA[2023-01-04 20:03:11]]></wp:post_modified_gmt>
        <wp:comment_status><![CDATA[open]]></wp:comment_status>
        <wp:ping_status><![CDATA[closed]]></wp:ping_status>
        <wp:post_name><![CDATA[video]]></wp:post_name>
        <wp:status><![CDATA[inherit]]></wp:status>
        <wp:post_parent>0</wp:post_parent>
        <wp:menu_order>0</wp:menu_order>
        <wp:post_type><![CDATA[attachment]]></wp:post_type>
        <wp:post_password><![CDATA[]]></wp:post_password>
        <wp:is_sticky>0</wp:is_sticky>
        <wp:attachment_url><![CDATA[http://wxr-pars.er/wp-content/uploads/2023/01/video.mp4]]></wp:attachment_url>
        <wp:postmeta>
          <wp:meta_key><![CDATA[_wp_attached_file]]></wp:meta_key>
          <wp:meta_value><![CDATA[2023/01/video.mp4]]></wp:meta_value>
        </wp:postmeta>
        <wp:postmeta>
          <wp:meta_key><![CDATA[_wp_attachment_metadata]]></wp:meta_key>
          <wp:meta_value><![CDATA[metadata]]></wp:meta_value>
        </wp:postmeta>
      </item>
    |}
    in
    parse_item payload

  let parse_article_item () =
    let payload =
      {|
      <item>
        <title><![CDATA[Wxr parser article]]></title>
        <link>http://wxr-pars.er/article/</link>
        <pubDate>Sun, 06 Nov 2022 17:28:15 +0000</pubDate>
        <dc:creator><![CDATA[epimax]]></dc:creator>
        <guid isPermaLink="false">http://wxr-pars.er/?p=189</guid>
        <description></description>
        <content:encoded><![CDATA[Article content]]></content:encoded>
        <excerpt:encoded><![CDATA[Article excerpt]]></excerpt:encoded>
        <wp:post_id>189</wp:post_id>
        <wp:post_date><![CDATA[2022-11-06 18:28:15]]></wp:post_date>
        <wp:post_date_gmt><![CDATA[2022-11-06 17:28:15]]></wp:post_date_gmt>
        <wp:post_modified><![CDATA[2022-11-06 18:28:15]]></wp:post_modified>
        <wp:post_modified_gmt><![CDATA[2022-11-06 17:28:15]]></wp:post_modified_gmt>
        <wp:comment_status><![CDATA[open]]></wp:comment_status>
        <wp:ping_status><![CDATA[open]]></wp:ping_status>
        <wp:post_name><![CDATA[article]]></wp:post_name>
        <wp:status><![CDATA[publish]]></wp:status>
        <wp:post_parent>0</wp:post_parent>
        <wp:menu_order>0</wp:menu_order>
        <wp:post_type><![CDATA[post]]></wp:post_type>
        <wp:post_password><![CDATA[]]></wp:post_password>
        <wp:is_sticky>0</wp:is_sticky>
        <category domain="category" nicename="blog"><![CDATA[Blog]]></category>
        <wp:postmeta>
          <wp:meta_key><![CDATA[_thumbnail_id]]></wp:meta_key>
          <wp:meta_value><![CDATA[366]]></wp:meta_value>
        </wp:postmeta>
        <wp:postmeta>
          <wp:meta_key><![CDATA[_last_editor_used]]></wp:meta_key>
          <wp:meta_value><![CDATA[block-editor]]></wp:meta_value>
        </wp:postmeta>
        <wp:comment>
          <wp:comment_id>7</wp:comment_id>
          <wp:comment_author><![CDATA[epimax]]></wp:comment_author>
          <wp:comment_author_email><![CDATA[epimax@example.test]]></wp:comment_author_email>
          <wp:comment_author_url><![CDATA[http://wxr-pars.er/]]></wp:comment_author_url>
          <wp:comment_author_IP><![CDATA[127.0.0.1]]></wp:comment_author_IP>
          <wp:comment_date><![CDATA[2022-11-07 10:00:00]]></wp:comment_date>
          <wp:comment_date_gmt><![CDATA[2022-11-07 09:00:00]]></wp:comment_date_gmt>
          <wp:comment_content><![CDATA[Useful article.]]></wp:comment_content>
          <wp:comment_approved>1</wp:comment_approved>
          <wp:comment_type><![CDATA[]]></wp:comment_type>
          <wp:comment_parent>0</wp:comment_parent>
          <wp:comment_user_id>1</wp:comment_user_id>
          <wp:commentmeta>
            <wp:meta_key><![CDATA[moderation_note]]></wp:meta_key>
            <wp:meta_value><![CDATA[approved]]></wp:meta_value>
          </wp:commentmeta>
        </wp:comment>
      </item>
    |}
    in
    parse_item payload
end

let category_eq (lhs : Wxr_parser.category) (rhs : Wxr_parser.category) =
  lhs.id = rhs.id
  && lhs.nicename = rhs.nicename
  && lhs.parent = rhs.parent && lhs.name = rhs.name

let category_pp fmt (category : Wxr_parser.category) =
  Format.fprintf fmt "id: [%d]\n nicename: [%s]\n parent: [%s]\n name: [%s]\n"
    category.id category.nicename category.parent category.name

let category = Alcotest.testable category_pp category_eq

let tag_eq (lhs : Wxr_parser.tag) (rhs : Wxr_parser.tag) =
  lhs.id = rhs.id && lhs.slug = rhs.slug && lhs.name = rhs.name

let tag_pp fmt (tag : Wxr_parser.tag) =
  Format.fprintf fmt "id: [%d]\n slug: [%s]\n name: [%s]\n" tag.id tag.slug
    tag.name

let tag = Alcotest.testable tag_pp tag_eq

let term_eq (lhs : Wxr_parser.term) (rhs : Wxr_parser.term) =
  lhs.id = rhs.id
  && lhs.taxonomy = rhs.taxonomy
  && lhs.slug = rhs.slug && lhs.parent = rhs.parent && lhs.name = rhs.name

let term_pp fmt (term : Wxr_parser.term) =
  Format.fprintf fmt
    "id: [%d]\n taxonomy: [%s]\n slug: [%s]\n parent: [%s]\n name: [%s]\n"
    term.id term.taxonomy term.slug term.parent term.name

let term = Alcotest.testable term_pp term_eq

let author_eq (lhs : Wxr_parser.author) (rhs : Wxr_parser.author) =
  lhs.id = rhs.id && lhs.login = rhs.login && lhs.email = rhs.email
  && lhs.display_name = rhs.display_name
  && lhs.first_name = rhs.first_name
  && lhs.last_name = rhs.last_name

let author_pp fmt (author : Wxr_parser.author) =
  Format.fprintf fmt
    "id: [%d]\n\
    \ login: [%s]\n\
    \ email: [%s]\n\
    \ display_name: [%s]\n\
    \ first_name: [%s]\n\
    \ last_name: [%s]\n"
    author.id author.login author.email author.display_name author.first_name
    author.last_name

let author = Alcotest.testable author_pp author_eq

let image_eq (lhs : Wxr_parser.image) (rhs : Wxr_parser.image) =
  lhs.url = rhs.url && lhs.title = rhs.title && lhs.link = rhs.link
  && lhs.width = rhs.width && lhs.height = rhs.height

let image_pp fmt (image : Wxr_parser.image) =
  Format.fprintf fmt
    "url: [%s]\n title: [%s]\n link: [%s]\n width: [%d]\n height: [%d]\n"
    image.url image.title image.link image.width image.height

let image = Alcotest.testable image_pp image_eq

let item_category_eq (lhs : Wxr_parser.item_category)
    (rhs : Wxr_parser.item_category) =
  lhs.domain = rhs.domain
  && lhs.nice_name = rhs.nice_name
  && lhs.display_name = rhs.display_name

let item_category_pp fmt (category : Wxr_parser.item_category) =
  Format.fprintf fmt "domain: [%s]\n nice_name: [%s]\n display_name: [%s]\n"
    category.domain category.nice_name category.display_name

let item_category = Alcotest.testable item_category_pp item_category_eq

let meta_kvp_eq (lhs : Wxr_parser.meta_kvp) (rhs : Wxr_parser.meta_kvp) =
  lhs.key = rhs.key && lhs.value = rhs.value

let meta_kvp_pp fmt (meta : Wxr_parser.meta_kvp) =
  Format.fprintf fmt "key: [%s]\n value: [%s]\n" meta.key meta.value

let meta_kvp = Alcotest.testable meta_kvp_pp meta_kvp_eq

let comment_eq (lhs : Wxr_parser.comment) (rhs : Wxr_parser.comment) =
  lhs.id = rhs.id && lhs.author = rhs.author
  && lhs.author_email = rhs.author_email
  && lhs.author_url = rhs.author_url
  && lhs.author_ip = rhs.author_ip
  && lhs.date_string = rhs.date_string
  && lhs.date_gmt_string = rhs.date_gmt_string
  && lhs.content = rhs.content
  && lhs.approved = rhs.approved
  && lhs.comment_type = rhs.comment_type
  && lhs.parent = rhs.parent && lhs.user_id = rhs.user_id
  && List.length lhs.comment_metas = List.length rhs.comment_metas
  && List.for_all2 meta_kvp_eq lhs.comment_metas rhs.comment_metas

let comment_pp fmt (comment : Wxr_parser.comment) =
  Format.fprintf fmt
    "id: [%d]\n\
    \ author: [%s]\n\
    \ author_email: [%s]\n\
    \ author_url: [%s]\n\
    \ author_ip: [%s]\n\
    \ date_string: [%s]\n\
    \ date_gmt_string: [%s]\n\
    \ content: [%s]\n\
    \ approved: [%b]\n\
    \ comment_type: [%s]\n\
    \ parent: [%d]\n\
    \ user_id: [%d]\n\
    \ comment_metas: [%d]\n"
    comment.id comment.author comment.author_email comment.author_url
    comment.author_ip comment.date_string comment.date_gmt_string
    comment.content comment.approved comment.comment_type comment.parent
    comment.user_id
    (List.length comment.comment_metas)

let comment = Alcotest.testable comment_pp comment_eq

let item_eq (lhs : Wxr_parser.item) (rhs : Wxr_parser.item) =
  lhs.title = rhs.title && lhs.link = rhs.link && lhs.pubDate = rhs.pubDate
  && lhs.creator = rhs.creator && lhs.guid = rhs.guid
  && lhs.description = rhs.description
  && lhs.content = rhs.content && lhs.excerpt = rhs.excerpt
  && lhs.post_id = rhs.post_id
  && lhs.post_date_string = rhs.post_date_string
  && lhs.post_date_gmt_string = rhs.post_date_gmt_string
  && lhs.post_modified_string = rhs.post_modified_string
  && lhs.post_modified_gmt_string = rhs.post_modified_gmt_string
  && lhs.comment_status = rhs.comment_status
  && lhs.ping_status = rhs.ping_status
  && lhs.post_name = rhs.post_name
  && lhs.status = rhs.status
  && lhs.post_parent = rhs.post_parent
  && lhs.menu_order = rhs.menu_order
  && lhs.post_type = rhs.post_type
  && lhs.post_password = rhs.post_password
  && lhs.is_sticky = rhs.is_sticky
  && lhs.attachment_url = rhs.attachment_url
  && List.length lhs.categories = List.length rhs.categories
  && List.for_all2 item_category_eq lhs.categories rhs.categories
  && List.length lhs.post_metas = List.length rhs.post_metas
  && List.for_all2 meta_kvp_eq lhs.post_metas rhs.post_metas
  && List.length lhs.comments = List.length rhs.comments
  && List.for_all2 comment_eq lhs.comments rhs.comments

let item_pp fmt (item : Wxr_parser.item) =
  let guid, is_permalink = item.guid in
  Format.fprintf fmt
    "title: [%s]\n\
    \ link: [%s]\n\
    \ pubDate: [%s]\n\
    \ creator: [%s]\n\
    \ guid: [%s]\n\
    \ guid_is_perma_link: [%b]\n\
    \ description: [%s]\n\
    \ content: [%s]\n\
    \ excerpt: [%s]\n\
    \ post_id: [%d]\n\
    \ post_date_string: [%s]\n\
    \ post_date_gmt_string: [%s]\n\
    \ post_modified_string: [%s]\n\
    \ post_modified_gmt_string: [%s]\n\
    \ comment_status: [%s]\n\
    \ ping_status: [%s]\n\
    \ post_name: [%s]\n\
    \ status: [%s]\n\
    \ post_parent: [%d]\n\
    \ menu_order: [%d]\n\
    \ post_type: [%s]\n\
    \ post_password: [%s]\n\
    \ is_sticky: [%b]\n\
    \ attachment_url: [%s]\n\
    \ categories: [%d]\n\
    \ post_metas: [%d]\n\
    \ comments: [%d]\n"
    item.title item.link item.pubDate item.creator guid is_permalink
    item.description item.content item.excerpt item.post_id
    item.post_date_string item.post_date_gmt_string item.post_modified_string
    item.post_modified_gmt_string item.comment_status item.ping_status
    item.post_name item.status item.post_parent item.menu_order item.post_type
    item.post_password item.is_sticky item.attachment_url
    (List.length item.categories)
    (List.length item.post_metas)
    (List.length item.comments)

let item = Alcotest.testable item_pp item_eq

let test_read_channel_fields () =
  let wxr = To_test.parse_channel () in
  let f_c : Wxr_parser.category =
    { id = 2; nicename = "unit-tests"; parent = ""; name = "Unit tests" }
  in
  let s_c : Wxr_parser.category =
    { id = 1; nicename = "docs"; parent = ""; name = "Documentation" }
  in
  let expected_tag : Wxr_parser.tag =
    { id = 10; slug = "alcotest"; name = "Alcotest" }
  in
  let expected_term : Wxr_parser.term =
    { id = 6; taxonomy = "wxr"; slug = "1000"; parent = ""; name = "1000" }
  in
  let expected_author : Wxr_parser.author =
    {
      id = 1;
      login = "epimax";
      email = "maxime@epimax.fr";
      display_name = "epimax";
      first_name = "";
      last_name = "";
    }
  in
  Alcotest.(check string) "title" "WXR Parser" wxr.channel.title;
  Alcotest.(check string) "link" "http://wxr-pars.er" wxr.channel.link;
  Alcotest.(check string)
    "description" "A WXR Parser for your Wordpress exports."
    wxr.channel.description;
  Alcotest.(check string)
    "pubDate" "Tue, 18 Aug 2026 15:44:47 +0000" wxr.channel.pubDate;
  Alcotest.(check string) "language" "fr-FR" wxr.channel.language;
  Alcotest.(check string) "wxr_version" "1.2" wxr.channel.wxr_version;
  Alcotest.(check string)
    "base_site_url" "http://wxr-pars.er" wxr.channel.base_site_url;
  Alcotest.(check string)
    "base_blog_url" "http://wxr-pars.er" wxr.channel.base_blog_url;
  Alcotest.(check string)
    "generator" "https://wordpress.org/?v=7.0.0" wxr.channel.generator;
  Alcotest.(check int) "Authors list size" 1 (List.length wxr.channel.authors);
  Alcotest.(check int)
    "Category list size" 2
    (List.length wxr.channel.categories);
  Alcotest.(check int) "Tag  list size" 1 (List.length wxr.channel.tags);
  Alcotest.(check int) "Term list size" 1 (List.length wxr.channel.terms);
  Alcotest.(check author)
    "Single author" expected_author
    (List.nth wxr.channel.authors 0);
  Alcotest.(check category)
    "First category" f_c
    (List.nth wxr.channel.categories 0);
  Alcotest.(check category)
    "Second category" s_c
    (List.nth wxr.channel.categories 1);
  Alcotest.(check tag) "Single tag" expected_tag (List.nth wxr.channel.tags 0);
  Alcotest.(check term)
    "Single term" expected_term
    (List.nth wxr.channel.terms 0)

let test_read_image_fields () =
  let wxr = To_test.parse_channel () in
  let expected_image : Wxr_parser.image =
    {
      url = "http://wxr-pars.er/wp-content/uploads/2026/08/image-150x150.png";
      title = "Wxr Parser";
      link = "http://wxr-pars.er/";
      width = 32;
      height = 32;
    }
  in
  Alcotest.(check image) "Channel image" expected_image wxr.channel.image

let test_read_article_item_fields () =
  let wxr = To_test.parse_article_item () in
  let expected_article : Wxr_parser.item =
    {
      title = "Wxr parser article";
      link = "http://wxr-pars.er/article/";
      pubDate = "Sun, 06 Nov 2022 17:28:15 +0000";
      creator = "epimax";
      guid = ("http://wxr-pars.er/?p=189", false);
      description = "";
      content = "Article content";
      excerpt = "Article excerpt";
      post_id = 189;
      post_date_string = "2022-11-06 18:28:15";
      post_date_gmt_string = "2022-11-06 17:28:15";
      post_modified_string = "2022-11-06 18:28:15";
      post_modified_gmt_string = "2022-11-06 17:28:15";
      comment_status = "open";
      ping_status = "open";
      post_name = "article";
      status = "publish";
      post_parent = 0;
      menu_order = 0;
      post_type = "post";
      post_password = "";
      is_sticky = false;
      attachment_url = "";
      categories =
        [ { domain = "category"; nice_name = "blog"; display_name = "Blog" } ];
      post_metas =
        [
          { key = "_thumbnail_id"; value = "366" };
          { key = "_last_editor_used"; value = "block-editor" };
        ];
      comments =
        [
          {
            id = 7;
            author = "epimax";
            author_email = "epimax@example.test";
            author_url = "http://wxr-pars.er/";
            author_ip = "127.0.0.1";
            date_string = "2022-11-07 10:00:00";
            date_gmt_string = "2022-11-07 09:00:00";
            content = "Useful article.";
            approved = true;
            comment_type = "";
            parent = 0;
            user_id = 1;
            comment_metas = [ { key = "moderation_note"; value = "approved" } ];
          };
        ];
    }
  in
  Alcotest.(check (list item))
    "Article item" [ expected_article ] wxr.channel.items

let test_read_media_item_fields () =
  let wxr = To_test.parse_media_item () in
  let expected_media : Wxr_parser.item =
    {
      title = "La Tour - bande annonce";
      link = "http://wxr-pars.er/la-tour-bande-annonce/";
      pubDate = "Wed, 04 Jan 2023 20:03:11 +0000";
      creator = "epimax";
      guid = ("http://wxr-pars.er/wp-content/uploads/2023/01/video.mp4", false);
      description = "";
      content = "Lorem ipsum";
      excerpt = "";
      post_id = 930;
      post_date_string = "2023-01-04 21:03:11";
      post_date_gmt_string = "2023-01-04 20:03:11";
      post_modified_string = "2023-01-04 21:03:11";
      post_modified_gmt_string = "2023-01-04 20:03:11";
      comment_status = "open";
      ping_status = "closed";
      post_name = "video";
      status = "inherit";
      post_parent = 0;
      menu_order = 0;
      post_type = "attachment";
      post_password = "";
      is_sticky = false;
      attachment_url = "http://wxr-pars.er/wp-content/uploads/2023/01/video.mp4";
      categories = [];
      post_metas =
        [
          { key = "_wp_attached_file"; value = "2023/01/video.mp4" };
          { key = "_wp_attachment_metadata"; value = "metadata" };
        ];
      comments = [];
    }
  in
  Alcotest.(check (list item)) "Media item" [ expected_media ] wxr.channel.items

let () =
  let open Alcotest in
  run "WXR parsing."
    [
      ( "Main node types validation",
        [
          test_case "Get the <channel> fields."         `Quick test_read_channel_fields;
          test_case "Get the <image> fields."           `Quick test_read_image_fields;
          test_case "Get the articles <item> fields"    `Quick test_read_article_item_fields;
          test_case "Get the medias <item> fields."     `Quick test_read_media_item_fields;
        ] );
    ]
