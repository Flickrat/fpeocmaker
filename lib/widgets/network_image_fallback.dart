import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Resolves bundled offline assets under `assets/remote/` first, trying
/// [primaryUrl] then [fallbackUrl], and falls back to network if needed.
class NetworkImageWithFallback extends StatelessWidget {
  final String primaryUrl;
  final String? fallbackUrl;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const NetworkImageWithFallback({
    super.key,
    required this.primaryUrl,
    this.fallbackUrl,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.errorWidget,
  });

  static const String _charPrefix =
      'http://139.180.209.70/app/APP74_OC_Creator/data/';
  static const String _stickerPrefix = 'http://207.148.116.90/app/';

  static String? toLocalAsset(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith(_charPrefix)) {
      return 'assets/remote/APP74/${url.substring(_charPrefix.length)}';
    }
    if (url.startsWith(_stickerPrefix)) {
      return 'assets/remote/${url.substring(_stickerPrefix.length)}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final localPrimary = toLocalAsset(primaryUrl);
    final localFallback = toLocalAsset(fallbackUrl);

    if (localPrimary != null) {
      return Image.asset(
        localPrimary,
        fit: fit,
        errorBuilder: (_, _, _) {
          if (localFallback != null && localFallback != localPrimary) {
            return Image.asset(
              localFallback,
              fit: fit,
              errorBuilder: (_, _, _) => _buildNetworkFallback(),
            );
          }
          return _buildNetworkFallback();
        },
      );
    }

    return _buildNetworkFallback();
  }

  Widget _buildNetworkFallback() {
    if (!primaryUrl.startsWith('http')) {
      return errorWidget ?? const SizedBox.shrink();
    }
    return CachedNetworkImage(
      imageUrl: primaryUrl,
      fit: fit,
      placeholder: placeholder != null ? (_, _) => placeholder! : null,
      errorWidget: (_, _, _) {
        final fb = fallbackUrl;
        if (fb != null && fb.isNotEmpty && fb != primaryUrl) {
          return CachedNetworkImage(
            imageUrl: fb,
            fit: fit,
            placeholder: placeholder != null ? (_, _) => placeholder! : null,
            errorWidget: (_, _, _) => errorWidget ?? const SizedBox.shrink(),
          );
        }
        return errorWidget ?? const SizedBox.shrink();
      },
    );
  }
}
