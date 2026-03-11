import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/date_time_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/utils/type_def.dart';
import 'package:semesta/src/components/global/text_expandable.dart';
import 'package:semesta/src/widgets/main/animated.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:url_launcher/url_launcher.dart';

class DisplayName extends StatelessWidget {
  final String _data;
  final Color? color;
  final int maxChars;
  const DisplayName(this._data, {super.key, this.color, this.maxChars = 32});

  @override
  Widget build(BuildContext context) => Text(
    _data.limit(maxChars),
    maxLines: 1,
    style: context.tm?.copyWith(
      overflow: TextOverflow.ellipsis,
      color: color ?? context.onSurface,
    ),
  );
}

class Username extends StatelessWidget {
  final String _data;
  final Color? color;
  final int maxChars;
  final VoidCallback? onTap;
  const Username(
    this._data, {
    super.key,
    this.color,
    this.maxChars = 32,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Animated(
    onTap: onTap,
    child: Text(
      '@${_data.limit(maxChars)}',
      maxLines: 1,
      style: context.bm?.copyWith(
        overflow: TextOverflow.ellipsis,
        color: color ?? context.outline,
      ),
    ),
  );
}

class Status extends StatelessWidget {
  final DateTime? created;
  final IconData? icon;
  final Color? color;
  final bool hasIcon;
  const Status({
    super.key,
    this.created,
    this.icon,
    this.color,
    this.hasIcon = true,
  });

  @override
  Widget build(BuildContext context) => DirectionX(
    crossAlignment: CrossAxisAlignment.center,
    spacing: 4,
    children: [
      if (!hasIcon) Icon(Icons.circle, size: 3.2, color: context.outline),
      Text(
        created.toAgo,
        style: TextStyle(fontSize: 14.6, color: color ?? context.outline),
      ),

      if (hasIcon) ...[
        Icon(Icons.circle, size: 3.2, color: context.outline),
        Icon(icon, size: 12, color: context.secondary),
      ],
    ],
  );
}

class Bio extends StatelessWidget {
  final String _data;
  final Color? color;
  final bool profiled;
  final int textLength;
  final ValueChanged<String>? onLink;
  const Bio(
    this._data, {
    super.key,
    this.color,
    this.profiled = false,
    this.onLink,
    this.textLength = 500,
  });

  @override
  Widget build(BuildContext context) => profiled
      ? TextExpandable(
          _data,
          trimLength: textLength,
          textColor: color,
          onLink: onLink,
        )
      : Text(
          _data,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.bl?.copyWith(color: color),
        );
}

class MetaItem extends StatelessWidget {
  final IconData _icon;
  final String _text;
  final double? size;
  const MetaItem(this._icon, this._text, {super.key, this.size});

  @override
  Widget build(BuildContext context) => DirectionX(
    size: MainAxisSize.min,
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Icon(_icon, size: size ?? 16, color: context.hint),
      const SizedBox(width: 4),
      Text(_text, style: context.bm?.copyWith(color: context.hint)),
    ],
  );
}

class MetaLink extends StatelessWidget {
  final dynamic icon;
  final String _data;
  final double size;
  const MetaLink(
    this._data, {
    super.key,
    this.icon = 'link.png',
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) => DirectionX(
    size: MainAxisSize.min,
    crossAlignment: CrossAxisAlignment.center,
    children: [
      icon is IconData
          ? Icon(icon, size: size, color: context.hint)
          : Image.asset(
              '$icon'.toAsset(true),
              width: size,
              height: size,
              color: context.hint,
            ),
      const SizedBox(width: 6),

      InkWell(
        onTap: () => _launchUrl(_data),
        child: Text(
          _data.toUrl,
          style: context.bl?.copyWith(color: Colors.blue),
        ),
      ),
    ],
  );

  AsWait _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }
}

class FollowBanner extends StatelessWidget {
  final String title;
  final double start;
  const FollowBanner({super.key, this.title = 'Follows you', this.start = 32});

  @override
  Widget build(BuildContext context) => DirectionX(
    padding: EdgeInsets.only(left: start),
    children: [
      Icon(Icons.person, color: context.hint, size: 18),
      const SizedBox(width: 12),

      Text(
        title,
        style: context.bm?.copyWith(
          fontWeight: FontWeight.w400,
          color: context.hint,
        ),
      ),
    ],
  );
}

class CombinedText extends StatelessWidget {
  final String primary, secondary;
  const CombinedText({super.key, this.primary = '', this.secondary = ''});

  @override
  Widget build(BuildContext context) => DirectionX(
    spacing: 6,
    size: MainAxisSize.min,
    alignment: Alignment.center,
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Text(primary, style: context.bl?.copyWith(color: context.outline)),
      Text(secondary, style: context.tm?.copyWith(color: context.secondary)),
    ],
  );
}
