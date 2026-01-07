import 'package:flutter/material.dart';

import 'network_inspector.dart';

class NetworkInspectorBanner extends StatelessWidget {
  const NetworkInspectorBanner({
    super.key,
    required this.child,
    required this.networkInspector,
  });

  final Widget child;
  final NetworkInspector networkInspector;

  @override
  Widget build(BuildContext context) {
    if (!networkInspector.isEnabled) {
      return child;
    }

    return Stack(
      children: [
        child,
        SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(16, kToolbarHeight + 12, 16, 0),
            child: _BannerContent(
              onTap: networkInspector.showInspector,
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerContent extends StatelessWidget {
  const _BannerContent({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: colorScheme.secondaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_tethering,
                size: 20,
                color: colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Network inspector enabled. Tap to open.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
