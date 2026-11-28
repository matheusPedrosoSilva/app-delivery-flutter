import 'package:flutter/material.dart';

class AnimatedBottomNavigationBar extends StatefulWidget {
  const AnimatedBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static int? _previousSelectedIndex;

  @override
  State<AnimatedBottomNavigationBar> createState() =>
      _AnimatedBottomNavigationBarState();
}

class _AnimatedBottomNavigationBarState
    extends State<AnimatedBottomNavigationBar> {
  late int _displayedIndex;

  @override
  void initState() {
    super.initState();
    final previousIndex = AnimatedBottomNavigationBar._previousSelectedIndex;
    AnimatedBottomNavigationBar._previousSelectedIndex = null;
    _displayedIndex = previousIndex ?? widget.selectedIndex;

    if (previousIndex != null && previousIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _displayedIndex = widget.selectedIndex);
        }
      });
    }
  }

  @override
  void didUpdateWidget(AnimatedBottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      setState(() => _displayedIndex = widget.selectedIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _displayedIndex,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFF6DADA),
      height: 68,
      animationDuration: const Duration(milliseconds: 350),
      onDestinationSelected: (index) {
        if (index != _displayedIndex) {
          AnimatedBottomNavigationBar._previousSelectedIndex = _displayedIndex;
        }
        widget.onDestinationSelected(index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view),
          label: "Home",
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: "Buscar",
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: "Pedidos",
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: "Perfil",
        ),
      ],
    );
  }
}
