import 'package:flutter/widgets.dart';
import 'package:url_launcher/link.dart';

/// Wraps [builder] in a real anchor (<a>) on web. External links open in a
/// new tab; mailto stays in the same tab.
class ExternalLink extends StatelessWidget {
  const ExternalLink({super.key, required this.url, required this.builder});

  final String url;
  final Widget Function(BuildContext context, VoidCallback? open) builder;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.parse(url);
    final external = uri.scheme == 'http' || uri.scheme == 'https';
    return Link(
      uri: uri,
      target: external ? LinkTarget.blank : LinkTarget.self,
      builder: (ctx, follow) => builder(ctx, follow),
    );
  }
}
