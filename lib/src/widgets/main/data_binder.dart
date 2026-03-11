import 'package:flutter/widgets.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/src/widgets/extra/occurred_error.dart';
import 'package:semesta/src/widgets/extra/animated_loader.dart';
import 'package:semesta/src/widgets/extra/empty_data.dart';

class DataBinder extends StatelessWidget {
  final Widget child;
  final bool loading, nil;
  final String? message, wrong;
  final VoidCallback? onRetry;
  const DataBinder({
    super.key,
    this.loading = false,
    this.nil = false,
    this.message,
    required this.child,
    this.wrong,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && nil) {
      return SizedBox(
        height: context.height,
        child: const AnimatedLoader(cupertino: true),
      );
    }

    if (nil) return EmptyData(message ?? "There's no data yet.");
    if (wrong.notNil) return OccurredError(onRetry: onRetry, message: wrong);

    return child;
  }
}
