import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../common.dart';

/// Liquid Glass exists from iOS 26. `operatingSystemVersion` looks like
/// "Version 26.0 (Build 23A343)" there.
final bool supportsLiquidGlass = isIOS &&
    (int.tryParse(RegExp(r'\d+')
                    .firstMatch(Platform.operatingSystemVersion)
                    ?.group(0) ??
                '') ??
            0) >=
        26;

/// Puts the native iOS glass behind [child]. The view is implemented in
/// ios/Runner/LiquidGlass.swift. Only use it when [supportsLiquidGlass].
class LiquidGlass extends StatefulWidget {
  const LiquidGlass({Key? key, this.radius, this.tint, required this.child})
      : super(key: key);

  /// Null for a capsule.
  final double? radius;
  final Color? tint;
  final Widget child;

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  bool _created = false;

  @override
  Widget build(BuildContext context) {
    final params = {
      'dark': Theme.of(context).brightness == Brightness.dark,
      'radius': widget.radius,
      'tint': widget.tint?.value,
    };
    return Stack(children: [
      // The native view arrives some frames later. Keeps the child readable.
      if (!_created)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.tint ?? Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(widget.radius ?? 999),
            ),
          ),
        ),
      Positioned.fill(
        child: ExcludeSemantics(
          child: UiKitView(
            // The view reads its parameters only when it is created.
            key: ValueKey(params.toString()),
            viewType: 'jx/liquid-glass',
            creationParams: params,
            creationParamsCodec: const StandardMessageCodec(),
            hitTestBehavior: PlatformViewHitTestBehavior.transparent,
            onPlatformViewCreated: (_) {
              if (mounted) setState(() => _created = true);
            },
          ),
        ),
      ),
      widget.child,
    ]);
  }
}

/// Floating glass version of the bottom navigation bar.
class LiquidGlassNavigationBar extends StatelessWidget {
  const LiquidGlassNavigationBar(
      {Key? key,
      required this.items,
      required this.currentIndex,
      required this.onTap})
      : super(key: key);

  final List<BottomNavigationBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    Widget button(int index) {
      final item = items[index];
      final selected = index == currentIndex;
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onTap(index),
          child: Ink(
            width: 92,
            height: 54,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: selected ? color.withOpacity(0.12) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme(
                    data: IconThemeData(color: color, size: 22),
                    child: item.icon),
                const SizedBox(height: 3),
                Text(item.label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LiquidGlass(
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (var i = 0; i < items.length; i++) button(i)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
