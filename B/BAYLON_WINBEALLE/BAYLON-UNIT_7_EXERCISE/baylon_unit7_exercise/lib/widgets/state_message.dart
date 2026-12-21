import 'package:flutter/material.dart';

/// One layout for the loading, error, empty and no-results messages,
/// so all four states of content look the same.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.text,
    this.action,
    this.showSpinner = false,
  });

  final IconData icon;
  final String text;

  /// An optional button under the text, such as "Try again".
  final Widget? action;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpinner)
              const CircularProgressIndicator()
            else
              Icon(icon, size: 48),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// A square thumbnail: the network image when there is one, an icon when
/// there is not, and the icon again if the image fails to load.
class Thumbnail extends StatelessWidget {
  const Thumbnail({
    super.key,
    required this.url,
    required this.fallbackIcon,
    this.width = 44,
    this.height = 64,
  });

  final String? url;
  final IconData fallbackIcon;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(fallbackIcon, size: width * 0.5),
    );
    if (url == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.network(
        url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        // On the web the canvas renderer needs CORS headers to draw an
        // image, and covers.openlibrary.org does not send any. This falls
        // back to a plain <img>, which does not need them.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}
