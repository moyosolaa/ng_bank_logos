import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/ng_bank.dart';

import 'package:http/http.dart' as http;

/// The format of the bank logo to be fetched.
enum NgBankLogoFormat {
  /// Scalable Vector Graphics format. Best for crispness.
  svg,
  /// Portable Network Graphics format. Supported by most standard image tools.
  png,
}

/// A widget that seamlessly displays a Nigerian Bank Logo.
/// 
/// It automatically handles network loading, SVG parsing, PNG caching, 
/// and gracefully falls back to a default bank icon if the logo fails to load.
class NgBankLogoImage extends StatelessWidget {
  /// The [NgBank] whose logo should be displayed.
  final NgBank bank;
  
  /// The format to request (SVG or PNG).
  final NgBankLogoFormat format;
  
  /// Optional width of the image.
  final double? width;
  
  /// Optional height of the image.
  final double? height;
  
  /// How the image should be inscribed into the space.
  final BoxFit fit;
  
  /// Optional custom error widget builder for PNGs.
  final Widget Function(BuildContext, String, dynamic)? errorWidget;
  
  /// Optional custom placeholder widget builder for PNGs.
  final Widget Function(BuildContext, String)? placeholder;
  
  /// Optional custom placeholder widget builder for SVGs.
  final Widget Function(BuildContext)? svgPlaceholderBuilder;

  /// Creates an [NgBankLogoImage].
  const NgBankLogoImage({
    super.key,
    required this.bank,
    this.format = NgBankLogoFormat.svg,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorWidget,
    this.placeholder,
    this.svgPlaceholderBuilder,
  });

  /// Helper factory to easily create a PNG logo
  factory NgBankLogoImage.png(
    NgBank bank, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget Function(BuildContext, String, dynamic)? errorWidget,
    Widget Function(BuildContext, String)? placeholder,
  }) {
    return NgBankLogoImage(
      key: key,
      bank: bank,
      format: NgBankLogoFormat.png,
      width: width,
      height: height,
      fit: fit,
      errorWidget: errorWidget,
      placeholder: placeholder,
    );
  }

  /// Helper factory to easily create an SVG logo
  factory NgBankLogoImage.svg(
    NgBank bank, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget Function(BuildContext)? svgPlaceholderBuilder,
  }) {
    return NgBankLogoImage(
      key: key,
      bank: bank,
      format: NgBankLogoFormat.svg,
      width: width,
      height: height,
      fit: fit,
      svgPlaceholderBuilder: svgPlaceholderBuilder,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (format == NgBankLogoFormat.svg) {
      if (bank.logos.svg.isEmpty) {
        return _buildErrorPlaceholder();
      }
      return _SafeSvgNetwork(
        url: bank.logos.svg,
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: svgPlaceholderBuilder,
        errorPlaceholder: _buildErrorPlaceholder(),
      );
    } else {
      if (bank.logos.png.isEmpty) {
        return _buildErrorPlaceholder();
      }
      return CachedNetworkImage(
        imageUrl: bank.logos.png,
        width: width,
        height: height,
        fit: fit,
        placeholder: placeholder,
        errorWidget: errorWidget ?? (context, url, error) => _buildErrorPlaceholder(),
      );
    }
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      width: width ?? 48,
      height: height ?? 48,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.account_balance,
          color: Colors.grey.shade600,
          size: (width != null) ? width! * 0.5 : 24,
        ),
      ),
    );
  }
}

class _SafeSvgNetwork extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function(BuildContext)? placeholderBuilder;
  final Widget errorPlaceholder;

  const _SafeSvgNetwork({
    required this.url,
    this.width,
    this.height,
    required this.fit,
    this.placeholderBuilder,
    required this.errorPlaceholder,
  });

  @override
  State<_SafeSvgNetwork> createState() => _SafeSvgNetworkState();
}

class _SafeSvgNetworkState extends State<_SafeSvgNetwork> {
  static final Map<String, String> _svgCache = {};
  static final Set<String> _errorCache = {};
  
  String? _svgString;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadSvg();
  }

  @override
  void didUpdateWidget(_SafeSvgNetwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _svgString = null;
      _error = false;
      _loadSvg();
    }
  }

  Future<void> _loadSvg() async {
    if (_svgCache.containsKey(widget.url)) {
      if (mounted) setState(() => _svgString = _svgCache[widget.url]);
      return;
    }
    if (_errorCache.contains(widget.url)) {
      if (mounted) setState(() => _error = true);
      return;
    }

    try {
      final response = await http.get(Uri.parse(widget.url));
      final body = response.body.trimLeft();
      
      // Basic validation to prevent flutter_svg from throwing unhandled XmlParserException
      if (response.statusCode == 200 && (body.startsWith('<svg') || body.startsWith('<?xml'))) {
        _svgCache[widget.url] = response.body;
        if (mounted) setState(() => _svgString = response.body);
      } else {
        _errorCache.add(widget.url);
        if (mounted) setState(() => _error = true);
      }
    } catch (e) {
      _errorCache.add(widget.url);
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return widget.errorPlaceholder;
    }
    if (_svgString == null) {
      return widget.placeholderBuilder?.call(context) ?? 
             SizedBox(width: widget.width, height: widget.height);
    }
    return SvgPicture.string(
      _svgString!,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      placeholderBuilder: widget.placeholderBuilder,
    );
  }
}
