import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Cubits/theme_bloc/theme_bloc.dart';
import '../../Cubits/theme_bloc/theme_event.dart';

/// Sun/moon toggle. The icon turns and fades while the whole app theme
/// cross-fades (see MaterialApp.themeAnimationDuration in app.dart).
class ThemeHeader extends StatelessWidget {
  const ThemeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        final isDark = state.themeData.brightness == Brightness.dark;
        return IconButton(
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          onPressed: () => BlocProvider.of<ThemeBloc>(context).add(
              ThemeEventChange(
                  isDark ? ThemeEventType.toggleLight : ThemeEventType.toggleDark)),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => RotationTransition(
              turns: Tween<double>(begin: 0.75, end: 1).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: Icon(
              isDark ? Icons.light_mode_outlined : Icons.nights_stay_outlined,
              key: ValueKey(isDark),
            ),
          ),
        );
      },
    );
  }
}
