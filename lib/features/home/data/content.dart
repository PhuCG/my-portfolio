import 'site_content.g.dart';

typedef Json = Map<String, dynamic>;

/// All copy and data of the page (generated from content.json).
/// Never retype text from the wireframe: read it from here.
const Json site = kSiteContent;

extension JsonX on Json {
  String s(String key) => this[key] as String;
  String? so(String key) => this[key] as String?;
  Json m(String key) => (this[key] as Map).cast<String, dynamic>();
  Json? mo(String key) => (this[key] as Map?)?.cast<String, dynamic>();
  List<Json> lm(String key) => ((this[key] as List?) ?? const [])
      .map((e) => (e as Map).cast<String, dynamic>())
      .toList();
  List<String> ls(String key) =>
      ((this[key] as List?) ?? const []).cast<String>();
  bool b(String key) => this[key] == true;
  num? n(String key) {
    final v = this[key];
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }
}

/// The new CV file does not exist yet (HANDOFF §7 "Còn thiếu"): every
/// "Download CV" button is hidden until it does.
const bool kCvAvailable = false;

/// Resolves an href from content: "links.email" → the URL in `links`.
/// Returns null when the target is not available (e.g. the CV).
String? resolveHref(String? href) {
  if (href == null) return null;
  if (href.startsWith('links.')) {
    final key = href.substring(6);
    if (key == 'cv' && !kCvAvailable) return null;
    return site.m('links').so(key);
  }
  return href;
}

/// Asset path of a technology icon slug, e.g. "flutter".
String techIcon(String slug) => 'assets/portfolio/icons/tech/$slug.svg';

/// Asset path of a UI icon, e.g. "arrow-up-right".
String uiIcon(String name) => 'assets/portfolio/icons/ui/$name.svg';
