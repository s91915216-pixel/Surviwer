import 'dart:async';
import 'package:flutter/material.dart';

typedef AsyncActionCallback = FutureOr<void> Function();

/// Keeps progress at the control that initiated the work and rejects repeats.
class AsyncAction extends StatefulWidget {
  const AsyncAction({
    super.key,
    required this.onPressed,
    required this.builder,
  });
  final AsyncActionCallback? onPressed;
  final Widget Function(VoidCallback? callback, bool busy) builder;
  @override
  State<AsyncAction> createState() => _AsyncActionState();
}

class _AsyncActionState extends State<AsyncAction> {
  bool _busy = false;
  Future<void> _run() async {
    final action = widget.onPressed;
    if (_busy || action == null) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Could not complete this action. Please try again.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_busy || widget.onPressed == null ? null : _run, _busy);
}

class ButtonBusyContent extends StatelessWidget {
  const ButtonBusyContent({
    super.key,
    required this.busy,
    required this.child,
    this.color,
  });
  final bool busy;
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      ExcludeSemantics(
        excluding: busy,
        child: Opacity(opacity: busy ? 0 : 1, child: child),
      ),
      if (busy)
        Semantics(
          label: 'Loading',
          liveRegion: true,
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
        ),
    ],
  );
}

class AsyncFilledButton extends StatelessWidget {
  const AsyncFilledButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : icon = null;
  const AsyncFilledButton.icon({
    super.key,
    required this.onPressed,
    required Widget label,
    required Widget icon,
    this.style,
  }) : child = label,
       icon = icon;
  final AsyncActionCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) {
      final content = ButtonBusyContent(
        busy: busy,
        color: Colors.white,
        child: child,
      );
      return icon == null
          ? FilledButton(onPressed: callback, style: style, child: content)
          : FilledButton.icon(
              onPressed: callback,
              style: style,
              icon: icon!,
              label: content,
            );
    },
  );
}

class AsyncOutlinedButton extends StatelessWidget {
  const AsyncOutlinedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : icon = null;
  const AsyncOutlinedButton.icon({
    super.key,
    required this.onPressed,
    required Widget label,
    required Widget icon,
    this.style,
  }) : child = label,
       icon = icon;
  final AsyncActionCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) {
      final content = ButtonBusyContent(
        busy: busy,
        color: Theme.of(context).colorScheme.primary,
        child: child,
      );
      return icon == null
          ? OutlinedButton(onPressed: callback, style: style, child: content)
          : OutlinedButton.icon(
              onPressed: callback,
              style: style,
              icon: icon!,
              label: content,
            );
    },
  );
}

class AsyncTextButton extends StatelessWidget {
  const AsyncTextButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : icon = null;
  const AsyncTextButton.icon({
    super.key,
    required this.onPressed,
    required Widget label,
    required Widget icon,
    this.style,
  }) : child = label,
       icon = icon;
  final AsyncActionCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) {
      final content = ButtonBusyContent(
        busy: busy,
        color: Theme.of(context).colorScheme.primary,
        child: child,
      );
      return icon == null
          ? TextButton(onPressed: callback, style: style, child: content)
          : TextButton.icon(
              onPressed: callback,
              style: style,
              icon: icon!,
              label: content,
            );
    },
  );
}

class AsyncElevatedButton extends StatelessWidget {
  const AsyncElevatedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : icon = null;
  const AsyncElevatedButton.icon({
    super.key,
    required this.onPressed,
    required Widget label,
    required Widget icon,
    this.style,
  }) : child = label,
       icon = icon;
  final AsyncActionCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) {
      final content = ButtonBusyContent(
        busy: busy,
        color: Theme.of(context).colorScheme.primary,
        child: child,
      );
      return icon == null
          ? ElevatedButton(onPressed: callback, style: style, child: content)
          : ElevatedButton.icon(
              onPressed: callback,
              style: style,
              icon: icon!,
              label: content,
            );
    },
  );
}

class AsyncIconButton extends StatelessWidget {
  const AsyncIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.iconSize,
    this.color,
    this.style,
    this.padding,
    this.constraints,
    this.visualDensity,
  });
  final AsyncActionCallback? onPressed;
  final Widget icon;
  final String? tooltip;
  final double? iconSize;
  final Color? color;
  final ButtonStyle? style;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final VisualDensity? visualDensity;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) => IconButton(
      onPressed: callback,
      tooltip: tooltip,
      iconSize: iconSize,
      color: color,
      style: style,
      padding: padding,
      constraints: constraints,
      visualDensity: visualDensity,
      icon: ButtonBusyContent(
        busy: busy,
        color: color ?? IconTheme.of(context).color,
        child: icon,
      ),
    ),
  );
}

class AsyncFloatingActionButton extends StatelessWidget {
  const AsyncFloatingActionButton.extended({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.heroTag,
    this.backgroundColor,
  });
  final AsyncActionCallback? onPressed;
  final Widget label;
  final Widget? icon;
  final Object? heroTag;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) => AsyncAction(
    onPressed: onPressed,
    builder: (callback, busy) => FloatingActionButton.extended(
      onPressed: callback,
      label: ButtonBusyContent(busy: busy, child: label),
      icon: icon,
      heroTag: heroTag,
      backgroundColor: backgroundColor,
    ),
  );
}
